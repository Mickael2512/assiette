import WidgetKit
import SwiftUI

/// Widgets assiette : calories, macros, repas, jeûne, eau et pas.
/// Lisent le petit snapshot écrit par l'app dans le groupe d'apps
/// (group.app.assiette.ios) à chaque sauvegarde du journal.
/// Lisibilité d'abord : fond crème de la charte, texte encre foncée
/// explicite partout (jamais le blanc par défaut du mode sombre,
/// illisible sur crème).
enum WPalette {
    static let cream = Color(red: 1.0, green: 0.973, blue: 0.925)
    static let ink = Color(red: 0.10, green: 0.10, blue: 0.10)
    static let secondary = Color(red: 0.373, green: 0.353, blue: 0.322) // #5F5A52
    static let primary = Color(red: 0.38, green: 0.62, blue: 0.32)
    static let coral = Color(red: 0.93, green: 0.42, blue: 0.30)
    static let amber = Color(red: 0.91, green: 0.63, blue: 0.23)
    static let teal = Color(red: 0.16, green: 0.62, blue: 0.56)
    static let lavender = Color(red: 0.61, green: 0.56, blue: 0.77)
}

struct WidgetSnapshot: Codable {
    var dayKey: String
    var kcalEaten: Double
    var kcalGoal: Double
    var p: Double
    var l: Double
    var g: Double
    var pGoal: Double
    var lGoal: Double
    var gGoal: Double
    var waterMl: Int
    var waterGoalMl: Int
    // Champs ajoutés ensuite : optionnels pour relire un ancien snapshot.
    var breakfastKcal: Double?
    var lunchKcal: Double?
    var dinnerKcal: Double?
    var snackKcal: Double?
    /// Fin de la fenêtre en cours (repas ou jeûne), en secondes depuis 1970.
    var fastingEndsAt: Double?
    var fastingIsEating: Bool?
    var steps: Double?
    var stepsGoal: Int?
    var unitEnergy: String?
    var unitPortion: String?

    static func load() -> WidgetSnapshot? {
        guard let dir = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.app.assiette.ios"),
              let d = try? Data(contentsOf: dir.appending(path: "widget-snapshot.json"))
        else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: d)
    }
    var energyUnit: String {
        unitEnergy ?? (["AU", "NZ"].contains(Locale.current.region?.identifier ?? "") ? "kJ" : "kcal")
    }
    func energyText(_ kcal: Double) -> String {
        "\(Int((energyUnit == "kJ" ? kcal * 4.184 : kcal).rounded())) \(energyUnit)"
    }
    var waterText: String {
        unitPortion == "oz"
            ? String(format: "%.1f / %.1f fl oz", Double(waterMl) / 29.5735, Double(waterGoalMl) / 29.5735)
            : "\(waterMl) / \(waterGoalMl) ml"
    }
    static var placeholder: WidgetSnapshot {
        WidgetSnapshot(dayKey: "", kcalEaten: 850, kcalGoal: 1690,
                       p: 60, l: 25, g: 95, pGoal: 122, lGoal: 47, gGoal: 195,
                       waterMl: 750, waterGoalMl: 2000,
                       breakfastKcal: 320, lunchKcal: 530, dinnerKcal: 0, snackKcal: 0,
                       fastingEndsAt: Date().addingTimeInterval(4 * 3600).timeIntervalSince1970,
                       fastingIsEating: false, steps: 4200, stepsGoal: 8000)
    }
}

struct AssietteEntry: TimelineEntry {
    var date: Date
    var snap: WidgetSnapshot?
}

struct AssietteProvider: TimelineProvider {
    func placeholder(in context: Context) -> AssietteEntry {
        AssietteEntry(date: Date(), snap: .placeholder)
    }
    func getSnapshot(in context: Context, completion: @escaping (AssietteEntry) -> Void) {
        completion(AssietteEntry(date: Date(), snap: WidgetSnapshot.load() ?? .placeholder))
    }
    func getTimeline(in context: Context, completion: @escaping (Timeline<AssietteEntry>) -> Void) {
        let now = Date()
        var entries = [AssietteEntry(date: now, snap: WidgetSnapshot.load())]
        if let end = entries[0].snap?.fastingEndsAt {
            let endDate = Date(timeIntervalSince1970: end)
            if endDate > now {
                entries.append(AssietteEntry(date: endDate, snap: WidgetSnapshot.load()))
            }
        }
        let midnight = Calendar.current.startOfDay(for: now).addingTimeInterval(24 * 3600)
        completion(Timeline(entries: entries, policy: .after(midnight)))
    }
}

extension View {
    func assietteWidgetStyle() -> some View {
        self.foregroundStyle(WPalette.ink)
            .containerBackground(WPalette.cream, for: .widget)
    }
}

struct EmptyWidgetView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("🍋 assiette").font(.headline).foregroundStyle(WPalette.ink)
            Text(NSLocalizedString("Ouvrez l'app pour afficher vos calories du jour.", comment: ""))
                .font(.caption).foregroundStyle(WPalette.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
    }
}

func macroBar(_ name: String, _ v: Double, _ goal: Double, _ color: Color) -> some View {
    VStack(alignment: .leading, spacing: 2) {
        Text("\(name) \(Int(v)) / \(Int(goal)) g")
            .font(.caption2).monospacedDigit().foregroundStyle(WPalette.ink)
        ProgressView(value: min(v, goal), total: max(goal, 1)).tint(color)
    }
}

// MARK: - Calories du jour

struct CaloriesWidgetView: View {
    var entry: AssietteEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        if let s = entry.snap {
            let remaining = Int((s.kcalGoal - s.kcalEaten).rounded())
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle().stroke(WPalette.ink.opacity(0.10), lineWidth: 7)
                        Circle()
                            .trim(from: 0, to: min(1, s.kcalGoal > 0 ? s.kcalEaten / s.kcalGoal : 0))
                            .stroke(remaining >= 0 ? WPalette.primary : WPalette.coral,
                                    style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("🍋").font(.caption)
                    }
                    .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(Int((s.energyUnit == "kJ" ? Double(abs(remaining)) * 4.184 : Double(abs(remaining))).rounded()))")
                            .font(.title2.bold()).monospacedDigit()
                            .foregroundStyle(WPalette.ink)
                        Text(String(format: NSLocalizedString(remaining >= 0 ? "%@ restantes" : "%@ en trop", comment: ""), s.energyUnit))
                            .font(.caption2).foregroundStyle(WPalette.secondary)
                        Text("\(s.energyText(s.kcalEaten)) / \(s.energyText(s.kcalGoal))")
                            .font(.caption2).monospacedDigit().foregroundStyle(WPalette.secondary)
                    }
                }
                if family != .systemSmall {
                    HStack(spacing: 10) {
                        macroBar("P", s.p, s.pGoal, WPalette.coral)
                        macroBar("L", s.l, s.lGoal, WPalette.amber)
                        macroBar("G", s.g, s.gGoal, WPalette.teal)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            EmptyWidgetView()
        }
    }
}

// MARK: - Macros du jour

struct MacrosWidgetView: View {
    var entry: AssietteEntry

    var body: some View {
        if let s = entry.snap {
            VStack(alignment: .leading, spacing: 8) {
                Text(NSLocalizedString("Macros du jour", comment: ""))
                    .font(.headline).foregroundStyle(WPalette.ink)
                macroBar(NSLocalizedString("Protéines", comment: ""), s.p, s.pGoal, WPalette.coral)
                macroBar(NSLocalizedString("Lipides", comment: ""), s.l, s.lGoal, WPalette.amber)
                macroBar(NSLocalizedString("Glucides", comment: ""), s.g, s.gGoal, WPalette.teal)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            EmptyWidgetView()
        }
    }
}

// MARK: - Repas du jour

struct MealsWidgetView: View {
    var entry: AssietteEntry

    var body: some View {
        if let s = entry.snap {
            VStack(alignment: .leading, spacing: 7) {
                Text(NSLocalizedString("Repas du jour", comment: ""))
                    .font(.headline).foregroundStyle(WPalette.ink)
                mealRow(s, "sunrise.fill", NSLocalizedString("Petit déjeuner", comment: ""),
                        s.breakfastKcal ?? 0, s.kcalGoal * 0.25, WPalette.amber)
                mealRow(s, "sun.max.fill", NSLocalizedString("Déjeuner", comment: ""),
                        s.lunchKcal ?? 0, s.kcalGoal * 0.35, WPalette.primary)
                mealRow(s, "moon.fill", NSLocalizedString("Dîner", comment: ""),
                        s.dinnerKcal ?? 0, s.kcalGoal * 0.30, WPalette.lavender)
                mealRow(s, "carrot.fill", NSLocalizedString("Collation", comment: ""),
                        s.snackKcal ?? 0, s.kcalGoal * 0.10, WPalette.coral)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            EmptyWidgetView()
        }
    }

    func mealRow(_ s: WidgetSnapshot, _ icon: String, _ name: String, _ kcal: Double,
                 _ suggested: Double, _ color: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).foregroundStyle(color).frame(width: 20)
            Text(name).font(.subheadline).foregroundStyle(WPalette.ink)
            Spacer()
            Text("\(s.energyText(kcal)) / \(s.energyText(suggested))")
                .font(.caption).monospacedDigit().foregroundStyle(WPalette.secondary)
        }
    }
}


// MARK: - Ajouter un repas (raccourci façon Yazio)

/// Widget moyen : les 4 repas du jour, anneau + kcal par repas,
/// bouton + en deep link vers l'ajout d'aliment du repas choisi
/// (assiette://add?meal=breakfast|lunch|dinner|snack, géré par
/// RootView puis TodayView). Charte crème/citron, lisible.
struct MealShortcutsWidgetView: View {
    var entry: AssietteEntry

    var body: some View {
        if let s = entry.snap {
            GeometryReader { geo in
                // Contenu dimensionné sur la hauteur réelle du widget :
                // il remplit la surface sur iPhone 15 comme sur les
                // modèles plus petits, sans déborder.
                let ring = min(68, max(48, (geo.size.height - 16) * 0.47))
                HStack(spacing: 0) {
                    mealColumn(s, "sunrise.fill", "breakfast", s.breakfastKcal ?? 0,
                               s.kcalGoal * 0.25, WPalette.amber, ring: ring)
                    mealColumn(s, "sun.max.fill", "lunch", s.lunchKcal ?? 0,
                               s.kcalGoal * 0.35, WPalette.primary, ring: ring)
                    mealColumn(s, "moon.fill", "dinner", s.dinnerKcal ?? 0,
                               s.kcalGoal * 0.30, WPalette.lavender, ring: ring)
                    mealColumn(s, "carrot.fill", "snack", s.snackKcal ?? 0,
                               s.kcalGoal * 0.10, WPalette.coral, ring: ring)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 8)
                .frame(width: geo.size.width, height: geo.size.height)
            }
        } else {
            EmptyWidgetView()
        }
    }

    func mealColumn(_ s: WidgetSnapshot, _ icon: String, _ meal: String, _ kcal: Double,
                    _ suggested: Double, _ color: Color, ring: CGFloat) -> some View {
        Link(destination: URL(string: "assiette://add?meal=\(meal)")!) {
            VStack(spacing: 7) {
                ZStack {
                    Circle().stroke(WPalette.ink.opacity(0.10), lineWidth: 7)
                    Circle()
                        .trim(from: 0, to: suggested > 0 ? min(1, kcal / suggested) : 0)
                        .stroke(color, style: StrokeStyle(lineWidth: 7, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Image(systemName: icon)
                        .font(.system(size: ring * 0.33, weight: .semibold)).foregroundStyle(color)
                }
                .frame(width: ring, height: ring)
                Text(s.energyText(kcal))
                    .font(.footnote.weight(.semibold)).monospacedDigit()
                    .foregroundStyle(WPalette.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: ring * 0.52)).foregroundStyle(WPalette.primary)
                    .frame(height: ring * 0.54)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(Rectangle())
        }
    }
}

// MARK: - Jeûne intermittent

struct FastingWidgetView: View {
    var entry: AssietteEntry

    var body: some View {
        if let s = entry.snap, let endsAt = s.fastingEndsAt, let eating = s.fastingIsEating {
            let end = Date(timeIntervalSince1970: endsAt)
            VStack(alignment: .leading, spacing: 6) {
                Label(NSLocalizedString(eating ? "Fenêtre de repas" : "Jeûne en cours", comment: ""),
                      systemImage: eating ? "fork.knife" : "timer")
                    .font(.headline).foregroundStyle(WPalette.ink)
                Text(end, style: .timer)
                    .font(.title2.bold()).monospacedDigit().foregroundStyle(WPalette.ink)
                Text(NSLocalizedString(eating ? "avant la fin des repas" : "avant de remanger", comment: ""))
                    .font(.caption).foregroundStyle(WPalette.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Label(NSLocalizedString("Jeûne intermittent", comment: ""), systemImage: "timer")
                    .font(.headline).foregroundStyle(WPalette.ink)
                Text(NSLocalizedString("Activez le jeûne dans l'app pour suivre votre fenêtre.", comment: ""))
                    .font(.caption).foregroundStyle(WPalette.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Eau et pas

struct WaterStepsWidgetView: View {
    var entry: AssietteEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        if let s = entry.snap {
            VStack(alignment: .leading, spacing: 8) {
                Label(NSLocalizedString("Eau", comment: ""), systemImage: "drop.fill")
                    .font(.headline).foregroundStyle(WPalette.teal)
                Text(s.waterText)
                    .font(.title3.bold()).monospacedDigit().foregroundStyle(WPalette.ink)
                ProgressView(value: Double(min(s.waterMl, s.waterGoalMl)),
                             total: Double(max(s.waterGoalMl, 1))).tint(WPalette.teal)
                if family != .systemSmall, let steps = s.steps {
                    let goal = max(1000, s.stepsGoal ?? 8000)
                    Label(NSLocalizedString("Pas du jour", comment: ""), systemImage: "figure.walk")
                        .font(.headline).foregroundStyle(WPalette.primary)
                    Text("\(Int(steps)) / \(goal)")
                        .font(.title3.bold()).monospacedDigit().foregroundStyle(WPalette.ink)
                    ProgressView(value: min(steps, Double(goal)), total: Double(goal))
                        .tint(WPalette.primary)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            EmptyWidgetView()
        }
    }
}

// MARK: - Galerie

struct AssietteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteWidget", provider: AssietteProvider()) { entry in
            CaloriesWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Calories du jour")
        .description("Calories restantes, anneau de progression et macros du jour.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct AssietteMacrosWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteMacros", provider: AssietteProvider()) { entry in
            MacrosWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Macros du jour")
        .description("Protéines, lipides et glucides consommés par rapport à vos objectifs.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct AssietteMealsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteMeals", provider: AssietteProvider()) { entry in
            MealsWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Repas du jour")
        .description("Calories de chaque repas par rapport à la répartition suggérée.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}


struct AssietteMealShortcutsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteMealShortcuts", provider: AssietteProvider()) { entry in
            MealShortcutsWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Ajouter un repas")
        .description("Un bouton + par repas pour enregistrer directement petit déjeuner, déjeuner, dîner ou collation.")
        .supportedFamilies([.systemMedium])
        .contentMarginsDisabled()
    }
}

struct AssietteFastingWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteFasting", provider: AssietteProvider()) { entry in
            FastingWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Jeûne intermittent")
        .description("Temps restant avant de remanger ou avant la fin de la fenêtre de repas.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

struct AssietteWaterStepsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteWaterSteps", provider: AssietteProvider()) { entry in
            WaterStepsWidgetView(entry: entry).assietteWidgetStyle()
        }
        .configurationDisplayName("Eau et pas")
        .description("Eau bue par rapport à votre objectif et pas du jour depuis Apple Santé.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct AssietteWidgetBundle: WidgetBundle {
    var body: some Widget {
        AssietteWidget()
        AssietteMacrosWidget()
        AssietteMealsWidget()
        AssietteMealShortcutsWidget()
        AssietteFastingWidget()
        AssietteWaterStepsWidget()
    }
}


