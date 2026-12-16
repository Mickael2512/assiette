import Foundation
import HealthKit

/// Connexion Apple Santé (HealthKit), dans les deux sens, façon Yazio :
/// - écrit chaque nouveau repas avec toute la nutrition réellement
///   connue : calories, macros, fibres, sucres, graisses détaillées,
///   cholestérol, sodium, minéraux et vitamines présents dans les
///   données (une valeur inconnue, nil, n'est jamais écrite, et un
///   zéro n'est pas inventé) ;
/// - écrit l'eau bue (verres) et l'eau des aliments ;
/// - écrit chaque pesée et la taille du profil ;
/// - lit les pesées de Santé (dernière année) pour alimenter la courbe
///   et le poids du profil quand Santé a plus récent ;
/// - lit l'activité du jour (pas, distance, énergie active, exercices)
///   pour l'afficher dans Réglages → Apple Santé, sans modifier les
///   objectifs automatiquement.
/// Tout est silencieux en cas d'indisponibilité ou de refus : l'app ne
/// plante jamais à cause de Santé, et fonctionne sans elle. Chaque type
/// n'est écrit que s'il est autorisé : un refus partiel n'empêche pas
/// le reste.
@MainActor final class HealthKitManager {
    static let shared = HealthKitManager()

    enum Status { case unknown, unavailable, authorized, denied }

    private(set) var status: Status = .unknown

    private let store = HKHealthStore()

    /// Activité du jour lue dans Santé (affichage seulement).
    struct ActivitySummary {
        var steps: Double = 0
        var distanceKm: Double = 0
        var activeKcal: Double = 0
        var workouts: Int = 0
        var isEmpty: Bool { steps == 0 && distanceKm == 0 && activeKcal == 0 && workouts == 0 }
    }

    // MARK: - Types Santé

    private static func q(_ id: HKQuantityTypeIdentifier) -> HKQuantityType { HKQuantityType(id) }

    /// Nutrition écrite pour chaque repas, dans l'ordre des captures
    /// Yazio. Les valeurs viennent de `Macros` (voir `save`) ; seuls les
    /// nutriments présents dans les données d'assiette sont demandés.
    /// Non demandés, faute de donnée dans l'app : biotine, chrome,
    /// cuivre, iode, manganèse, molybdène, niacine, acide
    /// pantothénique, phosphore, riboflavine, sélénium, thiamine,
    /// vitamine A, B6, B12, chlorure, folate. L'alcool (en grammes)
    /// n'a pas d'équivalent Santé en grammes (Santé compte des verres),
    /// et le sel n'a pas de type Santé (seul le sodium, quand il est
    /// connu, est écrit ; on ne le déduit pas du sel).
    private static let nutritionTypes: [HKQuantityType] = [
        q(.dietaryEnergyConsumed), q(.dietaryProtein), q(.dietaryFatTotal),
        q(.dietaryCarbohydrates), q(.dietaryFiber), q(.dietarySugar),
        q(.dietaryFatSaturated), q(.dietaryFatMonounsaturated),
        q(.dietaryFatPolyunsaturated), q(.dietaryCholesterol),
        q(.dietarySodium), q(.dietaryCalcium), q(.dietaryIron),
        q(.dietaryMagnesium), q(.dietaryPotassium), q(.dietaryZinc),
        q(.dietaryVitaminC), q(.dietaryVitaminD), q(.dietaryVitaminE),
        q(.dietaryVitaminK), q(.dietaryWater)
    ]
    private static let bodyMassType = q(.bodyMass)
    private static let heightType = q(.height)

    /// Types écrits dans Santé : nutrition détaillée, eau, poids, taille.
    /// Ni tour de taille, ni masse grasse, ni tension, ni glycémie :
    /// assiette n'a pas ces champs, on ne demande pas ce qu'on
    /// n'utilise pas.
    private var writeTypes: Set<HKSampleType> {
        Set((Self.nutritionTypes + [Self.bodyMassType, Self.heightType]).map { $0 as HKSampleType })
    }
    /// Types lus depuis Santé : poids (courbe/profil) et activité du
    /// jour (pas, distance, énergie active, exercices).
    private var readTypes: Set<HKObjectType> {
        Set([Self.bodyMassType, Self.q(.stepCount), Self.q(.distanceWalkingRunning),
             Self.q(.activeEnergyBurned)].map { $0 as HKObjectType }
            + [HKWorkoutType.workoutType() as HKObjectType])
    }

    /// Évite les lectures en double (ouverture + retour au premier plan
    /// déclenchent la synchro presque en même temps).
    private var lastWeightFetch: Date?

    private init() { refreshStatus() }

    func refreshStatus() {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        // Autorisation partielle = connectée : un seul type d'écriture
        // accordé suffit, les autres sont filtrés à l'enregistrement.
        // (Le statut de lecture n'est jamais exposé, par confidentialité.)
        let statuses = writeTypes.map { store.authorizationStatus(for: $0) }
        if statuses.contains(.sharingAuthorized) {
            status = .authorized
        } else if statuses.allSatisfy({ $0 == .sharingDenied }) {
            status = .denied
        } else {
            status = .unknown
        }
    }

    /// Demande l'autorisation Santé (feuille système) : écriture de la
    /// nutrition détaillée, de l'eau, du poids et de la taille, lecture
    /// du poids et de l'activité. Présentée au premier usage (activation
    /// de la synchro, onboarding) ; si l'utilisateur refuse tout ou
    /// partie, l'app continue sans Santé, sans insister.
    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
        } catch {
            // Refus ou erreur : on reste silencieux, l'app fonctionne sans Santé.
        }
        // L'autorisation étendue (nutrition détaillée, eau, activité) a
        // été demandée, accordée ou non : on ne représentera pas la
        // feuille à chaque ouverture.
        UserDefaults.standard.set(true, forKey: "healthWeightAuthRequested")
        UserDefaults.standard.set(true, forKey: "healthExtendedAuthRequested")
        refreshStatus()
    }

    /// Synchro complète du poids, appelée à l'ouverture et à chaque retour
    /// dans l'app quand la synchro Santé est activée. Au tout premier usage,
    /// et une fois après l'ajout des types étendus, la feuille système est
    /// présentée, puis les pesées sont lues.
    /// Renvoie les pesées Santé à fusionner (vide si refus/indisponible).
    func syncWeights() async -> [WeightEntry] {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return [] }
        if !UserDefaults.standard.bool(forKey: "healthExtendedAuthRequested") {
            await requestAuthorization()
        }
        return await fetchWeights()
    }

    /// Lit les pesées Santé de la dernière année, une par jour (la plus
    /// récente de chaque jour), triées de la plus ancienne à la plus
    /// récente. Lecture refusée ou aucune donnée : liste vide, en silence
    /// (HealthKit ne distingue pas les deux, par confidentialité).
    func fetchWeights() async -> [WeightEntry] {
        guard HKHealthStore.isHealthDataAvailable() else { return [] }
        if let last = lastWeightFetch, Date().timeIntervalSince(last) < 10 { return [] }
        lastWeightFetch = Date()
        let since = Calendar.current.date(byAdding: .day, value: -365, to: Date()) ?? Date()
        let predicate = HKQuery.predicateForSamples(withStart: since, end: Date(), options: .strictEndDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierEndDate, ascending: false)
        let samples: [HKQuantitySample] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: Self.bodyMassType, predicate: predicate,
                                      limit: 1000, sortDescriptors: [sort]) { _, results, _ in
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }
        var seenDays = Set<String>()
        var entries: [WeightEntry] = []
        for s in samples {
            let kg = s.quantity.doubleValue(for: .gramUnit(with: .kilo))
            guard (30...250).contains(kg) else { continue }
            let day = Store.dayKey(s.endDate)
            guard seenDays.insert(day).inserted else { continue }
            entries.append(WeightEntry(date: s.endDate, kg: kg))
        }
        return entries.sorted { $0.date < $1.date }
    }

    // MARK: - Écriture des repas

    /// Enregistre un repas dans Santé, daté de l'entrée, avec toute la
    /// nutrition connue. Appelé uniquement pour les nouveaux ajouts,
    /// jamais pour l'historique. Mapping des unités (données assiette →
    /// Santé) : kcal → kilocalorie, macros/fibres/sucres/graisses en g,
    /// cholestérol/sodium/minéraux/vitamines C et E en mg, vitamines D
    /// et K en µg, eau des aliments en g ≈ ml. Une valeur inconnue
    /// (nil) ou nulle n'est pas écrite : jamais de faux zéro.
    func save(_ entry: Entry) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        let m = entry.m
        var samples: [HKQuantitySample] = []
        func add(_ id: HKQuantityTypeIdentifier, _ value: Double?, _ unit: HKUnit) {
            guard let value, value.isFinite, value > 0, value < 1000000 else { return }
            let type = Self.q(id)
            guard store.authorizationStatus(for: type) == .sharingAuthorized else { return }
            samples.append(HKQuantitySample(
                type: type, quantity: HKQuantity(unit: unit, doubleValue: value),
                start: entry.date, end: entry.date,
                metadata: ["assietteEntryID": entry.id.uuidString]))
        }
        let g = HKUnit.gram()
        let mg = HKUnit.gramUnit(with: .milli)
        let mcg = HKUnit.gramUnit(with: .micro)
        add(.dietaryEnergyConsumed, m.kcal, .kilocalorie())
        add(.dietaryProtein, m.p, g)
        add(.dietaryFatTotal, m.l, g)
        add(.dietaryCarbohydrates, m.g, g)
        add(.dietaryFiber, m.fibers, g)
        add(.dietarySugar, m.sugars, g)
        add(.dietaryFatSaturated, m.saturatedFat, g)
        add(.dietaryFatMonounsaturated, m.monounsaturatedFat, g)
        add(.dietaryFatPolyunsaturated, m.polyunsaturatedFat, g)
        add(.dietaryCholesterol, m.cholesterol, mg)
        add(.dietarySodium, m.sodium, mg)
        add(.dietaryCalcium, m.calcium, mg)
        add(.dietaryIron, m.iron, mg)
        add(.dietaryMagnesium, m.magnesium, mg)
        add(.dietaryPotassium, m.potassium, mg)
        add(.dietaryZinc, m.zinc, mg)
        add(.dietaryVitaminC, m.vitaminC, mg)
        add(.dietaryVitaminD, m.vitaminD, mcg)
        add(.dietaryVitaminE, m.vitaminE, mg)
        add(.dietaryVitaminK, m.vitaminK, mcg)
        add(.dietaryWater, m.water, .literUnit(with: .milli))
        guard !samples.isEmpty else { return }
        try? await store.save(samples)
    }

    /// Supprime dans Santé les échantillons écrits par assiette pour
    /// ces entrées du journal (métadonnée assietteEntryID, source par
    /// défaut uniquement : jamais les données d'autres apps).
    func deleteEntrySamples(ids: [UUID]) async {
        guard HKHealthStore.isHealthDataAvailable(), !ids.isEmpty else { return }
        let wanted = Set(ids.map { $0.uuidString })
        for type in Self.nutritionTypes {
            guard store.authorizationStatus(for: type) == .sharingAuthorized else { continue }
            let predicate = HKQuery.predicateForObjects(from: HKSource.default())
            let samples: [HKQuantitySample] = await withCheckedContinuation { continuation in
                let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                          limit: HKObjectQueryNoLimit, sortDescriptors: nil) { _, results, _ in
                    continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
                }
                store.execute(query)
            }
            let targets = samples.filter {
                ($0.metadata?["assietteEntryID"] as? String).map { wanted.contains($0) } ?? false
            }
            if !targets.isEmpty { try? await store.delete(targets) }
        }
    }

    /// Supprime les pesées Santé écrites par assiette ce jour-là
    /// (source par défaut uniquement : jamais celles d'autres apps).
    func deleteWeightSamples(day: Date) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard store.authorizationStatus(for: Self.bodyMassType) == .sharingAuthorized else { return }
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? day
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForSamples(withStart: start, end: end),
            HKQuery.predicateForObjects(from: HKSource.default())
        ])
        let samples: [HKQuantitySample] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: Self.bodyMassType, predicate: predicate,
                                      limit: 100, sortDescriptors: nil) { _, results, _ in
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }
        if !samples.isEmpty { try? await store.delete(samples) }
    }

    // MARK: - Eau bue

    /// Écrit un verre d'eau bu (delta positif, en ml) dans Santé, daté
    /// du jour affiché (maintenant si c'est aujourd'hui).
    func saveWater(ml: Int, day: Date) async {
        guard HKHealthStore.isHealthDataAvailable(), ml > 0 else { return }
        let type = Self.q(.dietaryWater)
        guard store.authorizationStatus(for: type) == .sharingAuthorized else { return }
        let date = Calendar.current.isDateInToday(day) ? Date() : day
        let sample = HKQuantitySample(
            type: type, quantity: HKQuantity(unit: .literUnit(with: .milli), doubleValue: Double(ml)),
            start: date, end: date, metadata: ["assietteKind": "glass"])
        try? await store.save(sample)
    }

    /// Retrait d'un verre : supprime dans Santé un échantillon d'eau
    /// « verre » du même jour et du même volume, écrit par assiette.
    /// L'eau des aliments (autre métadonnée) n'est jamais touchée.
    func removeWater(ml: Int, day: Date) async {
        guard HKHealthStore.isHealthDataAvailable(), ml > 0 else { return }
        let type = Self.q(.dietaryWater)
        guard store.authorizationStatus(for: type) == .sharingAuthorized else { return }
        let start = Calendar.current.startOfDay(for: day)
        let end = Calendar.current.date(byAdding: .day, value: 1, to: start) ?? day
        let predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            HKQuery.predicateForSamples(withStart: start, end: end),
            HKQuery.predicateForObjects(from: HKSource.default())
        ])
        let samples: [HKQuantitySample] = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: type, predicate: predicate,
                                      limit: 100, sortDescriptors: nil) { _, results, _ in
                continuation.resume(returning: (results as? [HKQuantitySample]) ?? [])
            }
            store.execute(query)
        }
        let target = samples.last {
            $0.metadata?["assietteKind"] as? String == "glass"
                && abs($0.quantity.doubleValue(for: .literUnit(with: .milli)) - Double(ml)) < 0.5
        }
        if let target { try? await store.delete(target) }
    }

    // MARK: - Mensurations

    /// Enregistre une pesée saisie dans assiette dans Santé, datée de la pesée.
    func saveWeight(_ entry: WeightEntry) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard store.authorizationStatus(for: Self.bodyMassType) == .sharingAuthorized else { return }
        let sample = HKQuantitySample(
            type: Self.bodyMassType,
            quantity: HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: entry.kg),
            start: entry.date, end: entry.date,
            metadata: ["assietteKind": "weight"])
        try? await store.save(sample)
    }

    /// Écrit la taille du profil dans Santé, seulement quand elle change
    /// (pas d'échantillon en double à chaque sauvegarde du profil).
    func saveHeight(cm: Double) async {
        guard HKHealthStore.isHealthDataAvailable(), (120...230).contains(cm) else { return }
        guard store.authorizationStatus(for: Self.heightType) == .sharingAuthorized else { return }
        let last = UserDefaults.standard.double(forKey: "healthLastHeightCm")
        guard abs(last - cm) > 0.01 else { return }
        let sample = HKQuantitySample(
            type: Self.heightType,
            quantity: HKQuantity(unit: .meterUnit(with: .centi), doubleValue: cm),
            start: Date(), end: Date(), metadata: ["assietteKind": "height"])
        do {
            try await store.save(sample)
            UserDefaults.standard.set(cm, forKey: "healthLastHeightCm")
        } catch {
            // Silencieux : on réessaiera à la prochaine sauvegarde du profil.
        }
    }

    // MARK: - Lecture de l'activité

    /// Activité du jour lue dans Santé : pas, distance marche/course,
    /// énergie active, nombre d'exercices. Lecture refusée ou aucune
    /// donnée : résumé vide, en silence.
    func fetchActivity(day: Date = Date()) async -> ActivitySummary {
        guard HKHealthStore.isHealthDataAvailable() else { return ActivitySummary() }
        let start = Calendar.current.startOfDay(for: day)
        let end = min(Calendar.current.date(byAdding: .day, value: 1, to: start) ?? day, Date())
        guard end > start else { return ActivitySummary() }
        let predicate = HKQuery.predicateForSamples(withStart: start, end: end,
                                                    options: .strictStartDate)
        func sum(_ id: HKQuantityTypeIdentifier, _ unit: HKUnit) async -> Double {
            await withCheckedContinuation { continuation in
                let query = HKStatisticsQuery(quantityType: Self.q(id),
                                              quantitySamplePredicate: predicate,
                                              options: .cumulativeSum) { _, stats, _ in
                    continuation.resume(returning: stats?.sumQuantity()?.doubleValue(for: unit) ?? 0)
                }
                store.execute(query)
            }
        }
        var summary = ActivitySummary()
        summary.steps = await sum(.stepCount, .count())
        summary.distanceKm = await sum(.distanceWalkingRunning, .meterUnit(with: .kilo))
        summary.activeKcal = await sum(.activeEnergyBurned, .kilocalorie())
        summary.workouts = await withCheckedContinuation { continuation in
            let query = HKSampleQuery(sampleType: HKWorkoutType.workoutType(),
                                      predicate: predicate, limit: 100,
                                      sortDescriptors: nil) { _, results, _ in
                continuation.resume(returning: results?.count ?? 0)
            }
            store.execute(query)
        }
        return summary
    }
}
