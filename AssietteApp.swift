import SwiftUI

@main
struct AssietteApp: App {
    @State private var store = Store()
    @AppStorage("hasOnboarded") private var done = false
    var body: some Scene {
        WindowGroup {
            RootView().environment(store).tint(Palette.primary).preferredColorScheme(.light).environment(\.locale, Locale(identifier: "fr_FR"))
                .fullScreenCover(isPresented: Binding(get: { !done }, set: { if !$0 { done = true } })) {
                    OnboardingView().environment(store)
                }
        }
    }
}

/// Recette partagée depuis une autre app : l'extension de partage dépose
/// un JSON dans le groupe d'apps, lu puis supprimé à l'ouverture.
struct PendingShare: Codable {
    var url: String?
    var text: String?
    var date: Date
}

struct PendingRecipe: Identifiable {
    let id = UUID()
    let text: String
}

struct RootView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var pendingImport: PendingRecipe?

    var body: some View {
        TabView {
            TodayView().tabItem { Label("Aujourd’hui", systemImage: "chart.pie.fill") }
            RecipesView().tabItem { Label("Recettes", systemImage: "book.closed.fill") }
            PlannerView().tabItem { Label("Semaine", systemImage: "calendar") }
            HistoryView().tabItem { Label("Historique", systemImage: "clock.fill") }
            SettingsView().tabItem { Label("Réglages", systemImage: "gearshape.fill") }
        }
        .onAppear { checkPendingShare() }
        .onChange(of: scenePhase) { _, phase in if phase == .active { checkPendingShare() } }
        .sheet(item: $pendingImport) { p in ImportView(prefill: p.text) }
    }

    func checkPendingShare() {
        guard let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.app.assiette.ios") else { return }
        let file = dir.appendingPathComponent("pending-recipe.json")
        guard let data = try? Data(contentsOf: file) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let share = try? decoder.decode(PendingShare.self, from: data) else { return }
        try? FileManager.default.removeItem(at: file)
        let text = (share.url ?? "").isEmpty ? (share.text ?? "") : (share.url ?? "")
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        pendingImport = PendingRecipe(text: text)
    }
}



