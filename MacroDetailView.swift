import SwiftUI

/// Détail des macros façon Yazio : calories, protéines, glucides, lipides,
/// avec la part de chaque macro dans les calories consommées et, si un
/// objectif est fourni, la comparaison consommé / objectif.
/// (Fibres, sucres, sel… ne sont pas encore stockés par l'app :
/// on n'affiche que ce qu'on connaît, pas de lignes « - ».)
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
                    row(name: "Calories", value: "\(Int(macros.kcal.rounded())) kcal",
                        detail: kcalDetail, goalValue: kcalGoal, consumed: macros.kcal,
                        color: .green, bold: true)
                    Divider().padding(.vertical, 4)
                    row(name: "Protéines", value: "\(fr1(macros.p)) g",
                        detail: macroDetail(macros.p, kcalPerGram: 4, goalValue: goal?.p),
                        goalValue: goal?.p, consumed: macros.p, color: .pink)
                    Divider().padding(.vertical, 4)
                    row(name: "Glucides", value: "\(fr1(macros.g)) g",
                        detail: macroDetail(macros.g, kcalPerGram: 4, goalValue: goal?.g),
                        goalValue: goal?.g, consumed: macros.g, color: .blue)
                    Divider().padding(.vertical, 4)
                    row(name: "Lipides", value: "\(fr1(macros.l)) g",
                        detail: macroDetail(macros.l, kcalPerGram: 9, goalValue: goal?.l),
                        goalValue: goal?.l, consumed: macros.l, color: .orange)
                }
                .padding(18)
                .card(24)
                .padding()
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

    /// « Objectif 2 210 kcal · il te reste 840 kcal » (ou « … kcal en trop »).
    var kcalDetail: String? {
        guard let g = kcalGoal else { return nil }
        let diff = Int((g - macros.kcal).rounded())
        if diff >= 0 { return "Objectif \(Int(g.rounded())) kcal · il te reste \(diff) kcal" }
        return "Objectif \(Int(g.rounded())) kcal · \(abs(diff)) kcal en trop"
    }

    /// « 28 % des calories », plus « · objectif 144 g » si objectif fourni.
    func macroDetail(_ value: Double, kcalPerGram: Double, goalValue: Double?) -> String {
        var s = "\(Int(percent(value * kcalPerGram).rounded())) % des calories"
        if let goalValue { s += " · objectif \(Int(goalValue.rounded())) g" }
        return s
    }

    @ViewBuilder
    func row(name: String, value: String, detail: String?, goalValue: Double?,
             consumed: Double, color: Color, bold: Bool = false) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(name).font(bold ? .headline : .body.weight(.medium))
                Spacer()
                Text(value).font((bold ? Font.headline : Font.body).monospacedDigit())
            }
            if let detail {
                Text(detail).font(.footnote).foregroundStyle(.secondary)
            }
            if let goalValue, goalValue > 0 {
                ProgressView(value: min(consumed, goalValue), total: goalValue)
                    .tint(consumed > goalValue ? .orange : color)
            }
        }
        .padding(.vertical, 6)
    }

    /// Une décimale à la française (« 45,2 »).
    func fr1(_ v: Double) -> String {
        String(format: "%.1f", v).replacingOccurrences(of: ".", with: ",")
    }
}
