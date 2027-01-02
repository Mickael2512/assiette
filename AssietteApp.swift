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

/// Recette partagée depuis une autre app : l'extension de partage
/// ajoute un élément à la file du groupe d'apps
/// (pending-recipes.json, images pending-recipe-<id>.jpg). L'app
/// importe un élément à la fois à l'ouverture ou au retour au premier
/// plan, et ne retire l'élément de la file qu'après import réussi ou
/// abandon explicite : un blocage Premium, limite gratuite ou
/// consentement ne détruit plus le partage. L'ancien fichier unique
/// pending-recipe.json (versions précédentes) est migré dans la file.
struct PendingShare: Codable {
    var id: String?
    var url: String?
    var text: String?
    var imageFile: String?
    var date: Date
    var shareID: String { id ?? "legacy-\(date.timeIntervalSince1970)" }
}

struct PendingRecipe: Identifiable {
    let shareID: String
    var id: String { shareID }
    let text: String
    var imageData: Data? = nil
    var remainingCount: Int = 0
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
    /// Paywall déjà montré pour ce partage pendant cette session :
    /// pas de boucle à chaque retour au premier plan, la recette
    /// reste en file et le paywall reviendra au prochain lancement.
    @State private var paywallShownForShare: String?
    /// Partage remis à plus tard : ne rouvre pas avant le prochain
    /// passage en arrière-plan puis retour au premier plan.
    @State private var deferredShare: String?
    @State private var verifyingPremiumForShare: String?
    @AppStorage("hasOnboarded") private var hasOnboarded = false
    @AppStorage("aiConsent") private var aiConsent = "unknown"
    @AppStorage("paywallShownAfterOnboarding") private var paywallShown = false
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
            if phase != .active { deferredShare = nil }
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
        .onChange(of: hasOnboarded) { _, _ in checkPendingShare() }
        .onChange(of: aiConsent) { _, _ in checkPendingShare() }
        .onChange(of: paywallShown) { _, _ in checkPendingShare() }
        .sheet(item: $pendingImport) { p in
            ImportView(prefill: p.text, prefillImage: p.imageData,
                       isShareImport: true, shareRemaining: p.remainingCount,
                       onShareImported: { _ in removeShare(p.shareID) },
                       onShareDiscarded: {
                           removeShare(p.shareID)
                           DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { checkPendingShare() }
                       },
                       onShareLater: { deferredShare = p.shareID },
                       onShowRecipes: { selectedTab = 1 },
                       onNextShare: {
                           DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { checkPendingShare() }
                       })
        }
        .sheet(isPresented: $pendingPaywall, onDismiss: { checkPendingShare() }) {
            NavigationStack { PaywallView() }
        }
    }

    private var shareGroupDir: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.app.assiette.ios")
    }

    /// File des partages, ancien fichier unique migré au passage.
    private func loadShareQueue() -> [PendingShare] {
        guard let dir = shareGroupDir else { return [] }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        var queue: [PendingShare] = []
        if let data = try? Data(contentsOf: dir.appendingPathComponent("pending-recipes.json")),
           let decoded = try? decoder.decode([PendingShare].self, from: data) {
            queue = decoded
        }
        let legacy = dir.appendingPathComponent("pending-recipe.json")
        if let data = try? Data(contentsOf: legacy),
           let share = try? decoder.decode(PendingShare.self, from: data) {
            queue.insert(share, at: 0)
            saveShareQueue(queue)
            try? FileManager.default.removeItem(at: legacy)
        }
        return queue
    }

    private func saveShareQueue(_ queue: [PendingShare]) {
        guard let dir = shareGroupDir else { return }
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        if let data = try? encoder.encode(queue) {
            try? data.write(to: dir.appendingPathComponent("pending-recipes.json"), options: .atomic)
        }
    }

    /// Retrait de la file : import réussi ou abandon explicite seulement.
    private func removeShare(_ shareID: String) {
        var queue = loadShareQueue()
        if let share = queue.first(where: { $0.shareID == shareID }),
           let name = share.imageFile, let dir = shareGroupDir {
            try? FileManager.default.removeItem(at: dir.appendingPathComponent(name))
        }
        queue.removeAll { $0.shareID == shareID }
        saveShareQueue(queue)
    }

    func checkPendingShare() {
        // Pas par-dessus l'onboarding, le consentement ou le paywall
        // de première ouverture : on réessaie quand ils se ferment
        // (onChange ci-dessus), le partage reste en file.
        guard hasOnboarded, aiConsent != "unknown",
              paywallShown || PremiumAccess.effective,
              pendingImport == nil, !pendingPaywall else { return }
        var queue = loadShareQueue()
        // Éléments vides (ne devrait pas arriver) : purgés sans bruit.
        let usable = queue.filter { share in
            !(share.url ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || !(share.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                || share.imageFile != nil
        }
        if usable.count != queue.count { queue = usable; saveShareQueue(queue) }
        guard let share = queue.first, share.shareID != deferredShare else { return }
        // Lien ET légende : les réseaux partagent souvent les deux, et la
        // légende contient la recette quand la page est bloquée.
        let parts = [share.url, share.text].compactMap { $0?.trimmingCharacters(in: .whitespacesAndNewlines) }.filter { !$0.isEmpty }
        var imageData: Data?
        if let name = share.imageFile, let dir = shareGroupDir {
            imageData = try? Data(contentsOf: dir.appendingPathComponent(name))
        }
        guard !parts.isEmpty || imageData != nil else { return }
        // Premium requis : lien social, ou texte/photo seuls (import
        // assisté). Le lien web simple partagé reste gratuit dans la
        // limite de 10 recettes, comme l'import web classique.
        let hasWebURL = share.url.map { !SocialRecipeLink.isSocial(urlString: $0) } ?? false
        let premiumRequired = SocialRecipeLink.isSocial(urlString: share.url)
            || SocialRecipeLink.isSocial(inText: share.text ?? "")
            || !hasWebURL
        let blocked = (premiumRequired && !PremiumAccess.effective)
            || !PremiumAccess.canAddRecipe(currentCount: store.recipes.count)
        if blocked {
            // Statut Premium en cache possiblement périmé au lancement :
            // revérifier StoreKit avant de montrer le paywall.
            if !PremiumAccess.effective, verifyingPremiumForShare != share.shareID {
                verifyingPremiumForShare = share.shareID
                Task { @MainActor in
                    let premium = PremiumStore()
                    await premium.refreshStatus()
                    verifyingPremiumForShare = nil
                    if premium.isPremium {
                        checkPendingShare()
                    } else if paywallShownForShare != share.shareID {
                        paywallShownForShare = share.shareID
                        pendingPaywall = true
                    }
                }
            } else if paywallShownForShare != share.shareID {
                paywallShownForShare = share.shareID
                pendingPaywall = true
            }
            return
        }
        pendingImport = PendingRecipe(shareID: share.shareID,
                                      text: parts.joined(separator: "\n\n"),
                                      imageData: imageData,
                                      remainingCount: queue.count - 1)
    }
}


