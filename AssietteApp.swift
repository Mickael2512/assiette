import SwiftUI

@main
struct AssietteApp: App {
    init() { InterFont.register() }
    @State private var store = Store()
    @State private var premium = PremiumStore()
    @AppStorage("hasOnboarded") private var done = false
    @AppStorage("aiConsent") private var aiConsent = "unknown"
    @AppStorage("paywallShownAfterOnboarding") private var paywallShown = false
    var body: some Scene {
        WindowGroup {
            RootView().environment(store).tint(Palette.primary).preferredColorScheme(.light)
                .task {
                    premium.startListening()
                    await premium.refreshStatus()
                }
                .font(.inter(.body))
                .fullScreenCover(isPresented: Binding(get: { !done }, set: { if !$0 { done = true } })) {
                    OnboardingView().environment(store).font(.inter(.body))
                }
                .sheet(isPresented: Binding(get: { done && aiConsent == "unknown" }, set: { _ in })) {
                    ConsentView().font(.inter(.body))
                }
                .sheet(isPresented: Binding(
                    get: { done && aiConsent != "unknown" && !paywallShown
                        && !DevPremium.effective },
                    set: { if !$0 { paywallShown = true } })) {
                    NavigationStack { PaywallView() }.font(.inter(.body))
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
    @Environment(Store.self) private var store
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
        .onAppear {
            checkPendingShare()
            // Poids Santé : lu à l'ouverture (si synchro activée).
            store.syncHealthWeights()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                checkPendingShare()
                // Et à chaque retour dans l'app : une pesée faite entre-temps
                // dans Santé (balance connectée, autre app) met à jour
                // la courbe et le profil si elle est plus récente.
                store.syncHealthWeights()
            }
        }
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
