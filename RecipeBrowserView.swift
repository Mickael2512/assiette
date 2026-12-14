import SwiftUI
import WebKit

/// Navigateur de recettes : l'utilisateur cherche et navigue lui-même sur
/// les sites (Marmiton, 750g, CuisineAZ…), puis importe la recette ouverte
/// dans sa collection personnelle, comme Mela ou Paprika.
/// Rien n'est copié ni redistribué par l'app : import à l'initiative de
/// l'utilisateur, pour son usage personnel, source conservée.
struct RecipeBrowserView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var site = 0
    @State private var query = ""
    @State private var url: URL?
    @State private var currentURL: URL?
    @State private var importing = false
    @State private var message: String?

    static let sites: [(name: String, home: String, search: String)] = [
        ("Marmiton", "https://www.marmiton.org/recettes/",
         "https://www.marmiton.org/recettes/recherche.aspx?aqt="),
        ("750g", "https://www.750g.com/",
         "https://www.google.com/search?q=site%3A750g.com+recette+"),
        ("CuisineAZ", "https://www.cuisineaz.com/",
         "https://www.google.com/search?q=site%3Acuisineaz.com+recette+"),
        ("Chefclub", "https://www.chefclub.tv/fr/recettes",
         "https://www.chefclub.tv/fr/recettes?search="),
        ("Ptitchef", "https://www.ptitchef.com/recettes",
         "https://www.google.com/search?q=site%3Aptitchef.com+recette+"),
        ("Hervé Cuisine", "https://www.hervecuisine.com/recettes/",
         "https://www.hervecuisine.com/?s="),
        ("Yumelise", "https://yumelise.fr/recettes/",
         "https://yumelise.fr/?s="),
        ("Jow", "https://jow.fr/",
         "https://www.google.com/search?q=site%3Ajow.fr+recette+"),
    ]

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(Self.sites.indices, id: \.self) { i in
                        Button(Self.sites[i].name) {
                            site = i
                            url = URL(string: Self.sites[i].home)
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(site == i ? Color.green : Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(site == i ? .white : .primary)
                    }
                    Button("Tout le web") { site = -1 }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(site == -1 ? Color.green : Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(site == -1 ? .white : .primary)
                }.padding(.horizontal)
                }.padding(.vertical, 10)
                if let url {
                    WebView(url: url, currentURL: $currentURL)
                } else {
                    ContentUnavailableView("Cherchez une recette", systemImage: "globe",
                        description: Text("Tapez un plat ci-dessus, ouvrez la recette qui vous plaît, puis « Importer cette recette »."))
                        .frame(maxHeight: .infinity)
                }
            }
            .navigationTitle("Recettes du web").navigationBarTitleDisplayMode(.inline)
            .searchable(text: $query, prompt: "Un plat, ou l'adresse d'un autre site…")
            .onSubmit(of: .search) {
                let t = query.trimmingCharacters(in: .whitespaces)
                if t.contains(".") && !t.contains(" ") {
                    // Adresse directe d'un autre site (ex. www.exemple.fr/recette)
                    url = URL(string: t.hasPrefix("http") ? t : "https://" + t)
                } else if site < 0 {
                    let q = ("recette " + t).addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? t
                    url = URL(string: "https://www.google.com/search?q=" + q)
                } else {
                    let q = t.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? t
                    url = URL(string: Self.sites[site].search + q)
                }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } }
                ToolbarItem(placement: .bottomBar) {
                    Button { Task { await importCurrent() } } label: {
                        HStack {
                            if importing { ProgressView() }
                            Label("Importer cette recette", systemImage: "square.and.arrow.down.fill")
                        }.frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .disabled(importing || currentURL == nil)
                }
            }
            .alert("Import", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { if message?.hasPrefix("Recette importée") == true { dismiss() } }
            } message: { Text(message ?? "") }
            .onAppear { if url == nil { url = URL(string: Self.sites[0].home) } }
        }
    }

    func importCurrent() async {
        guard let u = currentURL else { return }
        importing = true
        defer { importing = false }
        do {
            let (dto, img) = try await Importer.fromURL(u.absoluteString)
            guard dto.error == nil, let title = dto.title, !(dto.ingredients ?? []).isEmpty else {
                message = dto.error ?? "Aucune recette détectée sur cette page. Ouvrez d'abord la fiche complète de la recette, puis réessayez."
                return
            }
            let r = Recipe(title: title, servings: max(1, dto.servings ?? 2),
                           ingredients: dto.ingredients ?? [], steps: dto.steps ?? [],
                           m: Macros(kcal: dto.kcal ?? 0, p: dto.p ?? 0, l: dto.l ?? 0, g: dto.g ?? 0),
                           image: img, url: u.absoluteString, category: "Plats",
                           prepMinutes: (dto.prepMinutes ?? 0) > 0 ? dto.prepMinutes : nil,
                           cookMinutes: (dto.cookMinutes ?? 0) > 0 ? dto.cookMinutes : nil)
            store.put(r)
            message = "Recette importée : \(title)"
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? "Import impossible sur cette page."
        }
    }
}

struct WebView: UIViewRepresentable {
    let url: URL
    @Binding var currentURL: URL?

    func makeCoordinator() -> Coordinator { Coordinator(currentURL: $currentURL) }

    func makeUIView(context: Context) -> WKWebView {
        let wv = WKWebView()
        wv.navigationDelegate = context.coordinator
        wv.load(URLRequest(url: url))
        return wv
    }
    func updateUIView(_ wv: WKWebView, context: Context) {
        if wv.url != url, context.coordinator.lastLoaded != url {
            context.coordinator.lastLoaded = url
            wv.load(URLRequest(url: url))
        }
    }
    final class Coordinator: NSObject, WKNavigationDelegate {
        @Binding var currentURL: URL?
        var lastLoaded: URL?
        init(currentURL: Binding<URL?>) { _currentURL = currentURL }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            currentURL = webView.url
        }
        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            currentURL = webView.url
        }
    }
}
