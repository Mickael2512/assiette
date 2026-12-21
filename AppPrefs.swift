import SwiftUI

/// Préférences d'affichage et d'objectifs (lot 15/12/2026 soir), stockées
/// en UserDefaults : aucun changement du format `assiette.json`, le journal
/// n'est jamais touché. Clés lues aussi par les vues via @AppStorage.
enum AppPrefs {
    static var snackEnabled: Bool {
        UserDefaults.standard.object(forKey: "snackEnabled") as? Bool ?? true
    }
    static var waterVisible: Bool {
        UserDefaults.standard.object(forKey: "waterVisible") as? Bool ?? true
    }
    /// Objectif d'eau manuel en ml (0 = automatique, 35 ml/kg).
    static var waterGoalOverrideMl: Int {
        UserDefaults.standard.integer(forKey: "waterGoalOverrideMl")
    }
    /// Volume d'un verre en ml (défaut 250).
    static var glassMl: Int {
        let v = UserDefaults.standard.integer(forKey: "glassMl")
        return v > 0 ? v : 250
    }
    static var glassLabel: String {
        UserDefaults.standard.string(forKey: "glassLabel") ?? "Verre"
    }
}

/// Profil de répartition des macros (façon Yazio, sans marque tierce).
enum MacroProfile: String, CaseIterable, Identifiable {
    case standard, equilibre, lowCarb, hyperProteine, sansGraisse
    var id: String { rawValue }
    var title: String {
        switch self {
        case .standard: return String(localized: "Par défaut")
        case .equilibre: return String(localized: "Équilibré affranchi")
        case .lowCarb: return String(localized: "Pauvre en glucides")
        case .hyperProteine: return String(localized: "Hyper protéiné")
        case .sansGraisse: return String(localized: "Sans graisse")
        }
    }
    var detail: String {
        switch self {
        case .standard: return String(localized: "Protéines selon le poids (1,8 g/kg), lipides 25 % des calories, glucides le reste.")
        case .equilibre: return String(localized: "Protéines 25 %, lipides 30 %, glucides 45 % des calories.")
        case .lowCarb: return String(localized: "Protéines 30 %, lipides 55 %, glucides 15 % des calories.")
        case .hyperProteine: return String(localized: "Protéines 40 %, lipides 25 %, glucides 35 % des calories.")
        case .sansGraisse: return String(localized: "Protéines 30 %, lipides 10 %, glucides 60 % des calories.")
        }
    }
    /// Applique le profil à un objectif calorique donné (kcal inchangées).
    func apply(kcal: Double, weightKg: Double?) -> Macros {
        func g(_ share: Double, _ per: Double) -> Double { (kcal * share / per).rounded() }
        switch self {
        case .standard:
            let p = ((weightKg ?? 70) * 1.8).rounded()
            let l = g(0.25, 9)
            let c = max(0, (kcal - p * 4 - l * 9) / 4).rounded()
            return Macros(kcal: kcal, p: p, l: l, g: c)
        case .equilibre:
            return Macros(kcal: kcal, p: g(0.25, 4), l: g(0.30, 9), g: g(0.45, 4))
        case .lowCarb:
            return Macros(kcal: kcal, p: g(0.30, 4), l: g(0.55, 9), g: g(0.15, 4))
        case .hyperProteine:
            return Macros(kcal: kcal, p: g(0.40, 4), l: g(0.25, 9), g: g(0.35, 4))
        case .sansGraisse:
            return Macros(kcal: kcal, p: g(0.30, 4), l: g(0.10, 9), g: g(0.60, 4))
        }
    }
}

/// Unités de mesure choisies (affichage seulement ; les données restent
/// en kg, cm, kcal et grammes en interne).
enum Units {
    /// Région de l'iPhone (réglage iOS), pas la langue : un iPhone en
    /// anglais en France garde les unités françaises, un iPhone aux
    /// États-Unis démarre en lb, ft/in et oz.
    static var region: String { Locale.current.region?.identifier ?? "" }
    static var defaultWeight: String {
        ["US", "GB", "LR", "MM"].contains(region) ? "lb" : "kg"
    }
    static var defaultHeight: String {
        ["US", "GB", "LR", "MM"].contains(region) ? "in" : "cm"
    }
    static var defaultEnergy: String {
        ["AU", "NZ"].contains(region) ? "kJ" : "kcal"
    }
    static var defaultPortion: String {
        ["US", "LR", "MM"].contains(region) ? "oz" : "g"
    }
    static var weight: String { UserDefaults.standard.string(forKey: "unitWeight") ?? defaultWeight }
    static var height: String { UserDefaults.standard.string(forKey: "unitHeight") ?? defaultHeight }
    static var energy: String { UserDefaults.standard.string(forKey: "unitEnergy") ?? defaultEnergy }
    static var portion: String { UserDefaults.standard.string(forKey: "unitPortion") ?? defaultPortion }
    static var heightLabel: String { height == "in" ? "ft/in" : "cm" }

    /// Nombre dans la locale de l'appareil (virgule ou point), zéros
    /// superflus enlevés jusqu'à `digits` décimales.
    static func decimal(_ v: Double, digits: Int = 2) -> String {
        let f = NumberFormatter()
        f.locale = Locale.current
        f.numberStyle = .decimal
        f.minimumFractionDigits = 0
        f.maximumFractionDigits = digits
        f.usesGroupingSeparator = false
        return f.string(from: NSNumber(value: v.isFinite ? v : 0)) ?? "\(v)"
    }
    static func decimal1(_ v: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale.current
        f.numberStyle = .decimal
        f.minimumFractionDigits = 1
        f.maximumFractionDigits = 1
        f.usesGroupingSeparator = false
        return f.string(from: NSNumber(value: v.isFinite ? v : 0)) ?? "\(v)"
    }
    /// Saisie tolérante : virgule ou point, espaces ignorés.
    static func parseDecimal(_ s: String) -> Double? {
        Double(s.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: ",", with: "."))
    }

    static func energyValue(_ kcal: Double) -> Double { energy == "kJ" ? kcal * 4.184 : kcal }
    static func energyText(_ kcal: Double) -> String { "\(Int(energyValue(kcal).rounded())) \(energy)" }
    static func weightValue(_ kg: Double) -> Double { weight == "lb" ? kg * 2.20462 : kg }
    static func weightKg(fromDisplay v: Double) -> Double { weight == "lb" ? v / 2.20462 : v }
    static func weightText(_ kg: Double) -> String { "\(decimal1(weightValue(kg))) \(weight)" }
    static func paceText(_ kgPerWeek: Double) -> String {
        String(format: String(localized: "%@ %@ par semaine"),
               decimal(weightValue(kgPerWeek), digits: 2), weight)
    }
    /// Taille : cm, ou ft/in aux États-Unis et au Royaume-Uni
    /// (« 5′ 11″ » à l'affichage, saisie « 5'11 », « 5 11 » ou pouces).
    static func heightText(_ cm: Double) -> String {
        guard height == "in" else { return "\(Int(cm.rounded())) cm" }
        let totalIn = Int((cm / 2.54).rounded())
        return "\(totalIn / 12)′ \(totalIn % 12)″"
    }
    static func heightInputText(_ cm: Double) -> String {
        guard height == "in" else { return decimal(cm, digits: 0) }
        let totalIn = Int((cm / 2.54).rounded())
        return "\(totalIn / 12)'\(totalIn % 12)"
    }
    static func heightCm(fromInput s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespaces)
        guard height == "in" else { return parseDecimal(t) }
        let parts = t.replacingOccurrences(of: "′", with: "'")
            .replacingOccurrences(of: "″", with: "")
            .replacingOccurrences(of: "\"", with: "")
            .split(whereSeparator: { $0 == "'" || $0 == " " })
        if parts.count == 2, let ft = Double(parts[0]),
           let inch = parseDecimal(String(parts[1])) {
            return (ft * 12 + inch) * 2.54
        }
        return parseDecimal(t).map { $0 * 2.54 }
    }
    static func portionText(_ grams: Double) -> String {
        portion == "oz" ? "\(decimal1(grams / 28.3495)) oz" : "\(Int(grams.rounded())) g"
    }
    static func volumeText(_ ml: Double) -> String {
        portion == "oz" ? "\(decimal1(ml / 29.5735)) fl oz" : "\(Int(ml.rounded())) ml"
    }
    static func waterText(_ ml: Int) -> String { volumeText(Double(ml)) }
    static func distanceText(_ km: Double) -> String {
        ["US", "GB", "LR", "MM"].contains(region)
            ? "\(decimal1(km * 0.621371)) mi" : "\(decimal1(km)) km"
    }
}

/// Plan de repas : la page « Répartition des calories » est la source de
/// vérité. Chaque repas peut être activé/supprimé et son pourcentage
/// ajusté ; les parts effectives sont renormalisées sur les repas actifs
/// (somme = 100 %). Le choix d'un jeûne écrit une proposition automatique
/// (repas dont l'heure typique tombe dans la fenêtre), que l'utilisateur
/// peut ensuite corriger à la main dans Répartition. Stocké en
/// UserDefaults : le journal n'est jamais touché.
enum MealPlan {
    private static let activeKey = "mealPlanActive"
    private static let sharesKey = "mealPlanShares"
    static let versionKey = "mealPlanVersion"

    private static func bump() {
        let d = UserDefaults.standard
        d.set(d.integer(forKey: versionKey) + 1, forKey: versionKey)
    }

    /// Repas dont l'heure typique tombe dans la fenêtre de jeûne.
    /// Sans jeûne : les quatre repas. Si aucun repas ne tombe dans la
    /// fenêtre (OMAD 1 h), on garde celui le plus proche du milieu de
    /// fenêtre, pour ne jamais proposer un plan vide.
    static func proposedMeals(fasting: FastingSettings) -> [Meal] {
        guard let eat = fasting.eatingHours else { return Meal.allCases }
        let start = Double(fasting.windowStartHour) + Double(fasting.windowStartMinute) / 60
        func rel(_ m: Meal) -> Double {
            var r = m.typicalHour - start
            if r < 0 { r += 24 }
            return r
        }
        let inside = Meal.allCases.filter { rel($0) < Double(eat) }
        if !inside.isEmpty { return inside }
        let mid = Double(eat) / 2
        let nearest = Meal.allCases.min { abs(rel($0) - mid) < abs(rel($1) - mid) }
        return nearest.map { [$0] } ?? Meal.allCases
    }

    /// Repas actifs du plan. Tant que l'utilisateur n'a rien réglé
    /// (migration), la proposition du jeûne en cours s'applique, avec
    /// l'ancien réglage collation respecté hors jeûne.
    static func activeMeals(fasting: FastingSettings) -> [Meal] {
        if let raw = UserDefaults.standard.string(forKey: activeKey) {
            let set = Set(raw.split(separator: ",").compactMap { Meal(rawValue: String($0)) })
            let active = Meal.allCases.filter { set.contains($0) }
            if !active.isEmpty { return active }
        }
        var proposed = proposedMeals(fasting: fasting)
        if fasting.mode == .off && !AppPrefs.snackEnabled {
            proposed.removeAll { $0 == .snack }
        }
        return proposed.isEmpty ? Meal.allCases : proposed
    }

    static func isActive(_ meal: Meal, fasting: FastingSettings) -> Bool {
        activeMeals(fasting: fasting).contains(meal)
    }

    /// Active/supprime un repas. Le dernier repas actif ne peut pas être
    /// supprimé (il faut au moins un repas dans la journée).
    static func setActive(_ meal: Meal, _ on: Bool, fasting: FastingSettings) {
        var active = Set(activeMeals(fasting: fasting))
        if on { active.insert(meal) } else {
            guard active.count > 1 else { return }
            active.remove(meal)
        }
        UserDefaults.standard.set(Meal.allCases.filter { active.contains($0) }
            .map(\.rawValue).joined(separator: ","), forKey: activeKey)
        if meal == .snack {
            UserDefaults.standard.set(on, forKey: "snackEnabled")
        }
        bump()
    }

    /// Le jeûne propose : écrase les repas actifs par ceux de la fenêtre.
    /// Appelé uniquement quand les réglages de jeûne changent vraiment ;
    /// les corrections manuelles dans Répartition tiennent ensuite.
    static func applyFastingProposal(fasting: FastingSettings) {
        let proposed = proposedMeals(fasting: fasting)
        UserDefaults.standard.set(proposed.map(\.rawValue).joined(separator: ","),
                                  forKey: activeKey)
        UserDefaults.standard.set(proposed.contains(.snack), forKey: "snackEnabled")
        bump()
    }

    /// Pourcentage brut réglé pour un repas (défaut : part suggérée).
    static func percent(_ meal: Meal) -> Int {
        if let dict = UserDefaults.standard.dictionary(forKey: sharesKey),
           let v = dict[meal.rawValue] as? NSNumber {
            return v.intValue
        }
        return Int((meal.suggestedShare * 100).rounded())
    }

    static func setPercent(_ meal: Meal, _ value: Int) {
        var dict = UserDefaults.standard.dictionary(forKey: sharesKey) ?? [:]
        dict[meal.rawValue] = max(0, min(100, value))
        UserDefaults.standard.set(dict, forKey: sharesKey)
        bump()
    }

    /// Revient aux repas et pourcentages par défaut (proposition du jeûne
    /// en cours incluse).
    static func reset(fasting: FastingSettings) {
        UserDefaults.standard.removeObject(forKey: sharesKey)
        applyFastingProposal(fasting: fasting)
    }
}

extension Meal {
    /// Heure typique du repas, pour savoir s'il tombe dans la fenêtre
    /// de jeûne intermittent.
    var typicalHour: Double {
        switch self {
        case .breakfast: return 8
        case .lunch: return 13
        case .dinner: return 19.5
        case .snack: return 16
        }
    }
    /// Repas visibles sur l'accueil : repas actifs du plan (Répartition),
    /// plus tout repas qui contient déjà des aliments le jour affiché
    /// (données intactes, jamais masquées).
    static func visible(fasting: FastingSettings, hasEntries: (Meal) -> Bool) -> [Meal] {
        let active = MealPlan.activeMeals(fasting: fasting)
        return allCases.filter { active.contains($0) || hasEntries($0) }
    }
    /// Part renormalisée sur les repas donnés (somme = 100 %), d'après
    /// les pourcentages réglés dans Répartition. Si tous les pourcentages
    /// sont à zéro, répartition égale.
    func share(among meals: [Meal]) -> Double {
        let total = meals.reduce(0) { $0 + MealPlan.percent($1) }
        if total <= 0 { return meals.isEmpty ? suggestedShare : 1.0 / Double(meals.count) }
        return Double(MealPlan.percent(self)) / Double(total)
    }
    func suggestedKcal(dailyGoal: Double, among meals: [Meal]) -> Int {
        Int((dailyGoal * share(among: meals)).rounded())
    }
}
