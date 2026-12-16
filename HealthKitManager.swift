import Foundation
import HealthKit

/// Connexion Apple Santé (HealthKit), dans les deux sens :
/// - écrit les calories et les macros de chaque nouveau repas ;
/// - écrit chaque pesée saisie dans assiette ;
/// - lit les pesées de Santé (dernière année) pour alimenter la courbe
///   et le poids du profil quand Santé a plus récent.
/// Tout est silencieux en cas d'indisponibilité ou de refus : l'app ne
/// plante jamais à cause de Santé, et fonctionne sans elle.
@MainActor final class HealthKitManager {
    static let shared = HealthKitManager()

    enum Status { case unknown, unavailable, authorized, denied }

    private(set) var status: Status = .unknown

    private let store = HKHealthStore()

    private static let energyType = HKQuantityType(.dietaryEnergyConsumed)
    private static let proteinType = HKQuantityType(.dietaryProtein)
    private static let fatType = HKQuantityType(.dietaryFatTotal)
    private static let carbsType = HKQuantityType(.dietaryCarbohydrates)
    private static let bodyMassType = HKQuantityType(.bodyMass)

    /// Types écrits dans Santé : calories, macros et poids.
    private var writeTypes: Set<HKSampleType> {
        [Self.energyType, Self.proteinType, Self.fatType, Self.carbsType, Self.bodyMassType]
    }
    /// Types lus depuis Santé : le poids uniquement.
    private var readTypes: Set<HKObjectType> { [Self.bodyMassType] }

    /// Évite les lectures en double (ouverture + retour au premier plan
    /// déclenchent la synchro presque en même temps).
    private var lastWeightFetch: Date?

    private init() { refreshStatus() }

    func refreshStatus() {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        // Autorisation partielle = connectée : un seul type d'écriture
        // accordé suffit, les autres sont filtrés à l'enregistrement.
        let statuses = writeTypes.map { store.authorizationStatus(for: $0) }
        if statuses.contains(.sharingAuthorized) {
            status = .authorized
        } else if statuses.allSatisfy({ $0 == .sharingDenied }) {
            status = .denied
        } else {
            status = .unknown
        }
    }

    /// Demande l'autorisation Santé (feuille système) : écriture des
    /// calories, macros et poids, lecture du poids. Présentée au premier
    /// usage (activation de la synchro) ; si l'utilisateur refuse tout ou
    /// partie, l'app continue sans Santé, sans insister.
    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return }
        do {
            try await store.requestAuthorization(toShare: writeTypes, read: readTypes)
        } catch {
            // Refus ou erreur : on reste silencieux, l'app fonctionne sans Santé.
        }
        // La lecture du poids a été demandée (accordée ou non) : on ne
        // représentera pas la feuille à chaque ouverture.
        UserDefaults.standard.set(true, forKey: "healthWeightAuthRequested")
        refreshStatus()
    }

    /// Synchro complète du poids, appelée à l'ouverture et à chaque retour
    /// dans l'app quand la synchro Santé est activée. Au tout premier usage
    /// (autorisation jamais demandée pour la lecture du poids), la feuille
    /// système est présentée une fois, puis les pesées sont lues.
    /// Renvoie les pesées Santé à fusionner (vide si refus/indisponible).
    func syncWeights() async -> [WeightEntry] {
        guard HKHealthStore.isHealthDataAvailable() else { status = .unavailable; return [] }
        if !UserDefaults.standard.bool(forKey: "healthWeightAuthRequested") {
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

    /// Enregistre un repas dans Santé (énergie + 3 macros, datés de l'entrée).
    /// Appelé uniquement pour les nouveaux ajouts, jamais pour l'historique.
    /// Chaque type n'est écrit que s'il est autorisé : un refus partiel
    /// (ex. protéines refusées) n'empêche pas le reste.
    func save(_ entry: Entry) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        func sample(_ type: HKQuantityType, _ value: Double, _ unit: HKUnit) -> HKQuantitySample? {
            guard store.authorizationStatus(for: type) == .sharingAuthorized else { return nil }
            return HKQuantitySample(type: type, quantity: HKQuantity(unit: unit, doubleValue: value),
                                    start: entry.date, end: entry.date)
        }
        let samples = [
            sample(Self.energyType, entry.m.kcal, .kilocalorie()),
            sample(Self.proteinType, entry.m.p, .gram()),
            sample(Self.fatType, entry.m.l, .gram()),
            sample(Self.carbsType, entry.m.g, .gram())
        ].compactMap { $0 }
        guard !samples.isEmpty else { return }
        try? await store.save(samples)
    }

    /// Enregistre une pesée saisie dans assiette dans Santé, datée de la pesée.
    func saveWeight(_ entry: WeightEntry) async {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard store.authorizationStatus(for: Self.bodyMassType) == .sharingAuthorized else { return }
        let sample = HKQuantitySample(
            type: Self.bodyMassType,
            quantity: HKQuantity(unit: .gramUnit(with: .kilo), doubleValue: entry.kg),
            start: entry.date, end: entry.date)
        try? await store.save(sample)
    }
}

