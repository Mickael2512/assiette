import SwiftUI
import WidgetKit

/// Les quatre repas de la journée, dans l'ordre d'affichage :
/// petit déjeuner, déjeuner, dîner, collation.
enum Meal: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, dinner, snack
    var id: String { rawValue }
    var title: String {
        switch self {
        case .breakfast: return NSLocalizedString("Petit déjeuner", comment: "")
        case .lunch: return NSLocalizedString("Déjeuner", comment: "")
        case .dinner: return NSLocalizedString("Dîner", comment: "")
        case .snack: return NSLocalizedString("Collation", comment: "")
        }
    }
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .dinner: return "moon.fill"
        case .snack: return "carrot.fill"
        }
    }
    var color: Color {
        switch self {
        case .breakfast: return Palette.amber
        case .lunch: return Palette.primary
        case .dinner: return Palette.lavender
        case .snack: return Palette.coral
        }
    }
    /// Libellé court pour le sélecteur de repas de l'écran d'ajout.
    var shortTitle: String {
        switch self {
        case .breakfast: return NSLocalizedString("Petit déj.", comment: "")
        case .lunch: return NSLocalizedString("Déjeuner", comment: "")
        case .dinner: return NSLocalizedString("Dîner", comment: "")
        case .snack: return NSLocalizedString("Collation", comment: "")
        }
    }

    /// Part suggérée des calories du jour pour ce repas
    /// (25 % petit déjeuner, 35 % déjeuner, 30 % dîner, 10 % collation).
    var suggestedShare: Double {
        switch self {
        case .breakfast: return 0.25
        case .lunch: return 0.35
        case .dinner: return 0.30
        case .snack: return 0.10
        }
    }
    /// Calories suggérées pour ce repas, d'après l'objectif du jour.
    func suggestedKcal(dailyGoal: Double) -> Int {
        Int((dailyGoal * suggestedShare).rounded())
    }

    /// Migration d'un ancien libellé libre vers le créneau structuré :
    /// mots-clés d'abord, sinon créneau selon l'heure de l'entrée
    /// (avant 10 h : petit déjeuner, avant 15 h : déjeuner,
    /// avant 21 h : dîner, sinon collation).
    static func fromLegacyLabel(_ label: String, at date: Date) -> Meal {
        let t = label.lowercased()
        if t.contains("petit") { return .breakfast }
        if t.contains("déj") || t.contains("dej") { return .lunch }
        if t.contains("dîn") || t.contains("din") { return .dinner }
        if t.contains("collation") || t.contains("en-cas") || t.contains("snack")
            || t.contains("goûter") || t.contains("gouter") { return .snack }
        let hour = Calendar.current.component(.hour, from: date)
        if hour < 10 { return .breakfast }
        if hour < 15 { return .lunch }
        if hour < 21 { return .dinner }
        return .snack
    }
}

/// Macros d'un aliment (pour 100 g ou pour une portion) : calories,
/// protéines, lipides, glucides, plus 19 nutriments détaillés façon Yazio.
/// Les détaillés sont optionnels : nil = inconnu (ancienne entrée, recette
/// estimée par l'IA, valeur absente de la source) — jamais un faux zéro.
/// L'ancien `assiette.json`, sans ces clés, se décode avec nil partout
/// (clé absente + Optional dans le Codable synthétisé).
struct Macros: Codable, Hashable {
    var kcal = 0.0, p = 0.0, l = 0.0, g = 0.0
    // Nutriments détaillés (nil = inconnu), ajoutés après kcal/p/l/g
    // pour ne casser aucun appel existant.
    var water: Double? = nil               // g
    var sugars: Double? = nil              // g
    var fibers: Double? = nil              // g
    var alcohol: Double? = nil             // g
    var saturatedFat: Double? = nil        // g
    var monounsaturatedFat: Double? = nil  // g
    var polyunsaturatedFat: Double? = nil  // g
    var cholesterol: Double? = nil         // mg
    var salt: Double? = nil                // g
    var sodium: Double? = nil              // mg
    var calcium: Double? = nil             // mg
    var iron: Double? = nil                // mg
    var magnesium: Double? = nil           // mg
    var potassium: Double? = nil           // mg
    var zinc: Double? = nil                // mg
    var vitaminC: Double? = nil            // mg
    var vitaminD: Double? = nil            // µg
    var vitaminE: Double? = nil            // mg
    var vitaminK: Double? = nil            // µg

    /// Valeur assainie : jamais NaN/infini/négative/énorme, pour que
    /// les `Int(...)` d'affichage ne plantent jamais (IA, saisie,
    /// fichier relu). Bornes très au-delà de tout aliment réel.
    static func sane(_ v: Double, max cap: Double = 100000) -> Double {
        v.isFinite ? min(max(v, 0), cap) : 0
    }
    static func sane(_ v: Double?, max cap: Double = 1000000) -> Double? {
        v.map { sane($0, max: cap) }
    }

    init(kcal: Double = 0, p: Double = 0, l: Double = 0, g: Double = 0,
         water: Double? = nil, sugars: Double? = nil, fibers: Double? = nil,
         alcohol: Double? = nil, saturatedFat: Double? = nil,
         monounsaturatedFat: Double? = nil, polyunsaturatedFat: Double? = nil,
         cholesterol: Double? = nil, salt: Double? = nil, sodium: Double? = nil,
         calcium: Double? = nil, iron: Double? = nil, magnesium: Double? = nil,
         potassium: Double? = nil, zinc: Double? = nil, vitaminC: Double? = nil,
         vitaminD: Double? = nil, vitaminE: Double? = nil, vitaminK: Double? = nil) {
        self.kcal = Self.sane(kcal)
        self.p = Self.sane(p, max: 10000)
        self.l = Self.sane(l, max: 10000)
        self.g = Self.sane(g, max: 10000)
        self.water = Self.sane(water); self.sugars = Self.sane(sugars)
        self.fibers = Self.sane(fibers); self.alcohol = Self.sane(alcohol)
        self.saturatedFat = Self.sane(saturatedFat)
        self.monounsaturatedFat = Self.sane(monounsaturatedFat)
        self.polyunsaturatedFat = Self.sane(polyunsaturatedFat)
        self.cholesterol = Self.sane(cholesterol); self.salt = Self.sane(salt)
        self.sodium = Self.sane(sodium); self.calcium = Self.sane(calcium)
        self.iron = Self.sane(iron); self.magnesium = Self.sane(magnesium)
        self.potassium = Self.sane(potassium); self.zinc = Self.sane(zinc)
        self.vitaminC = Self.sane(vitaminC); self.vitaminD = Self.sane(vitaminD)
        self.vitaminE = Self.sane(vitaminE); self.vitaminK = Self.sane(vitaminK)
    }

    /// Décodage tolérant et assaini (anciens fichiers, valeurs extrêmes).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func d(_ k: CodingKeys) -> Double { (try? c.decodeIfPresent(Double.self, forKey: k)) ?? nil ?? 0 }
        func o(_ k: CodingKeys) -> Double? { (try? c.decodeIfPresent(Double.self, forKey: k)) ?? nil }
        self.init(kcal: d(.kcal), p: d(.p), l: d(.l), g: d(.g),
                  water: o(.water), sugars: o(.sugars), fibers: o(.fibers),
                  alcohol: o(.alcohol), saturatedFat: o(.saturatedFat),
                  monounsaturatedFat: o(.monounsaturatedFat),
                  polyunsaturatedFat: o(.polyunsaturatedFat),
                  cholesterol: o(.cholesterol), salt: o(.salt), sodium: o(.sodium),
                  calcium: o(.calcium), iron: o(.iron), magnesium: o(.magnesium),
                  potassium: o(.potassium), zinc: o(.zinc), vitaminC: o(.vitaminC),
                  vitaminD: o(.vitaminD), vitaminE: o(.vitaminE), vitaminK: o(.vitaminK))
    }
    private enum CodingKeys: String, CodingKey {
        case kcal, p, l, g, water, sugars, fibers, alcohol, saturatedFat
        case monounsaturatedFat, polyunsaturatedFat, cholesterol, salt, sodium
        case calcium, iron, magnesium, potassium, zinc, vitaminC, vitaminD
        case vitaminE, vitaminK
    }

    /// Somme de deux valeurs détaillées : le total ne compte que les
    /// valeurs connues ; inconnu + inconnu reste inconnu.
    private static func add(_ a: Double?, _ b: Double?) -> Double? {
        switch (a, b) {
        case let (x?, y?): return x + y
        case let (x?, nil): return x
        case let (nil, y?): return y
        case (nil, nil): return nil
        }
    }

    static func + (a: Macros, b: Macros) -> Macros {
        Macros(kcal: a.kcal + b.kcal, p: a.p + b.p, l: a.l + b.l, g: a.g + b.g,
               water: add(a.water, b.water),
               sugars: add(a.sugars, b.sugars),
               fibers: add(a.fibers, b.fibers),
               alcohol: add(a.alcohol, b.alcohol),
               saturatedFat: add(a.saturatedFat, b.saturatedFat),
               monounsaturatedFat: add(a.monounsaturatedFat, b.monounsaturatedFat),
               polyunsaturatedFat: add(a.polyunsaturatedFat, b.polyunsaturatedFat),
               cholesterol: add(a.cholesterol, b.cholesterol),
               salt: add(a.salt, b.salt),
               sodium: add(a.sodium, b.sodium),
               calcium: add(a.calcium, b.calcium),
               iron: add(a.iron, b.iron),
               magnesium: add(a.magnesium, b.magnesium),
               potassium: add(a.potassium, b.potassium),
               zinc: add(a.zinc, b.zinc),
               vitaminC: add(a.vitaminC, b.vitaminC),
               vitaminD: add(a.vitaminD, b.vitaminD),
               vitaminE: add(a.vitaminE, b.vitaminE),
               vitaminK: add(a.vitaminK, b.vitaminK))
    }
    func scaled(_ f: Double) -> Macros {
        let f = f.isFinite ? min(max(f, 0), 1000) : 0
        return Macros(kcal: kcal * f, p: p * f, l: l * f, g: g * f,
               water: water.map { $0 * f },
               sugars: sugars.map { $0 * f },
               fibers: fibers.map { $0 * f },
               alcohol: alcohol.map { $0 * f },
               saturatedFat: saturatedFat.map { $0 * f },
               monounsaturatedFat: monounsaturatedFat.map { $0 * f },
               polyunsaturatedFat: polyunsaturatedFat.map { $0 * f },
               cholesterol: cholesterol.map { $0 * f },
               salt: salt.map { $0 * f },
               sodium: sodium.map { $0 * f },
               calcium: calcium.map { $0 * f },
               iron: iron.map { $0 * f },
               magnesium: magnesium.map { $0 * f },
               potassium: potassium.map { $0 * f },
               zinc: zinc.map { $0 * f },
               vitaminC: vitaminC.map { $0 * f },
               vitaminD: vitaminD.map { $0 * f },
               vitaminE: vitaminE.map { $0 * f },
               vitaminK: vitaminK.map { $0 * f })
    }
    /// Soustraction champ par champ, bornée à zéro : sert aux deltas
    /// d'ingrédients (remplacement, retrait) où `scaled(-1)` ne peut
    /// pas servir (le facteur négatif y est borné à 0). Un nutriment
    /// détaillé inconnu des deux côtés reste inconnu.
    func subtracting(_ other: Macros) -> Macros {
        func sub(_ a: Double?, _ b: Double?) -> Double? {
            switch (a, b) {
            case let (x?, y?): return max(0, x - y)
            case let (x?, nil): return x
            case (nil, _): return nil
            }
        }
        return Macros(kcal: kcal - other.kcal, p: p - other.p,
                      l: l - other.l, g: g - other.g,
                      water: sub(water, other.water),
                      sugars: sub(sugars, other.sugars),
                      fibers: sub(fibers, other.fibers),
                      alcohol: sub(alcohol, other.alcohol),
                      saturatedFat: sub(saturatedFat, other.saturatedFat),
                      monounsaturatedFat: sub(monounsaturatedFat, other.monounsaturatedFat),
                      polyunsaturatedFat: sub(polyunsaturatedFat, other.polyunsaturatedFat),
                      cholesterol: sub(cholesterol, other.cholesterol),
                      salt: sub(salt, other.salt),
                      sodium: sub(sodium, other.sodium),
                      calcium: sub(calcium, other.calcium),
                      iron: sub(iron, other.iron),
                      magnesium: sub(magnesium, other.magnesium),
                      potassium: sub(potassium, other.potassium),
                      zinc: sub(zinc, other.zinc),
                      vitaminC: sub(vitaminC, other.vitaminC),
                      vitaminD: sub(vitaminD, other.vitaminD),
                      vitaminE: sub(vitaminE, other.vitaminE),
                      vitaminK: sub(vitaminK, other.vitaminK))
    }

    /// Ligne compacte des listes de résultats : entiers, lisibilité
    /// d'abord (capture Skyr 19/12 : le détail, lui, a les virgules).
    var line: String { "\(Units.energyText(kcal)) · P \(Int(p.rounded())) · L \(Int(l.rounded())) · G \(Int(g.rounded()))" }

    /// Nombre à une décimale, séparateur de la langue de l'appareil
    /// (virgule en français, point en anglais) : « 9,0 » / « 9.0 ».
    static func decimal1(_ v: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = 1
        f.maximumFractionDigits = 1
        f.locale = Locale.current
        return f.string(from: NSNumber(value: sane(v))) ?? "0"
    }

    /// Ligne du détail produit (fiche dépliée, ligne quantité) :
    /// macros à une décimale comme sur l'emballage, pour que
    /// « L 0 » ne masque plus un vrai 0,1 g (capture Skyr Danone
    /// 19/12 : emballage P 9,0 · L 0,1 · G 3,4).
    var lineDetailed: String {
        "\(Units.energyText(kcal)) · P \(Self.decimal1(p)) · L \(Self.decimal1(l)) · G \(Self.decimal1(g))"
    }
}

/// Sexe de l'utilisateur (formule de Mifflin-St Jeor).
enum Sexe: String, Codable, CaseIterable, Identifiable {
    case homme, femme
    var id: String { rawValue }
    var title: String { self == .homme ? NSLocalizedString("Homme", comment: "") : NSLocalizedString("Femme", comment: "") }
    /// Ajustement du métabolisme de base : + 5 pour un homme, − 161 pour une femme.
    var bmrOffset: Double { self == .homme ? 5 : -161 }
}

/// Niveau d'activité physique (façon Yazio), avec le facteur multiplicateur
/// du métabolisme de base (Mifflin-St Jeor).
enum ActivityLevel: String, Codable, CaseIterable, Identifiable {
    case sedentary, light, moderate, veryActive
    var id: String { rawValue }
    var title: String {
        switch self {
        case .sedentary: return NSLocalizedString("Sédentaire", comment: "")
        case .light: return NSLocalizedString("Peu actif", comment: "")
        case .moderate: return NSLocalizedString("Moyennement actif", comment: "")
        case .veryActive: return NSLocalizedString("Très actif", comment: "")
        }
    }
    var detail: String {
        switch self {
        case .sedentary: return NSLocalizedString("Je travaille assis(e) au bureau et je marche peu", comment: "")
        case .light: return NSLocalizedString("Je marche un peu chaque jour, quelques déplacements", comment: "")
        case .moderate: return NSLocalizedString("Je suis souvent debout ou je marche beaucoup (p. ex. : professeur, vendeur)", comment: "")
        case .veryActive: return NSLocalizedString("Métier physique ou sport intense régulier (p. ex. : ouvrier)", comment: "")
        }
    }
    var factor: Double {
        switch self {
        case .sedentary: return 1.2
        case .light: return 1.375
        case .moderate: return 1.55
        case .veryActive: return 1.725
        }
    }
}

/// Objectif de poids (façon Yazio). L'ajustement des calories ne passe plus
/// par un facteur fixe : il est calculé d'après le rythme choisi
/// (`paceKgPerWeek`) dans `NutritionCalc.recommendedGoal`.
enum Goal: String, Codable, CaseIterable, Identifiable {
    case lose, maintain, gain, muscle
    var id: String { rawValue }
    var title: String {
        switch self {
        case .lose: return NSLocalizedString("Perdre du poids", comment: "")
        case .maintain: return NSLocalizedString("Stabiliser son poids", comment: "")
        case .gain: return NSLocalizedString("Prendre du poids", comment: "")
        case .muscle: return NSLocalizedString("Se muscler", comment: "")
        }
    }
    var detail: String {
        switch self {
        case .lose: return NSLocalizedString("Brûler les graisses, en douceur et durablement", comment: "")
        case .maintain: return NSLocalizedString("Garder mon poids actuel", comment: "")
        case .gain: return NSLocalizedString("Prendre de la masse, progressivement", comment: "")
        case .muscle: return NSLocalizedString("Prendre du muscle, avec plus de protéines", comment: "")
        }
    }
    var shortTitle: String {
        switch self {
        case .lose: return NSLocalizedString("Perdre", comment: "")
        case .maintain: return NSLocalizedString("Stabiliser", comment: "")
        case .gain: return NSLocalizedString("Prendre", comment: "")
        case .muscle: return NSLocalizedString("Muscler", comment: "")
        }
    }
    /// Facteur conservé pour compatibilité (l'objectif calorique est
    /// désormais calculé d'après le rythme, voir `NutritionCalc`).
    var factor: Double {
        switch self {
        case .lose: return 0.80
        case .maintain: return 1.0
        case .gain: return 1.10
        case .muscle: return 1.05
        }
    }
    /// Vrai quand l'objectif demande un rythme (perte ou prise de poids).
    var needsPace: Bool { self == .lose || self == .gain }
}

/// Mode de jeûne intermittent.
enum FastingMode: String, Codable, CaseIterable, Identifiable {
    case off, fast16, fast18, fast20, omad, custom
    var id: String { rawValue }
    var title: String {
        switch self {
        case .off: return NSLocalizedString("Pas de jeûne", comment: "")
        case .fast16: return "16:8"
        case .fast18: return "18:6"
        case .fast20: return "20:4"
        case .omad: return "OMAD 23:1"
        case .custom: return NSLocalizedString("Personnalisé", comment: "")
        }
    }
    /// Heures de jeûne du mode prédéfini (nil pour « Pas de jeûne » et « Personnalisé »).
    var fastingHours: Int? {
        switch self {
        case .off: return nil
        case .fast16: return 16
        case .fast18: return 18
        case .fast20: return 20
        case .omad: return 23
        case .custom: return nil
        }
    }
}

/// Réglages du jeûne intermittent. La fenêtre de repas commence à
/// `windowStartHour`:`windowStartMinute` (défaut 12:00) et dure
/// `24 − heures de jeûne` (8 h pour 16:8, 1 h pour OMAD). Le jeûne ne
/// modifie pas le calcul des calories (TDEE inchangé) : il organise
/// seulement les repas.
struct FastingSettings: Codable {
    var mode: FastingMode = .off
    /// Heure de début de la fenêtre de repas (0–23), défaut 12.
    var windowStartHour: Int = 12
    /// Minutes de début de la fenêtre de repas (0–59), défaut 0.
    var windowStartMinute: Int = 0
    /// Heures de jeûne du mode personnalisé (12–23), défaut 16.
    var customFastingHours: Int = 16

    var fastingHours: Int? {
        mode == .custom ? customFastingHours : mode.fastingHours
    }
    var eatingHours: Int? {
        guard let f = fastingHours else { return nil }
        return 24 - f
    }

    /// État du jeûne à un instant donné (nil si le jeûne est désactivé).
    /// La fenêtre peut déborder sur le lendemain (ex. début 20:00, 8 h
    /// de repas → fin 04:00) : on regarde aussi la fenêtre de la veille.
    func status(at now: Date = Date()) -> FastingStatus? {
        guard let eat = eatingHours else { return nil }
        let cal = Calendar.current
        let startOfDay = cal.startOfDay(for: now)
        guard let windowStart = cal.date(byAdding: .minute, value: windowStartHour * 60 + windowStartMinute, to: startOfDay) else { return nil }
        let windowEnd = windowStart.addingTimeInterval(TimeInterval(eat * 3600))
        if now >= windowStart && now < windowEnd { return .eating(endsAt: windowEnd) }
        if now < windowStart {
            let prevStart = cal.date(byAdding: .day, value: -1, to: windowStart)!
            let prevEnd = prevStart.addingTimeInterval(TimeInterval(eat * 3600))
            if now < prevEnd { return .eating(endsAt: prevEnd) }
            return .fasting(resumesAt: windowStart)
        }
        let nextStart = cal.date(byAdding: .day, value: 1, to: windowStart)!
        return .fasting(resumesAt: nextStart)
    }
}

extension FastingSettings {
    enum CodingKeys: String, CodingKey { case mode, windowStartHour, windowStartMinute, customFastingHours }

    /// Décodage rétrocompatible : un ancien `assiette.json` sans
    /// `windowStartMinute` se charge avec minute = 0, sans réinitialiser
    /// les réglages de jeûne. Dans une extension pour conserver
    /// l'initialiseur memberwise.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        mode = try c.decode(FastingMode.self, forKey: .mode)
        windowStartHour = try c.decode(Int.self, forKey: .windowStartHour)
        windowStartMinute = try c.decodeIfPresent(Int.self, forKey: .windowStartMinute) ?? 0
        customFastingHours = try c.decode(Int.self, forKey: .customFastingHours)
    }
}

/// État du jeûne à un instant donné.
enum FastingStatus {
    case eating(endsAt: Date)
    case fasting(resumesAt: Date)

    var isEating: Bool {
        if case .eating = self { return true }
        return false
    }
    /// Heure de reprise de la fenêtre de repas (fin du jeûne).
    var resumeTime: Date? {
        if case .fasting(let d) = self { return d }
        return nil
    }
}

/// Profil de l'utilisateur, saisi au premier lancement, modifiable dans Réglages.
/// `paceKgPerWeek` : rythme visé pour perdre ou prendre du poids (kg/semaine,
/// défaut 0,5). `targetWeightKg` : poids cible facultatif (nil si non renseigné).
struct UserProfile: Codable {
    var firstName: String
    var birthDate: Date
    var sex: Sexe
    var heightCm: Double
    var weightKg: Double
    var activity: ActivityLevel
    var goal: Goal
    var paceKgPerWeek: Double
    var targetWeightKg: Double?

    init(firstName: String, birthDate: Date, sex: Sexe, heightCm: Double, weightKg: Double,
         activity: ActivityLevel, goal: Goal, paceKgPerWeek: Double = 0.5, targetWeightKg: Double? = nil) {
        self.firstName = firstName; self.birthDate = birthDate; self.sex = sex
        self.heightCm = heightCm; self.weightKg = weightKg
        self.activity = activity; self.goal = goal
        self.paceKgPerWeek = paceKgPerWeek; self.targetWeightKg = targetWeightKg
    }

    enum CodingKeys: String, CodingKey {
        case firstName, birthDate, sex, heightCm, weightKg, activity, goal, paceKgPerWeek, targetWeightKg
    }

    /// Décodage défensif : les deux nouveaux champs sont lus avec
    /// `decodeIfPresent` (un ancien profil se charge avec rythme 0,5 et
    /// sans poids cible) ; l'ancien niveau « active » (facteur 1,55),
    /// supprimé au passage à 4 niveaux, est migré vers « moderate »
    /// (même facteur 1,55 : les objectifs calculés ne changent pas).
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        firstName = try c.decode(String.self, forKey: .firstName)
        birthDate = try c.decode(Date.self, forKey: .birthDate)
        sex = try c.decode(Sexe.self, forKey: .sex)
        heightCm = try c.decode(Double.self, forKey: .heightCm)
        weightKg = try c.decode(Double.self, forKey: .weightKg)
        if let a = try? c.decode(ActivityLevel.self, forKey: .activity) {
            activity = a
        } else if let raw = try? c.decode(String.self, forKey: .activity), raw == "active" {
            activity = .moderate
        } else {
            activity = .moderate
        }
        goal = try c.decodeIfPresent(Goal.self, forKey: .goal) ?? .maintain
        paceKgPerWeek = try c.decodeIfPresent(Double.self, forKey: .paceKgPerWeek) ?? 0.5
        targetWeightKg = try c.decodeIfPresent(Double.self, forKey: .targetWeightKg)
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(firstName, forKey: .firstName)
        try c.encode(birthDate, forKey: .birthDate)
        try c.encode(sex, forKey: .sex)
        try c.encode(heightCm, forKey: .heightCm)
        try c.encode(weightKg, forKey: .weightKg)
        try c.encode(activity, forKey: .activity)
        try c.encode(goal, forKey: .goal)
        try c.encode(paceKgPerWeek, forKey: .paceKgPerWeek)
        try c.encodeIfPresent(targetWeightKg, forKey: .targetWeightKg)
    }

    /// Nombre de semaines estimé pour atteindre le poids cible au rythme
    /// choisi (nil sans poids cible, ou si le rythme est nul).
    var estimatedWeeksToTarget: Int? {
        guard let t = targetWeightKg, paceKgPerWeek > 0 else { return nil }
        let diff = abs(t - weightKg)
        guard diff > 0 else { return nil }
        return Int((diff / paceKgPerWeek).rounded(.up))
    }
}

/// Calculs nutritionnels personnalisés — formule de Mifflin-St Jeor.
/// BMR = (10 × poids kg) + (6,25 × taille cm) − (5 × âge) + 5 (homme) ou − 161 (femme).
/// TDEE = BMR × facteur d'activité (1,2 / 1,375 / 1,55 / 1,725).
/// Objectif calorique : perte = TDEE − rythme × 7700 / 7 (déficit plafonné à
/// 25 % du TDEE, plancher 1 200 kcal) ; prise = TDEE + rythme × 7700 / 7
/// (surplus plafonné à 25 % du TDEE) ; muscle = TDEE × 1,05 ; maintien = TDEE.
/// Macros : protéines 1,8 g/kg (2,0 g/kg pour « Se muscler ») ; lipides 25 %
/// des kcal (÷ 9) ; glucides = kcal restantes ÷ 4.
/// Les kcal sont arrondies à la dizaine, les macros à l'unité.
enum NutritionCalc {
    static func age(birthDate: Date, at date: Date = Date()) -> Int {
        Calendar.current.dateComponents([.year], from: birthDate, to: date).year ?? 0
    }

    static func bmr(_ p: UserProfile) -> Double {
        10 * p.weightKg + 6.25 * p.heightCm - 5 * Double(age(birthDate: p.birthDate)) + p.sex.bmrOffset
    }

    static func tdee(_ p: UserProfile) -> Double { bmr(p) * p.activity.factor }

    static func recommendedGoal(_ p: UserProfile) -> Macros {
        let tdee = tdee(p)
        let kcal: Double
        switch p.goal {
        case .lose:
            let deficit = min(p.paceKgPerWeek * 7700 / 7, tdee * 0.25)
            kcal = max(1200, tdee - deficit)
        case .gain:
            let surplus = min(p.paceKgPerWeek * 7700 / 7, tdee * 0.25)
            kcal = tdee + surplus
        case .muscle:
            kcal = tdee * 1.05
        case .maintain:
            kcal = tdee
        }
        let roundedKcal = (kcal / 10).rounded() * 10
        let proteinPerKg = p.goal == .muscle ? 2.0 : 1.8
        let protein = (proteinPerKg * p.weightKg).rounded()
        let fat = (roundedKcal * 0.25 / 9).rounded()
        let carbs = max(0, (roundedKcal - protein * 4 - fat * 9) / 4).rounded()
        return Macros(kcal: roundedKcal, p: protein, l: fat, g: carbs)
    }
}

/// Ingrédient figé dans une copie de recette au journal (ou dans une
/// recette créée manuellement) : nom, quantité affichée, grammes et
/// valeurs pour 100 g quand ils sont connus, macros de la quantité
/// affichée. `isEstimated` = quantité ou valeurs déduites (ligne en
/// texte libre mal structurée, repli générique) : jamais présenté
/// comme exact. `originalLine` garde la ligne d'origine de la
/// recette quand le snapshot vient d'un texte libre.
struct RecipeIngredientSnapshot: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var quantityText: String
    var grams: Double?
    var per100: Macros?
    var macros: Macros
    var isEstimated: Bool
    var originalLine: String?
}

extension RecipeIngredientSnapshot {
    /// Même ingrédient à une autre échelle (portions changées) :
    /// grammes et macros suivent, valeurs pour 100 g inchangées,
    /// quantité affichée mise à l'échelle (grammes toujours visibles
    /// quand ils sont connus).
    func scaled(by factor: Double) -> RecipeIngredientSnapshot {
        var out = self
        out.grams = grams.map { $0 * factor }
        out.macros = macros.scaled(factor)
        out.quantityText = scaledQuantityText(quantityText, factor: factor)
        return out
    }

    /// Égalité de contenu, identité ignorée : sert à savoir si la
    /// copie du journal a été modifiée par rapport à l'original.
    func hasSameContent(as other: RecipeIngredientSnapshot) -> Bool {
        name == other.name && quantityText == other.quantityText
            && grams == other.grams && per100 == other.per100
            && macros == other.macros && isEstimated == other.isEstimated
            && originalLine == other.originalLine
    }
}

/// Quantité affichée mise à l'échelle : le nombre en tête (« 2 c. à
/// soupe », « 1 portion ») et les grammes entre parenthèses
/// (« (27 g) ») suivent le facteur ; à défaut, le dernier « N g » de
/// la chaîne (« Marque · 100 g »). Sans nombre reconnu, la chaîne
/// est renvoyée telle quelle plutôt que cassée.
func scaledQuantityText(_ text: String, factor: Double) -> String {
    guard factor != 1, factor.isFinite, factor > 0 else { return text }
    func scaledNumber(_ raw: String) -> String {
        let v = Double(raw.replacingOccurrences(of: ",", with: ".")) ?? 0
        return formatQty(v * factor)
    }
    var out = text
    var scaledHead = false
    if let rx = try? NSRegularExpression(pattern: #"^(\d+(?:[.,]\d+)?)(\s*/\s*(\d+(?:[.,]\d+)?))?"#),
       let m = rx.firstMatch(in: out, range: NSRange(out.startIndex..., in: out)),
       let headRange = Range(m.range, in: out),
       let firstRange = Range(m.range(at: 1), in: out) {
        var value = Double(out[firstRange].replacingOccurrences(of: ",", with: ".")) ?? 0
        if m.range(at: 3).location != NSNotFound,
           let denRange = Range(m.range(at: 3), in: out),
           let den = Double(out[denRange].replacingOccurrences(of: ",", with: ".")),
           den != 0 {
            value = value / den
        }
        let newValue = value * factor
        out = formatQty(newValue) + String(out[headRange.upperBound...])
        scaledHead = true
        // Accord de « portion(s) » après mise à l'échelle.
        if newValue == 1, out.hasSuffix(" portions") {
            out = String(out.dropLast())
        } else if newValue != 1, out.hasSuffix(" portion") {
            out += "s"
        }
    }
    // Grammes entre parenthèses : « 2 c. à soupe (27 g) ».
    if let rx = try? NSRegularExpression(pattern: #"\((\d+(?:[.,]\d+)?)\s*g\)"#),
       let m = rx.firstMatch(in: out, range: NSRange(out.startIndex..., in: out)),
       let r = Range(m.range(at: 1), in: out) {
        out = String(out[..<r.lowerBound]) + scaledNumber(String(out[r]))
            + String(out[r.upperBound...])
        return out
    }
    if scaledHead { return out }
    // Dernier « N g » (« Marque · 100 g »).
    if let rx = try? NSRegularExpression(pattern: #"(\d+(?:[.,]\d+)?)(\s*g\b)"#) {
        let matches = rx.matches(in: out, range: NSRange(out.startIndex..., in: out))
        if let m = matches.last, let r = Range(m.range(at: 1), in: out) {
            out = String(out[..<r.lowerBound]) + scaledNumber(String(out[r]))
                + String(out[r.upperBound...])
        }
    }
    return out
}

/// Copie modifiable d'une recette dans le journal (ou dans le
/// planificateur) : la recette de base n'est jamais touchée, seuls
/// les ingrédients de cette copie changent. `ingredients` et
/// `originalIngredients` sont à l'échelle des `portions` choisies ;
/// changer les portions met les deux listes à l'échelle, donc
/// « Réinitialiser » rend les ingrédients d'origine en conservant
/// les portions courantes.
///
/// Total : tant que rien n'est modifié, exactement
/// `baseMacrosPerPortion × portions` (les valeurs de la recette,
/// jamais la somme des estimations d'ingrédients). Après un
/// changement, le delta (ingrédients courants − ingrédients
/// d'origine) s'ajoute à cette base : remplacement, quantité,
/// ajout et retrait recalculent immédiatement, les ingrédients
/// inchangés gardent leurs valeurs d'origine.
struct RecipeOccurrence: Codable, Hashable {
    var recipeID: UUID?
    var title: String
    var baseServings: Int
    var portions: Double
    var ingredients: [RecipeIngredientSnapshot]
    var originalIngredients: [RecipeIngredientSnapshot]
    var baseMacrosPerPortion: Macros
    var steps: [String]
    var category: String?

    /// Vrai dès qu'un ingrédient diffère de l'original (remplacé,
    /// quantité changée, ajouté, retiré). Changer les portions
    /// seules ne modifie pas la copie.
    var isModified: Bool {
        guard ingredients.count == originalIngredients.count else { return true }
        return zip(ingredients, originalIngredients).contains { pair in
            !pair.0.hasSameContent(as: pair.1)
        }
    }

    var totalMacros: Macros {
        let safePortions = portions.isFinite ? max(0, portions) : 1
        let base = baseMacrosPerPortion.scaled(safePortions)
        guard isModified else { return base }
        let current = ingredients.reduce(Macros()) { $0 + $1.macros }
        let original = originalIngredients.reduce(Macros()) { $0 + $1.macros }
        // Nutriments détaillés : seulement si la base les connaît
        // (sinon ils restent inconnus, jamais un total partiel
        // présenté comme complet).
        func detailed(_ baseValue: Double?,
                      _ keyPath: KeyPath<Macros, Double?>) -> Double? {
            guard let baseValue else { return nil }
            func sum(_ list: [RecipeIngredientSnapshot]) -> Double {
                list.compactMap { $0.macros[keyPath: keyPath] }.reduce(0, +)
            }
            return max(0, baseValue + sum(ingredients) - sum(originalIngredients))
        }
        return Macros(kcal: base.kcal + current.kcal - original.kcal,
                      p: base.p + current.p - original.p,
                      l: base.l + current.l - original.l,
                      g: base.g + current.g - original.g,
                      water: detailed(base.water, \.water),
                      sugars: detailed(base.sugars, \.sugars),
                      fibers: detailed(base.fibers, \.fibers),
                      alcohol: detailed(base.alcohol, \.alcohol),
                      saturatedFat: detailed(base.saturatedFat, \.saturatedFat),
                      monounsaturatedFat: detailed(base.monounsaturatedFat, \.monounsaturatedFat),
                      polyunsaturatedFat: detailed(base.polyunsaturatedFat, \.polyunsaturatedFat),
                      cholesterol: detailed(base.cholesterol, \.cholesterol),
                      salt: detailed(base.salt, \.salt),
                      sodium: detailed(base.sodium, \.sodium),
                      calcium: detailed(base.calcium, \.calcium),
                      iron: detailed(base.iron, \.iron),
                      magnesium: detailed(base.magnesium, \.magnesium),
                      potassium: detailed(base.potassium, \.potassium),
                      zinc: detailed(base.zinc, \.zinc),
                      vitaminC: detailed(base.vitaminC, \.vitaminC),
                      vitaminD: detailed(base.vitaminD, \.vitaminD),
                      vitaminE: detailed(base.vitaminE, \.vitaminE),
                      vitaminK: detailed(base.vitaminK, \.vitaminK))
    }

    /// Portions entre 0,25 et 10 : ingrédients courants et
    /// d'origine mis à l'échelle ensemble, le total non modifié
    /// reste exactement la base × portions.
    mutating func setPortions(_ newPortions: Double) {
        let clamped = newPortions.isFinite
            ? min(max(newPortions, 0.25), 10) : portions
        guard portions > 0, clamped != portions else {
            portions = clamped
            return
        }
        let factor = clamped / portions
        ingredients = ingredients.map { $0.scaled(by: factor) }
        originalIngredients = originalIngredients.map { $0.scaled(by: factor) }
        portions = clamped
    }

    /// Retour aux ingrédients d'origine, portions courantes
    /// conservées (l'original a suivi les changements de portions).
    mutating func resetToOriginal() {
        ingredients = originalIngredients
    }
}

struct Entry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var meal: Meal
    var name: String
    var detail: String
    var m: Macros
    var source: String
    /// Métadonnées produit (marque, catégories, portion connue) :
    /// elles pilotent les unités logiques à l'édition, aux récents,
    /// aux favoris et aux repas types. Optionnelles : les anciennes
    /// entrées sans ces champs se chargent telles quelles, aucune
    /// valeur de l'historique n'est réécrite. Jamais affichées
    /// (la marque reste dans le détail, comme avant).
    var brand: String?
    var categories: [String]?
    var portionGrams: Double?
    /// Scores/allergènes/additifs/labels connus de la fiche produit,
    /// affichés au détail. Optionnel : anciennes entrées inchangées.
    var info: FoodInfo?
    /// Copie modifiable de la recette quand l'entrée vient d'une
    /// recette : ingrédients figés à l'ajout, éditables sans toucher
    /// à la recette de base. Optionnel : les anciennes entrées sans
    /// ce champ se chargent telles quelles et gardent l'ancien
    /// éditeur de quantité.
    var recipeOccurrence: RecipeOccurrence?

    init(id: UUID = UUID(), date: Date, meal: Meal, name: String, detail: String, m: Macros, source: String,
         brand: String? = nil, categories: [String]? = nil, portionGrams: Double? = nil,
         info: FoodInfo? = nil, recipeOccurrence: RecipeOccurrence? = nil) {
        self.id = id; self.date = date; self.meal = meal
        self.name = name; self.detail = detail; self.m = m; self.source = source
        self.brand = brand; self.categories = categories
        self.portionGrams = portionGrams
        self.info = (info?.isEmpty == true) ? nil : info
        self.recipeOccurrence = recipeOccurrence
    }

    enum CodingKeys: String, CodingKey { case id, date, meal, name, detail, m, source, brand, categories, portionGrams, info, recipeOccurrence }

    /// Un ancien journal pouvait stocker le repas en texte libre : on le
    /// migre vers le créneau structuré (mots-clés, sinon heure de l'entrée).
    /// Un `assiette.json` normal (repas déjà structuré) se lit comme avant.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        date = try c.decode(Date.self, forKey: .date)
        if let mm = try? c.decode(Meal.self, forKey: .meal) {
            meal = mm
        } else if let label = try? c.decode(String.self, forKey: .meal) {
            meal = Meal.fromLegacyLabel(label, at: date)
        } else {
            meal = Meal.fromLegacyLabel("", at: date)
        }
        name = try c.decode(String.self, forKey: .name)
        detail = try c.decode(String.self, forKey: .detail)
        m = try c.decode(Macros.self, forKey: .m)
        source = try c.decodeIfPresent(String.self, forKey: .source) ?? ""
        brand = try c.decodeIfPresent(String.self, forKey: .brand)
        categories = try c.decodeIfPresent([String].self, forKey: .categories)
        portionGrams = try c.decodeIfPresent(Double.self, forKey: .portionGrams)
        info = try c.decodeIfPresent(FoodInfo.self, forKey: .info)
        // Occurrence illisible (champ futur, corruption) : dégrader
        // vers l'ancien éditeur plutôt que perdre l'entrée entière.
        recipeOccurrence = (try? c.decodeIfPresent(RecipeOccurrence.self, forKey: .recipeOccurrence)) ?? nil
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(id, forKey: .id)
        try c.encode(date, forKey: .date)
        try c.encode(meal, forKey: .meal)
        try c.encode(name, forKey: .name)
        try c.encode(detail, forKey: .detail)
        try c.encode(m, forKey: .m)
        try c.encode(source, forKey: .source)
        try c.encodeIfPresent(brand, forKey: .brand)
        try c.encodeIfPresent(categories, forKey: .categories)
        try c.encodeIfPresent(portionGrams, forKey: .portionGrams)
        try c.encodeIfPresent(info, forKey: .info)
        try c.encodeIfPresent(recipeOccurrence, forKey: .recipeOccurrence)
    }
}

struct Recipe: Codable, Identifiable {
    var id = UUID()
    var title: String
    var servings: Int
    var ingredients: [String]
    var steps: [String]
    var m: Macros
    var image: Data?
    /// Nom du fichier image dans Documents/recipe-images (remplace le Data embarqué dans le JSON).
    var imageFile: String?
    var url: String?
    /// Catégorie (Petit déjeuner, Plats, Salades, Desserts, Snacks) ; nil pour les anciennes recettes.
    var category: String?
    var isFavorite: Bool?
    /// Temps en minutes (nil = inconnu, jamais inventé).
    var prepMinutes: Int?
    var cookMinutes: Int?
    /// Ingrédients structurés figés à la création manuelle
    /// (quantités pour la recette entière, `servings` portions) :
    /// utilisés en priorité pour la copie modifiable du journal.
    /// Optionnel : les anciennes recettes sans ce champ gardent
    /// l'analyse de leurs lignes de texte, rien n'est réécrit.
    var structuredIngredients: [RecipeIngredientSnapshot]? = nil

    /// Données de l'image : lue depuis le fichier si présent, sinon depuis l'ancien champ embarqué.
    var imageData: Data? {
        if let f = imageFile {
            let url = Store.recipeImagesDir.appending(path: f)
            if let d = try? Data(contentsOf: url) { return d }
        }
        return image
    }
    var cooked = 0
    var lastCooked: Date?
    var created = Date()
}

extension Recipe {
    enum CodingKeys: String, CodingKey {
        case id, title, servings, ingredients, steps, m, image, imageFile
        case url, category, isFavorite, prepMinutes, cookMinutes
        case structuredIngredients, cooked, lastCooked, created
    }

    /// Décodage tolérant : ingrédients structurés illisibles =
    /// recette conservée sans eux (repli lignes de texte), jamais
    /// recette perdue. Anciennes recettes sans les champs récents
    /// se chargent avec leurs défauts.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func opt<T: Decodable>(_ type: T.Type, _ key: CodingKeys) -> T? {
            (try? c.decodeIfPresent(type, forKey: key)) ?? nil
        }
        id = opt(UUID.self, .id) ?? UUID()
        title = try c.decode(String.self, forKey: .title)
        servings = opt(Int.self, .servings) ?? 1
        ingredients = opt([String].self, .ingredients) ?? []
        steps = opt([String].self, .steps) ?? []
        m = opt(Macros.self, .m) ?? Macros()
        image = opt(Data.self, .image)
        imageFile = opt(String.self, .imageFile)
        url = opt(String.self, .url)
        category = opt(String.self, .category)
        isFavorite = opt(Bool.self, .isFavorite)
        prepMinutes = opt(Int.self, .prepMinutes)
        cookMinutes = opt(Int.self, .cookMinutes)
        structuredIngredients = opt([RecipeIngredientSnapshot].self, .structuredIngredients)
        cooked = opt(Int.self, .cooked) ?? 0
        lastCooked = opt(Date.self, .lastCooked)
        created = opt(Date.self, .created) ?? Date()
    }
}

struct Cand: Identifiable {
    // var (pas let) : l'identité doit pouvoir être conservée quand on
    // copie un candidat mis à l'échelle (portion ×0,5 à ×2, « Tout
    // ajouter ») ; un let initialisé est exclu de l'initialiseur
    // membre à membre, Cand(id:) ne compilait pas (build IPA #304).
    var id = UUID()
    var name: String
    var detail: String
    var m: Macros
    var source: String
    /// Marque, catégories et portion connue, propagées jusqu'à
    /// l'entrée du journal (unités logiques conservées partout).
    var brand: String = ""
    var categories: [String] = []
    var portionGrams: Double? = nil
    var info: FoodInfo? = nil
}

/// Aliment créé par l'utilisateur (valeurs pour 100 g).
struct CustomFood: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var per100: Macros
    /// Marque, type d'aliment (catégorie interne) et portion
    /// habituelle, optionnels : les anciens aliments perso sans ces
    /// champs se chargent tels quels, le type est alors déduit du nom.
    var brand: String?
    var categories: [String]?
    var portionGrams: Double?
}

/// Aliment mis en favori. `m` correspond à la quantité décrite par `detail`
/// (« 100 g » pour un aliment de base, ou la portion d'une entrée récente).
struct FavFood: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var detail: String
    var m: Macros
    var source: String
    /// Marque, catégories et portion du produit favori : rouvrir le
    /// favori redonne les mêmes unités logiques qu'à la recherche.
    var brand: String?
    var categories: [String]?
    var portionGrams: Double?
    var info: FoodInfo?
}

/// Un aliment d'un repas type : nom, quantité, macros et source, copiés
/// depuis une entrée du journal au moment de l'enregistrement.
struct SavedMealItem: Codable {
    var name: String
    var detail: String
    var m: Macros
    var source: String
    var brand: String?
    var categories: [String]?
    var portionGrams: Double?
    var info: FoodInfo?
    /// Copie modifiable de la recette, quand l'aliment du repas type
    /// vient d'une recette : elle suit le repas type et se retrouve
    /// au journal à chaque réajout. Optionnel, anciens repas types
    /// inchangés.
    var recipeOccurrence: RecipeOccurrence? = nil
}

extension SavedMealItem {
    enum CodingKeys: String, CodingKey {
        case name, detail, m, source, brand, categories, portionGrams, info, recipeOccurrence
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func opt<T: Decodable>(_ type: T.Type, _ key: CodingKeys) -> T? {
            (try? c.decodeIfPresent(type, forKey: key)) ?? nil
        }
        name = try c.decode(String.self, forKey: .name)
        detail = opt(String.self, .detail) ?? ""
        m = opt(Macros.self, .m) ?? Macros()
        source = opt(String.self, .source) ?? ""
        brand = opt(String.self, .brand)
        categories = opt([String].self, .categories)
        portionGrams = opt(Double.self, .portionGrams)
        info = opt(FoodInfo.self, .info)
        recipeOccurrence = opt(RecipeOccurrence.self, .recipeOccurrence)
    }
}

/// Un repas type, enregistré depuis un créneau du journal : il se réajoute
/// en un tap dans n'importe quel créneau (façon Yazio).
struct SavedMeal: Codable, Identifiable {
    var id = UUID()
    var name: String
    var items: [SavedMealItem]

    /// Calories totales du repas.
    var totalKcal: Double { items.reduce(0) { $0 + $1.m.kcal } }
}

/// Une pesée : date + poids en kg.
struct WeightEntry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var kg: Double
}

/// Tableau décodé élément par élément : un élément corrompu est ignoré au
/// lieu de faire échouer tout le décodage (et perdre le journal entier).
private struct LossyArray<Element: Decodable>: Decodable {
    var elements: [Element] = []
    init(from decoder: Decoder) throws {
        var container = try decoder.unkeyedContainer()
        while !container.isAtEnd {
            let before = container.currentIndex
            if let element = try? container.decode(Element.self) {
                elements.append(element)
            } else {
                _ = try? container.decode(Skip.self)
            }
            if container.currentIndex == before { break }
        }
    }
    private struct Skip: Decodable {}
}

@Observable final class Store {
    var entries: [Entry] = []
    var recipes: [Recipe] = []
    var goal = Macros(kcal: 2200, p: 140, l: 70, g: 250)
    var customFoods: [CustomFood] = []
    var favorites: [FavFood] = []
    /// Repas types enregistrés (réutilisables en un tap).
    var savedMeals: [SavedMeal] = []
    var profile: UserProfile?
    var fasting = FastingSettings()
    /// Eau bue par jour (ml), clé = jour « yyyy-MM-dd ».
    var waterByDay: [String: Int] = [:]
    /// Pesées enregistrées.
    var weightEntries: [WeightEntry] = []

    /// Les nouveaux champs sont lus avec `decodeIfPresent` : un `assiette.json`
    /// écrit par une ancienne version (sans `customFoods`, `favorites`, `profile`
    /// ni `fasting`) se charge quand même, avec des listes vides et sans profil
    /// ni jeûne. Aucune donnée existante perdue.
    /// Version du schéma de `assiette.json`. 1 = fichiers écrits avant
    /// l'ajout de ce champ (clé absente) ; 2 = champ présent. Toute future
    /// migration incrémente cette constante : au premier lancement, l'ancien
    /// fichier est copié dans Documents/backups avant d'être touché.
    static let currentSchemaVersion = 2

    private struct Snap: Codable {
        var schemaVersion: Int
        var entries: [Entry]
        var recipes: [Recipe]
        var goal: Macros
        var customFoods: [CustomFood]
        var favorites: [FavFood]
        var savedMeals: [SavedMeal]
        var profile: UserProfile?
        var fasting: FastingSettings
        var waterByDay: [String: Int]
        var weightEntries: [WeightEntry]

        enum CodingKeys: String, CodingKey { case schemaVersion, entries, recipes, goal, customFoods, favorites, savedMeals, profile, fasting, waterByDay, weightEntries }

        init(entries: [Entry], recipes: [Recipe], goal: Macros, customFoods: [CustomFood] = [], favorites: [FavFood] = [], savedMeals: [SavedMeal] = [], profile: UserProfile? = nil, fasting: FastingSettings = FastingSettings(), waterByDay: [String: Int] = [:], weightEntries: [WeightEntry] = []) {
            self.schemaVersion = Store.currentSchemaVersion
            self.entries = entries; self.recipes = recipes; self.goal = goal
            self.customFoods = customFoods; self.favorites = favorites; self.savedMeals = savedMeals; self.profile = profile; self.fasting = fasting
            self.waterByDay = waterByDay; self.weightEntries = weightEntries
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            schemaVersion = (try? c.decodeIfPresent(Int.self, forKey: .schemaVersion)) ?? 1
            // Décodage tolérant : un élément corrompu dans une liste est ignoré,
            // un champ illisible repart sur sa valeur par défaut. Le journal
            // entier ne doit jamais être perdu pour un seul élément abîmé.
            entries = (try? c.decode(LossyArray<Entry>.self, forKey: .entries))?.elements ?? []
            recipes = (try? c.decode(LossyArray<Recipe>.self, forKey: .recipes))?.elements ?? []
            goal = (try? c.decode(Macros.self, forKey: .goal)) ?? Macros(kcal: 2200, p: 140, l: 70, g: 250)
            customFoods = (try? c.decode(LossyArray<CustomFood>.self, forKey: .customFoods))?.elements ?? []
            favorites = (try? c.decode(LossyArray<FavFood>.self, forKey: .favorites))?.elements ?? []
            savedMeals = (try? c.decode(LossyArray<SavedMeal>.self, forKey: .savedMeals))?.elements ?? []
            profile = (try? c.decodeIfPresent(UserProfile.self, forKey: .profile)) ?? nil
            fasting = (try? c.decode(FastingSettings.self, forKey: .fasting)) ?? FastingSettings()
            waterByDay = (try? c.decode([String: Int].self, forKey: .waterByDay)) ?? [:]
            weightEntries = (try? c.decode(LossyArray<WeightEntry>.self, forKey: .weightEntries))?.elements ?? []
        }
    }
    private static let url = URL.documentsDirectory.appending(path: "assiette.json")
    /// Copie du dernier état connu bon, écrite avant chaque sauvegarde.
    private static let backupURL = URL.documentsDirectory.appending(path: "assiette-backup.json")
    static let recipeImagesDir = URL.documentsDirectory.appending(path: "recipe-images")

    private static func loadSnap(from url: URL) -> Snap? {
        guard let d = try? Data(contentsOf: url) else { return nil }
        return try? JSONDecoder().decode(Snap.self, from: d)
    }

    /// Met de côté un fichier illisible au lieu de le laisser écraser par la
    /// sauvegarde suivante : il reste récupérable à la main dans Documents.
    private static func quarantine(_ url: URL) {
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyyMMdd-HHmmss"
        let dest = URL.documentsDirectory.appending(path: "assiette-corrompu-\(f.string(from: Date())).json")
        try? FileManager.default.copyItem(at: url, to: dest)
    }


    /// Dossier des copies datées d'avant migration (rotation : 5 dernières).
    private static let backupsDir = URL.documentsDirectory.appending(path: "backups")

    /// Avant toute migration (nouveau schéma de données ou nouvelle version
    /// de l'app), copie `assiette.json` tel quel dans Documents/backups.
    /// Si une mise à jour décode mal l'ancien fichier, l'original reste
    /// récupérable à la main. Ne touche jamais au fichier source.
    private static func preMigrationBackupIfNeeded(schemaVersion: Int?) {
        let fm = FileManager.default
        let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
        let build = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
        let stamp = "\(appVersion)-\(build)"
        let lastStamp = UserDefaults.standard.string(forKey: "lastLaunchedAppVersion")
        let schemaChanged = (schemaVersion ?? Self.currentSchemaVersion) < Self.currentSchemaVersion
        defer { UserDefaults.standard.set(stamp, forKey: "lastLaunchedAppVersion") }
        guard fm.fileExists(atPath: Self.url.path), schemaChanged || lastStamp != stamp else { return }
        try? fm.createDirectory(at: Self.backupsDir, withIntermediateDirectories: true)
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyyMMdd-HHmmss"
        let name = "assiette-avant-migration-\(f.string(from: Date()))-schema\(schemaVersion ?? 0).json"
        let dest = Self.backupsDir.appending(path: name)
        if !fm.fileExists(atPath: dest.path) {
            try? fm.copyItem(at: Self.url, to: dest)
        }
        // Rotation : ne garder que les 5 copies les plus récentes.
        let files = ((try? fm.contentsOfDirectory(at: Self.backupsDir, includingPropertiesForKeys: [.contentModificationDateKey])) ?? [])
            .filter { $0.lastPathComponent.hasPrefix("assiette-avant-migration-") }
            .sorted {
                let a = (try? $0.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                let b = (try? $1.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                return a > b
            }
        for old in files.dropFirst(5) { try? fm.removeItem(at: old) }
    }

    /// Tests de migration intégrés, joués à chaque lancement sur des
    /// fixtures en mémoire (jamais sur les vraies données) : ancien format
    /// sans les clés récentes, repas en texte libre, élément corrompu,
    /// ancien niveau d'activité, aller-retour du format actuel. Le résultat
    /// est consigné dans UserDefaults pour diagnostic ; un échec force une
    /// copie d'avant migration supplémentaire au lieu de bloquer l'app.
    static func migrationSelfTests() -> Bool {
        let decoder = JSONDecoder()
        // 1. Ancien fichier : pas de schemaVersion, pas de customFoods/
        //    favorites/profile/fasting, repas en texte libre, macros sans
        //    nutriments détaillés.
        let legacy = """
        {"entries":[{"date":700000000,"meal":"déjeuner maison","name":"Pomme","detail":"1 fruit","m":{"kcal":95,"p":0.5,"l":0.3,"g":25}}],
         "recipes":[],"goal":{"kcal":1690,"p":122,"l":47,"g":195}}
        """
        guard let old = try? decoder.decode(Snap.self, from: Data(legacy.utf8)),
              old.schemaVersion == 1, old.entries.count == 1,
              old.entries.first?.meal == .lunch,
              old.entries.first?.m.sugars == nil,
              old.customFoods.isEmpty, old.profile == nil,
              old.entries.first?.brand == nil,
              old.entries.first?.categories == nil,
              old.entries.first?.recipeOccurrence == nil else { return false }
        // 2. Un élément corrompu n'emporte pas les autres.
        let damaged = """
        {"entries":[{"date":"pas une date"},{"date":700000000,"meal":"dinner","name":"Soupe","detail":"1 bol","m":{"kcal":200,"p":8,"l":6,"g":28}}],
         "recipes":[],"goal":{"kcal":2000,"p":120,"l":60,"g":220}}
        """
        guard let kept = try? decoder.decode(Snap.self, from: Data(damaged.utf8)),
              kept.entries.count == 1, kept.entries.first?.name == "Soupe" else { return false }
        // 3. Ancien profil : activité « active » migrée, rythme par défaut.
        let oldProfile = """
        {"firstName":"Test","birthDate":0,"sex":"homme","heightCm":175,"weightKg":70,"activity":"active","goal":"lose"}
        """
        guard let profile = try? decoder.decode(UserProfile.self, from: Data(oldProfile.utf8)),
              profile.activity == .moderate, profile.paceKgPerWeek == 0.5 else { return false }
        // 4. Aller-retour du format actuel, schéma à jour, avec les
        // métadonnées produit (marque/catégories/portion) conservées.
        var metaEntry = old.entries[0]
        metaEntry.recipeOccurrence = RecipeOccurrence(
            recipeID: nil, title: "Soupe test", baseServings: 2, portions: 1,
            ingredients: [RecipeIngredientSnapshot(
                name: "Carotte", quantityText: "100 g", grams: 100,
                per100: Macros(kcal: 40, p: 1, l: 0, g: 9),
                macros: Macros(kcal: 40, p: 1, l: 0, g: 9),
                isEstimated: false, originalLine: "200 g de carottes")],
            originalIngredients: [RecipeIngredientSnapshot(
                name: "Carotte", quantityText: "100 g", grams: 100,
                per100: Macros(kcal: 40, p: 1, l: 0, g: 9),
                macros: Macros(kcal: 40, p: 1, l: 0, g: 9),
                isEstimated: false, originalLine: "200 g de carottes")],
            baseMacrosPerPortion: Macros(kcal: 200, p: 8, l: 6, g: 28),
            steps: ["Cuire."], category: "Plats")
        metaEntry.brand = "Marque Test"
        metaEntry.categories = ["en:apples"]
        metaEntry.portionGrams = 150
        let current = Snap(entries: [metaEntry], recipes: [], goal: old.goal,
                           customFoods: [CustomFood(name: "Sauce maison",
                                                    per100: Macros(kcal: 100, p: 1, l: 5, g: 10),
                                                    brand: nil,
                                                    categories: ["assiette:sauce"],
                                                    portionGrams: nil)],
                           favorites: [FavFood(name: "Pomme", detail: "1 fruit (150 g)",
                                               m: Macros(kcal: 80, p: 0, l: 0, g: 20),
                                               source: "CIQUAL", brand: nil,
                                               categories: ["en:apples"],
                                               portionGrams: 150)])
        guard let data = try? JSONEncoder().encode(current),
              let roundTrip = try? decoder.decode(Snap.self, from: data),
              roundTrip.schemaVersion == Self.currentSchemaVersion,
              roundTrip.entries.count == 1,
              roundTrip.entries.first?.brand == "Marque Test",
              roundTrip.entries.first?.categories == ["en:apples"],
              roundTrip.entries.first?.portionGrams == 150,
              roundTrip.entries.first?.recipeOccurrence?.title == "Soupe test",
              roundTrip.entries.first?.recipeOccurrence?.totalMacros.kcal == 200,
              roundTrip.customFoods.first?.categories == ["assiette:sauce"],
              roundTrip.favorites.first?.portionGrams == 150 else { return false }
        return true
    }

    init() {
        Keychain.migrateFromUserDefaultsIfNeeded()
        // Base embarquée préchargée en arrière-plan : le parse ne
        // bloque plus le lancement (la première recherche attend
        // ensureLoaded si besoin, hors thread principal).
        Ciqual.preloadInBackground()
        let selfTestsOK = Self.migrationSelfTests()
        UserDefaults.standard.set(selfTestsOK, forKey: "migrationSelfTestOK")
        var snap = Self.loadSnap(from: Self.url)
        // Copie datée de l'ancien fichier avant la moindre migration ou
        // sauvegarde de cette version (schéma, images, nettoyages).
        Self.preMigrationBackupIfNeeded(schemaVersion: selfTestsOK ? snap?.schemaVersion : 0)
        if snap == nil, FileManager.default.fileExists(atPath: Self.url.path) {
            // Fichier présent mais illisible : on le met en quarantaine et on
            // repart de la sauvegarde plutôt que d'un journal vide.
            Self.quarantine(Self.url)
            snap = Self.loadSnap(from: Self.backupURL)
            if snap == nil, FileManager.default.fileExists(atPath: Self.backupURL.path) {
                Self.quarantine(Self.backupURL)
            }
        }
        if let s = snap {
            entries = s.entries; recipes = s.recipes; goal = s.goal
            customFoods = s.customFoods; favorites = s.favorites; savedMeals = s.savedMeals; profile = s.profile; fasting = s.fasting
            waterByDay = s.waterByDay; weightEntries = s.weightEntries
        }
        migrateRecipeImages()

        // Suppression, une seule fois, des 24 recettes de départ (retirées le
        // 14/12/2026 à la demande de Mickaël) : titre exact et aucune source.
        if !UserDefaults.standard.bool(forKey: "startersRemoved20261214") {
            let starters: Set<String> = ["Porridge banane et beurre de cacahuète", "Œufs brouillés, pain complet et avocat", "Skyr, fruits rouges et granola maison", "Pancakes protéinés à la banane", "Overnight oats pomme-cannelle", "Poulet rôti aux herbes et légumes du four", "Pâtes au saumon, crème légère et citron", "Curry de pois chiches et épinards", "Bœuf mijoté aux carottes (façon bourguignon léger)", "Omelette aux champignons et comté", "Riz sauté aux crevettes et légumes", "Gratin de courgettes au chèvre", "Chili con carne allégé", "Dos de cabillaud, purée de patate douce", "Lasagnes de légumes et ricotta", "Salade de quinoa, poulet et feta", "Salade de lentilles, œuf mollet et moutarde", "Buddha bowl pois chiches rôtis et tahini", "Salade niçoise simplifiée", "Energy balls dattes et noix", "Houmous maison et bâtonnets de légumes", "Compote pomme-poire sans sucre ajouté", "Mousse au chocolat et tofu soyeux", "Crumble aux pommes allégé"]
            let before = recipes.count
            recipes.removeAll { starters.contains($0.title) && ($0.url ?? "").isEmpty }
            UserDefaults.standard.set(true, forKey: "startersRemoved20261214")
            if recipes.count != before { save() }
        }
    }

    /// Écrit une image de recette dans Documents/recipe-images/<id>.jpg, renvoie le nom de fichier.
    static func saveRecipeImage(_ data: Data, for id: UUID) -> String? {
        let name = "\(id.uuidString).jpg"
        try? FileManager.default.createDirectory(at: recipeImagesDir, withIntermediateDirectories: true)
        let url = recipeImagesDir.appending(path: name)
        guard (try? data.write(to: url, options: .atomic)) != nil else { return nil }
        return name
    }

    /// Migration, une seule fois : les images encore embarquées dans le JSON sont
    /// écrites en fichiers, puis le champ image est vidé et le journal sauvegardé.
    private func migrateRecipeImages() {
        var changed = false
        for i in recipes.indices {
            guard recipes[i].imageFile == nil, let d = recipes[i].image else { continue }
            if let name = Self.saveRecipeImage(d, for: recipes[i].id) {
                recipes[i].imageFile = name
                recipes[i].image = nil
                changed = true
            }
        }
        if changed { save() }
    }
    func save() {
        if let d = try? JSONEncoder().encode(Snap(entries: entries, recipes: recipes, goal: goal, customFoods: customFoods, favorites: favorites, savedMeals: savedMeals, profile: profile, fasting: fasting, waterByDay: waterByDay, weightEntries: weightEntries)) {
            // L'état actuel, s'il est encore lisible, devient la sauvegarde :
            // un encodage ou une écriture qui tourne mal ne détruit pas tout.
            if Self.loadSnap(from: Self.url) != nil, let old = try? Data(contentsOf: Self.url) {
                try? old.write(to: Self.backupURL, options: .atomic)
            }
            try? d.write(to: Self.url, options: .atomic)
        }
        writeWidgetSnapshot()
    }

    /// Petit snapshot du jour pour le widget, dans le groupe d'apps.
    /// Silencieux si le groupe n'est pas accessible (LiveContainer).
    /// Réécrit le snapshot widget (aussi appelé quand l'unité
    /// d'énergie/portion change dans Réglages, pour que le widget
    /// suive immédiatement).
    func writeWidgetSnapshot() {
        guard let dir = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.app.assiette.ios") else { return }
        let t = total(Date())
        var snap: [String: Any] = [
            "dayKey": Self.dayKey(Date()),
            "kcalEaten": t.kcal, "kcalGoal": goal.kcal,
            "p": t.p, "l": t.l, "g": t.g,
            "pGoal": goal.p, "lGoal": goal.l, "gGoal": goal.g,
            "waterMl": waterMl(Date()), "waterGoalMl": waterGoalMl,
            "breakfastKcal": total(Date(), .breakfast).kcal,
            "lunchKcal": total(Date(), .lunch).kcal,
            "dinnerKcal": total(Date(), .dinner).kcal,
            "snackKcal": total(Date(), .snack).kcal,
            "unitEnergy": Units.energy, "unitPortion": Units.portion,
            "stepsGoal": max(1000, UserDefaults.standard.integer(forKey: "healthStepsGoal") == 0
                             ? 8000 : UserDefaults.standard.integer(forKey: "healthStepsGoal")),
        ]
        if let status = fastingStatus() {
            switch status {
            case .eating(let endsAt):
                snap["fastingEndsAt"] = endsAt.timeIntervalSince1970
                snap["fastingIsEating"] = true
            case .fasting(let resumesAt):
                snap["fastingEndsAt"] = resumesAt.timeIntervalSince1970
                snap["fastingIsEating"] = false
            }
        }
        // Pas du jour : dernière valeur lue dans Santé par l'accueil,
        // seulement si elle date d'aujourd'hui.
        let stepsDay = UserDefaults.standard.string(forKey: "healthStepsDayKey")
        if stepsDay == Self.dayKey(Date()) {
            snap["steps"] = UserDefaults.standard.double(forKey: "healthStepsToday")
        }
        if let d = try? JSONSerialization.data(withJSONObject: snap) {
            try? d.write(to: dir.appending(path: "widget-snapshot.json"), options: .atomic)
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    // MARK: - Jeûne intermittent

    func updateFasting(_ f: FastingSettings) { fasting = f; save() }

    /// État du jeûne à un instant donné (nil si le jeûne est désactivé).
    func fastingStatus(at date: Date = Date()) -> FastingStatus? { fasting.status(at: date) }

    // MARK: - Eau

    /// Clé de jour « yyyy-MM-dd » pour l'eau.
    static func dayKey(_ date: Date) -> String {
        let f = DateFormatter(); f.locale = Locale(identifier: "en_US_POSIX"); f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
    /// Objectif d'eau automatique : 35 ml par kg de poids (profil),
    /// sinon 2000 ml.
    var waterGoalAutoMl: Int {
        if let w = profile?.weightKg { return Int((35 * w).rounded()) }
        return 2000
    }
    /// Objectif d'eau effectif : manuel si réglé, sinon automatique.
    var waterGoalMl: Int {
        let manual = AppPrefs.waterGoalOverrideMl
        return manual > 0 ? manual : waterGoalAutoMl
    }
    func waterMl(_ day: Date) -> Int { waterByDay[Self.dayKey(day)] ?? 0 }
    func setWaterMl(_ ml: Int, day: Date) {
        let old = waterMl(day)
        let new = max(0, ml)
        waterByDay[Self.dayKey(day)] = new
        save()
        // Apple Santé (si activé) : seul le delta est écrit, et le
        // retrait d'un verre supprime l'échantillon correspondant.
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled"), new != old {
            let delta = new - old
            Task { @MainActor in
                if delta > 0 { await HealthKitManager.shared.saveWater(ml: delta, day: day) }
                else { await HealthKitManager.shared.removeWater(ml: -delta, day: day) }
            }
        }
    }
    func addWaterMl(_ ml: Int, day: Date) { setWaterMl(waterMl(day) + ml, day: day) }

    // MARK: - Poids

    /// Dernière pesée enregistrée.
    var latestWeight: WeightEntry? { weightEntries.max(by: { $0.date < $1.date }) }
    /// Ajoute une pesée (une seule par jour : celle du même jour est remplacée).
    /// Si la synchro Santé est activée, la pesée est aussi écrite dans Santé.
    func addWeightEntry(_ e: WeightEntry) {
        // Remplacement même jour : l'ancienne pesée assiette du jour
        // est retirée de Santé avant d'écrire la nouvelle (pas de
        // doublon). Les pesées d'autres sources ne sont pas touchées.
        let replaced = weightEntries.contains {
            Calendar.current.isDate($0.date, inSameDayAs: e.date)
        }
        weightEntries.removeAll { Calendar.current.isDate($0.date, inSameDayAs: e.date) }
        weightEntries.append(e)
        weightEntries.sort { $0.date < $1.date }
        save()
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { @MainActor in
                if replaced { await HealthKitManager.shared.deleteWeightSamples(day: e.date) }
                await HealthKitManager.shared.saveWeight(e)
            }
        }
    }
    func removeWeightEntry(_ id: UUID) {
        let removed = weightEntries.first { $0.id == id }
        weightEntries.removeAll { $0.id == id }
        save()
        if let removed, UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { await HealthKitManager.shared.deleteWeightSamples(day: removed.date) }
        }
    }

    /// Fusionne les pesées lues dans Santé, sans toucher à l'historique :
    /// - un jour absent de l'app est ajouté (la courbe se complète) ;
    /// - un jour présent des deux côtés garde la pesée la plus récente
    ///   (horodatage Santé contre date de la pesée app) ;
    /// - rien n'est jamais supprimé, les jours plus anciens de l'app
    ///   restent tels quels.
    /// Si la pesée la plus récente vient de Santé, le poids du profil suit.
    func importHealthWeights(_ health: [WeightEntry]) {
        guard !health.isEmpty else { return }
        let previousLatest = latestWeight
        var changed = false
        for h in health {
            if let i = weightEntries.firstIndex(where: {
                Calendar.current.isDate($0.date, inSameDayAs: h.date)
            }) {
                if h.date > weightEntries[i].date, abs(h.kg - weightEntries[i].kg) > 0.001 {
                    weightEntries[i] = WeightEntry(date: h.date, kg: h.kg)
                    changed = true
                }
            } else {
                weightEntries.append(h)
                changed = true
            }
        }
        guard changed else { return }
        weightEntries.sort { $0.date < $1.date }
        // Profil : seulement si Santé apporte plus récent que ce qu'on avait.
        if let latest = latestWeight,
           previousLatest == nil || latest.date > (previousLatest?.date ?? .distantPast),
           var p = profile, abs(p.weightKg - latest.kg) > 0.001 {
            p.weightKg = latest.kg
            profile = p
        }
        save()
    }

    /// Synchro Santé du poids (ouverture / retour dans l'app, activation
    /// du réglage) : ne fait rien si la synchro est désactivée.
    func syncHealthWeights() {
        guard UserDefaults.standard.bool(forKey: "healthSyncEnabled") else { return }
        Task { @MainActor in
            let health = await HealthKitManager.shared.syncWeights()
            importHealthWeights(health)
        }
    }

    // MARK: - Profil utilisateur

    func updateProfile(_ p: UserProfile) {
        profile = p; save()
        // Apple Santé (si activé) : la taille est écrite quand elle change.
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { await HealthKitManager.shared.saveHeight(cm: p.heightCm) }
        }
    }

    /// Recalcule les objectifs (calories et macros) d'après le profil et les applique.
    @discardableResult
    func applyRecommendedGoal() -> Macros? {
        guard let p = profile else { return nil }
        let m = NutritionCalc.recommendedGoal(p)
        goal = m; save()
        return m
    }

    // MARK: - Aliments personnalisés

    func addCustomFood(_ f: CustomFood) {
        customFoods.append(f)
        customFoods.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        save()
    }
    func removeCustomFood(_ id: UUID) { customFoods.removeAll { $0.id == id }; save() }

    // MARK: - Favoris

    /// Un favori est identifié par nom + source + détail (la portion) :
    /// deux portions du même aliment sont deux favoris distincts.
    func isFavorite(name: String, source: String, detail: String) -> Bool {
        favorites.contains { $0.name == name && $0.source == source && $0.detail == detail }
    }
    func toggleFavorite(_ f: FavFood) {
        if let i = favorites.firstIndex(where: { $0.name == f.name && $0.source == f.source && $0.detail == f.detail }) {
            favorites.remove(at: i)
        } else {
            favorites.append(f)
        }
        save()
    }
    func removeFavorite(_ id: UUID) { favorites.removeAll { $0.id == id }; save() }

    // MARK: - Repas types

    /// Enregistre le contenu d'un créneau comme repas type réutilisable.
    func saveMeal(name: String, from entries: [Entry]) {
        guard !entries.isEmpty else { return }
        // Nom nettoyé à l'enregistrement du repas type : l'ancien
        // pavé marketing ne se propage plus, valeurs inchangées.
        let items = entries.map { SavedMealItem(name: FoodDB.cleanedProductName($0.name, brand: $0.brand ?? ""), detail: $0.detail, m: $0.m, source: $0.source, brand: $0.brand, categories: $0.categories, portionGrams: $0.portionGrams, info: $0.info, recipeOccurrence: $0.recipeOccurrence) }
        savedMeals.append(SavedMeal(name: name, items: items))
        save()
    }
    /// Ajoute tous les aliments d'un repas type dans un créneau (une entrée par aliment).
    func addSavedMeal(_ meal: SavedMeal, date: Date, to: Meal) {
        for item in meal.items {
            // Repas types anciens : nom nettoyé à l'ajout, sans
            // réécrire le repas type stocké ni l'historique.
            let clean = FoodDB.cleanedProductName(item.name, brand: item.brand ?? "")
            add(Entry(date: date, meal: to, name: clean.isEmpty ? item.name : clean, detail: item.detail, m: item.m, source: item.source, brand: item.brand, categories: item.categories, portionGrams: item.portionGrams, info: item.info, recipeOccurrence: item.recipeOccurrence))
        }
    }
    func removeSavedMeal(_ id: UUID) { savedMeals.removeAll { $0.id == id }; save() }

    func list(_ day: Date, _ meal: Meal) -> [Entry] {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) && $0.meal == meal }
    }
    func total(_ day: Date, _ meal: Meal? = nil) -> Macros {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) && (meal == nil || $0.meal == meal) }
            .reduce(Macros()) { $0 + $1.m }
    }
    func add(_ e: Entry) {
        entries.append(e); save()
        // Apple Santé (si activé) : le repas est aussi écrit dans Santé.
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { await HealthKitManager.shared.save(e) }
        }
    }
    /// Supprime des entrées et, si la synchro Santé est activée, les
    /// échantillons Santé écrits par assiette pour ces entrées
    /// (métadonnée assietteEntryID) : Santé ne double-compte plus.
    func remove(_ ids: [UUID]) {
        entries.removeAll { ids.contains($0.id) }
        save()
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { await HealthKitManager.shared.deleteEntrySamples(ids: ids) }
        }
    }
    /// Remplace une entrée du journal (même id, ex. quantité modifiée),
    /// sauvegarde, et répercute dans Santé : anciens échantillons de
    /// l'entrée supprimés, nouveaux écrits (si synchro activée).
    func update(_ entry: Entry) {
        if let i = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[i] = entry
            save()
            if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
                Task { @MainActor in
                    await HealthKitManager.shared.deleteEntrySamples(ids: [entry.id])
                    await HealthKitManager.shared.save(entry)
                }
            }
        }
    }
    func put(_ r: Recipe) {
        if let i = recipes.firstIndex(where: { $0.id == r.id }) { recipes[i] = r } else { recipes.insert(r, at: 0) }
        save()
    }
    func drop(_ id: UUID) { recipes.removeAll { $0.id == id }; save() }
}

func frDate(_ d: Date, _ f: String) -> String {
    let x = DateFormatter(); x.locale = Locale.current; x.dateFormat = f
    let s = x.string(from: d)
    return s.prefix(1).uppercased() + s.dropFirst()
}

extension UIImage {
    func resized(_ m: CGFloat) -> UIImage {
        let k = min(1, m / max(size.width, size.height))
        let s = CGSize(width: size.width * k, height: size.height * k)
        let f = UIGraphicsImageRendererFormat(); f.scale = 1
        return UIGraphicsImageRenderer(size: s, format: f).image { _ in draw(in: CGRect(origin: .zero, size: s)) }
    }
}

extension View {
    func card(_ r: CGFloat = 22) -> some View {
        background(Color.white, in: RoundedRectangle(cornerRadius: r, style: .continuous))
    }

    /// Bouton « Terminé » au-dessus du clavier pour le ranger.
    /// Remplace l'ancien geste « taper n'importe où » : malgré le geste
    /// simultané, il empêchait les touches sur les boutons, les lignes
    /// des listes et les jours du calendrier de date de naissance.
    /// Le défilement range aussi le clavier (scrollDismissesKeyboard).
    func keyboardDismissToolbar() -> some View {
        toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Terminé") {
                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                }
            }
        }
    }
}






