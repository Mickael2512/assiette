import WidgetKit
import SwiftUI

/// Widget assiette façon Yazio : calories restantes du jour et macros.
/// Lit le petit snapshot écrit par l'app dans le groupe d'apps
/// (group.app.assiette.ios) à chaque sauvegarde du journal.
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

    static func load() -> WidgetSnapshot? {
        guard let dir = FileManager.default.containerURL(
                forSecurityApplicationGroupIdentifier: "group.app.assiette.ios"),
              let d = try? Data(contentsOf: dir.appending(path: "widget-snapshot.json"))
        else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: d)
    }
    static var placeholder: WidgetSnapshot {
        WidgetSnapshot(dayKey: "", kcalEaten: 850, kcalGoal: 1690,
                       p: 60, l: 25, g: 95, pGoal: 122, lGoal: 47, gGoal: 195,
                       waterMl: 750, waterGoalMl: 2000)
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
        let midnight = Calendar.current.startOfDay(for: now).addingTimeInterval(24 * 3600)
        let timeline = Timeline(entries: [AssietteEntry(date: now, snap: WidgetSnapshot.load())],
                                policy: .after(midnight))
        completion(timeline)
    }
}

struct AssietteWidgetView: View {
    var entry: AssietteEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        if let s = entry.snap {
            let remaining = Int((s.kcalGoal - s.kcalEaten).rounded())
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    ZStack {
                        Circle().stroke(Color.primary.opacity(0.10), lineWidth: 7)
                        Circle()
                            .trim(from: 0, to: min(1, s.kcalGoal > 0 ? s.kcalEaten / s.kcalGoal : 0))
                            .stroke(remaining >= 0 ? Color(red: 0.38, green: 0.62, blue: 0.32)
                                                   : Color(red: 0.93, green: 0.42, blue: 0.30),
                                    style: StrokeStyle(lineWidth: 7, lineCap: .round))
                            .rotationEffect(.degrees(-90))
                        Text("🍋").font(.caption)
                    }
                    .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 1) {
                        Text("\(abs(remaining))")
                            .font(.title2.bold()).monospacedDigit()
                        Text(remaining >= 0 ? "kcal restantes" : "kcal en trop")
                            .font(.caption2).foregroundStyle(.secondary)
                        Text("\(Int(s.kcalEaten)) / \(Int(s.kcalGoal)) kcal")
                            .font(.caption2).monospacedDigit().foregroundStyle(.secondary)
                    }
                }
                if family != .systemSmall {
                    HStack(spacing: 10) {
                        macro("P", s.p, s.pGoal, Color(red: 0.93, green: 0.42, blue: 0.30))
                        macro("L", s.l, s.lGoal, Color(red: 0.91, green: 0.63, blue: 0.23))
                        macro("G", s.g, s.gGoal, Color(red: 0.16, green: 0.62, blue: 0.56))
                    }
                    Label("\(s.waterMl) / \(s.waterGoalMl) ml", systemImage: "drop.fill")
                        .font(.caption2).foregroundStyle(Color(red: 0.16, green: 0.62, blue: 0.56))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 4) {
                Text("🍋 assiette").font(.headline)
                Text("Ouvrez l'app pour afficher vos calories du jour.")
                    .font(.caption).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        }
    }

    func macro(_ name: String, _ v: Double, _ goal: Double, _ color: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("\(name) \(Int(v)) / \(Int(goal)) g")
                .font(.caption2).monospacedDigit()
            ProgressView(value: min(v, goal), total: max(goal, 1)).tint(color)
        }
    }
}

struct AssietteWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "AssietteWidget", provider: AssietteProvider()) { entry in
            AssietteWidgetView(entry: entry)
                .containerBackground(Color(red: 1.0, green: 0.973, blue: 0.925), for: .widget)
        }
        .configurationDisplayName("assiette")
        .description("Calories restantes et macros du jour.")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

@main
struct AssietteWidgetBundle: WidgetBundle {
    var body: some Widget { AssietteWidget() }
}
