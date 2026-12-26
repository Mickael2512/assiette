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
                        && !PremiumAccess.effective },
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
    var imageFile: String?
    var date: Date
}

struct PendingRecipe: Identifiable {
    let id = UUID()
    let text: String
    var imageData: Data? = nil
}

struct RootView: View {
    @Environment(Store.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    /// Planificateur partagé : Semaine et fiche Recettes (« Planifier
    /// dans Semaine ») lisent/écrivent la même instance, jamais deux
    /// copies qui s'écraseraient au premier enregistrement.
    @StateObject private var planner = PlannerStore()
    @State private var pendingImport: PendingRecipe?
    @State private var pendingPaywall = false
    /// Onglet courant, en mémoire seulement : lancement à froid =
    /// accueil (souhaité), simple arrière-plan = même onglet.
    /// Tags explicites 0...4 sur chaque onglet ci-dessous : sans
    /// tag, la sélection n'est pas fiable et un retour au premier
    /// plan pouvait retomber sur l'accueil (bug signalé sur une
    /// recette ouverte).
    @State private var selectedTab = 0
    /// Repas demandé par le widget raccourci (assiette://add?meal=…),
    /// consommé par TodayView qui ouvre l'ajout d'aliment du repas.
    @State private var pendingAddMeal: Meal?

    var body: some View {
        TabView(selection: $selectedTab) {
            TodayView(pendingAddMeal: $pendingAddMeal).tag(0)
                .tabItem { Label("Aujourd’hui", systemImage: "chart.pie.fill") }
            RecipesView().tag(1)
                .tabItem { Label("Recettes", systemImage: "book.closed.fill") }
            PlannerView().tag(2)
                .tabItem { Label("Semaine", systemImage: "calendar") }
            HistoryView().tag(3)
                .tabItem { Label("Historique", systemImage: "clock.fill") }
            SettingsView().tag(4)
                .tabItem { Label("Réglages", systemImage: "gearshape.fill") }
        }
        .environmentObject(planner)
        .onAppear {
            checkPendingShare()
            // Corrections anonymes en attente : envoi opportuniste.
            Task { await CorrectionStore.shared.flushQueue() }
            // Poids Santé : lu à l'ouverture (si synchro activée).
            store.syncHealthWeights()
        }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                checkPendingShare()
                Task { await CorrectionStore.shared.flushQueue() }
                // Et à chaque retour dans l'app : une pesée faite entre-temps
                // dans Santé (balance connectée, autre app) met à jour
                // la courbe et le profil si elle est plus récente.
                store.syncHealthWeights()
            }
        }
        .onOpenURL { url in
            // Widget raccourci repas : assiette://add?meal=breakfast|lunch|dinner|snack
            guard url.scheme == "assiette", url.host == "add",
                  let raw = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                      .queryItems?.first(where: { $0.name == "meal" })?.value,
                  let meal = Meal(rawValue: raw) else { return }
            selectedTab = 0
            pendingAddMeal = meal
        }
        .sheet(item: $pendingImport) { p in ImportView(prefill: p.text, prefillImage: p.imageData) }
        .sheet(isPresented: $pendingPaywall) { NavigationStack { PaywallView() } }
    }

    func checkPendingShare() {
        guard let dir = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.app.assiette.ios") else { return }
        let file = dir.appendingPathComponent("pending-recipe.json")
        guard let data = try? Data(contentsOf: file) else { return }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let share = try? decoder.decode(PendingShare.self, from: data) else { return }
        try? FileManager.default.removeItem(at: file)
        // Lien ET légende : les réseaux partagent souvent les deux, et la
        // légende contient la recette quand la page est bloquée.
        let parts = [share.url, share.text].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var imageData: Data?
        if let name = share.imageFile {
            let imgFile = dir.appendingPathComponent(name)
            imageData = try? Data(contentsOf: imgFile)
            try? FileManager.default.removeItem(at: imgFile)
        }
        guard !parts.isEmpty || imageData != nil else { return }
        // Partage depuis un réseau social : Premium (paywall doux,
        // fermable ; repartager après abonnement). L'import web
        // classique partagé de la même façon n'est pas concerné.
        if !PremiumAccess.effective
            && (SocialRecipeLink.isSocial(urlString: share.url)
                || SocialRecipeLink.isSocial(inText: share.text ?? "")) {
            pendingPaywall = true
            return
        }
        // Même limite gratuite que le bouton + : le partage ne la contourne pas.
        if !PremiumAccess.effective && store.recipes.count >= 10 {
            pendingPaywall = true
            return
        }
        pendingImport = PendingRecipe(text: parts.joined(separator: "\n\n"), imageData: imageData)
    }
}

