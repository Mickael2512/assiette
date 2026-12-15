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
        case .standard: return "Par défaut"
        case .equilibre: return "Équilibré affranchi"
        case .lowCarb: return "Low-carb"
        case .hyperProteine: return "Hyper protéiné"
        case .sansGraisse: return "Sans graisse"
        }
    }
    var detail: String {
        switch self {
        case .standard: return "Protéines selon le poids (1,8 g/kg), lipides 25 % des calories, glucides le reste."
        case .equilibre: return "Protéines 25 %, lipides 30 %, glucides 45 % des calories."
        case .lowCarb: return "Protéines 30 %, lipides 55 %, glucides 15 % des calories."
        case .hyperProteine: return "Protéines 40 %, lipides 25 %, glucides 35 % des calories."
        case .sansGraisse: return "Protéines 30 %, lipides 10 %, glucides 60 % des calories."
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
    static var weight: String { UserDefaults.standard.string(forKey: "unitWeight") ?? "kg" }
    static var height: String { UserDefaults.standard.string(forKey: "unitHeight") ?? "cm" }
    static var energy: String { UserDefaults.standard.string(forKey: "unitEnergy") ?? "kcal" }
    static var portion: String { UserDefaults.standard.string(forKey: "unitPortion") ?? "g" }

    static func energyValue(_ kcal: Double) -> Double { energy == "kJ" ? kcal * 4.184 : kcal }
    static func energyText(_ kcal: Double) -> String { "\(Int(energyValue(kcal).rounded())) \(energy)" }
    static func weightText(_ kg: Double) -> String {
        weight == "lb" ? String(format: "%.1f lb", kg * 2.20462) : String(format: "%.1f kg", kg)
    }
    static func heightText(_ cm: Double) -> String {
        height == "in" ? String(format: "%.0f in", cm / 2.54) : "\(Int(cm.rounded())) cm"
    }
    static func portionText(_ grams: Double) -> String {
        portion == "oz" ? String(format: "%.1f oz", grams / 28.3495) : "\(Int(grams.rounded())) g"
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
    /// Repas visibles sur l'accueil : collation selon le réglage, repas
    /// hors fenêtre de jeûne masqués. Un repas qui contient déjà des
    /// aliments le jour affiché reste toujours visible (données intactes).
    static func visible(fasting: FastingSettings, hasEntries: (Meal) -> Bool) -> [Meal] {
        allCases.filter { m in
            if hasEntries(m) { return true }
            if m == .snack && !AppPrefs.snackEnabled { return false }
            if let eat = fasting.eatingHours {
                let start = Double(fasting.windowStartHour) + Double(fasting.windowStartMinute) / 60
                var rel = m.typicalHour - start
                if rel < 0 { rel += 24 }
                if rel >= Double(eat) { return false }
            }
            return true
        }
    }
    /// Part suggérée renormalisée sur les repas visibles (somme = 100 %).
    func share(among visible: [Meal]) -> Double {
        let total = visible.reduce(0) { $0 + $1.suggestedShare }
        return total > 0 ? suggestedShare / total : suggestedShare
    }
    func suggestedKcal(dailyGoal: Double, among visible: [Meal]) -> Int {
        Int((dailyGoal * share(among: visible)).rounded())
    }
}
