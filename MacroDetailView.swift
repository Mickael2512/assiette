import SwiftUI

/// Détail nutritionnel façon Yazio : calories, protéines, glucides
/// (+ fibres, sucre), lipides (+ saturées, mono, poly), puis sections
/// « Autre », « Vitamines » et « Minéraux ». La part de chaque macro
/// principale dans les calories consommées est affichée, ainsi que la
/// comparaison à l'objectif quand il est fourni. Un nutriment inconnu
/// (nil : ancienne entrée, recette estimée par l'IA, valeur absente de
/// la source) s'affiche « - », jamais comme un faux zéro.
struct MacroDetailView: View {
    let title: String
    let macros: Macros
    /// Objectif complet (journée) : comparaison macro par macro.
    var goal: Macros? = nil
    /// Objectif calories seul (repas : kcal suggérées).
    var goalKcal: Double? = nil
    @Environment(\.dismiss) var dismiss

    var kcalGoal: Double? { goal?.kcal ?? goalKcal }

    /// Part (en %) des calories consommées apportée par une macro.
    func percent(_ kcalFromMacro: Double) -> Double {
        macros.kcal > 0 ? kcalFromMacro / macros.kcal * 100 : 0
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 0) {
                    row(name: String(localized: "Calories"), value: Units.energyText(macros.kcal),
                        detail: kcalDetail, goalValue: kcalGoal, consumed: macros.kcal,
                        color: .green, bold: true)
                    Divider().padding(.vertical, 4)
                    row(name: String(localized: "Protéines"), value: "\(fr1(macros.p)) g",
                        detail: macroDetail(macros.p, kcalPerGram: 4, goalValue: goal?.p),
                        goalValue: goal?.p, consumed: macros.p, color: .pink)
                    Divider().padding(.vertical, 4)
                    row(name: String(localized: "Glucides"), value: "\(fr1(macros.g)) g",
                        detail: macroDetail(macros.g, kcalPerGram: 4, goalValue: goal?.g),
                        goalValue: goal?.g, consumed: macros.g, color: .blue)
                    subRow(name: "Fibres alimentaires", value: fmt(macros.fibers, unit: "g", decimals: 1))
                    subRow(name: "Sucre", value: fmt(macros.sugars, unit: "g", decimals: 1))
                    Divider().padding(.vertical, 4)
                    row(name: String(localized: "Lipides"), value: "\(fr1(macros.l)) g",
                        detail: macroDetail(macros.l, kcalPerGram: 9, goalValue: goal?.l),
                        goalValue: goal?.l, consumed: macros.l, color: .orange)
                    subRow(name: "Graisses saturées", value: fmt(macros.saturatedFat, unit: "g", decimals: 1))
                    subRow(name: "Graisses mono-insaturées", value: fmt(macros.monounsaturatedFat, unit: "g", decimals: 1))
                    subRow(name: "Graisses polyinsaturées", value: fmt(macros.polyunsaturatedFat, unit: "g", decimals: 1))
                    Divider().padding(.vertical, 4)
                    sectionHeader("Autre")
                    detailRow(name: "Cholestérol", value: fmt(macros.cholesterol, unit: "mg", decimals: 0))
                    detailRow(name: "Sodium", value: fmt(macros.sodium, unit: "mg", decimals: 0))
                    detailRow(name: "Sel", value: fmtSalt(macros.salt))
                    detailRow(name: "Eau", value: fmt(macros.water, unit: "g", decimals: 1))
                    detailRow(name: "Alcool", value: fmt(macros.alcohol, unit: "g", decimals: 1))
                    Divider().padding(.vertical, 4)
                    sectionHeader("Vitamines")
                    detailRow(name: "Vitamine C", value: fmt(macros.vitaminC, unit: "mg", decimals: 0))
                    detailRow(name: "Vitamine D", value: fmt(macros.vitaminD, unit: "µg", decimals: 1))
                    detailRow(name: "Vitamine E", value: fmt(macros.vitaminE, unit: "mg", decimals: 1))
                    detailRow(name: "Vitamine K", value: fmt(macros.vitaminK, unit: "µg", decimals: 0))
                    Divider().padding(.vertical, 4)
                    sectionHeader("Minéraux")
                    detailRow(name: "Calcium", value: fmt(macros.calcium, unit: "mg", decimals: 0))
                    detailRow(name: "Fer", value: fmt(macros.iron, unit: "mg", decimals: 1))
                    detailRow(name: "Magnésium", value: fmt(macros.magnesium, unit: "mg", decimals: 0))
                    detailRow(name: "Potassium", value: fmt(macros.potassium, unit: "mg", decimals: 0))
                    detailRow(name: "Zinc", value: fmt(macros.zinc, unit: "mg", decimals: 1))
                }
                .padding(18)
                .frame(maxWidth: 680)
                .card(24)
                .padding()
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }

    /// « Objectif 2 210 kcal · il vous reste 840 kcal » (ou « … kcal en trop »).
    var kcalDetail: String? {
        guard let g = kcalGoal else { return nil }
        let diff = Int((g - macros.kcal).rounded())
        if diff >= 0 { return String(format: String(localized: "Objectif %@ · il vous reste %@"), Units.energyText(g), Units.energyText(Double(diff))) }
        return String(format: String(localized: "Objectif %@ · %@ en trop"), Units.energyText(g), Units.energyText(Double(abs(diff))))
    }

    /// « 28 % des calories », plus « · objectif 144 g » si objectif fourni.
    func macroDetail(_ value: Double, kcalPerGram: Double, goalValue: Double?) -> String {
        var s = String(format: String(localized: "%lld %% des calories"), Int(percent(value * kcalPerGram).rounded()))
        if let goalValue { s += String(format: String(localized: " · objectif %lld g"), Int(goalValue.rounded())) }
        return s
    }

    @ViewBuilder
    func row(name: String, value: String, detail: String?, goalValue: Double?,
             consumed: Double, color: Color, bold: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name).font(bold ? .inter(.headline) : .inter(.body, .medium))
                Spacer()
                Text(value).font((bold ? Font.inter(.headline) : Font.inter(.body)).monospacedDigit())
            }
            if let detail {
                Text(detail).font(.inter(.footnote)).foregroundStyle(Palette.muted)
            }
            if let goalValue, goalValue > 0 {
                ProgressView(value: min(consumed, goalValue), total: goalValue)
                    .tint(consumed > goalValue ? .orange : color)
            }
        }
        .padding(.vertical, 6)
    }

    /// En-tête de section (« Autre », « Vitamines », « Minéraux »).
    func sectionHeader(_ name: LocalizedStringKey) -> some View {
        HStack {
            Text(name).font(.inter(.headline))
            Spacer()
        }
        .padding(.vertical, 6)
    }

    /// Sous-ligne indentée d'une macro principale (fibres, sucre,
    /// graisses saturées…), sans % ni objectif.
    func subRow(name: LocalizedStringKey, value: String) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(value).monospacedDigit()
        }
        .padding(.leading, 16)
        .padding(.vertical, 4)
    }

    /// Ligne d'un nutriment détaillé, sans % ni objectif.
    func detailRow(name: LocalizedStringKey, value: String) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(value).monospacedDigit()
        }
        .padding(.vertical, 4)
    }

    /// Valeur détaillée formatée à la française, ou « - » si inconnue.
    func fmt(_ v: Double?, unit: String, decimals: Int) -> String {
        guard let v else { return "-" }
        let s = Units.decimal(v, digits: decimals)
        return "\(s) \(unit)"
    }

    /// Sel : 2 décimales sous 1 g (« 0,45 g »), 1 décimale au-delà.
    func fmtSalt(_ v: Double?) -> String {
        guard let v else { return "-" }
        return fmt(v, unit: "g", decimals: v < 1 ? 2 : 1)
    }

    /// Une décimale à la française (« 45,2 »).
    func fr1(_ v: Double) -> String {
        Units.decimal1(v)
    }
}


