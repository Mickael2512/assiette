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
    @State private var addingSite = false
    @State private var newSiteName = ""
    @State private var newSiteURL = ""
    @AppStorage("customRecipeSites") private var customSitesJSON = "[]"
    @AppStorage("hiddenRecipeSites") private var hiddenSitesJSON = "[]"

    typealias Site = (name: String, home: String, search: String)

    /// Sites par pays/langue de l'utilisateur (réglage pays ou langue appareil).
    static func defaultSites(for lang: String) -> [Site] {
        func g(_ name: String, _ home: String, _ domain: String, _ word: String) -> Site {
            (name, home, "https://www.google.com/search?q=site%3A\(domain)+\(word)+")
        }
        switch lang {
        case "en": return [
            ("BBC Good Food", "https://www.bbcgoodfood.com/recipes", "https://www.bbcgoodfood.com/search?q="),
            g("Allrecipes", "https://www.allrecipes.com/", "allrecipes.com", "recipe"),
            g("Serious Eats", "https://www.seriouseats.com/", "seriouseats.com", "recipe"),
            ("NYT Cooking", "https://cooking.nytimes.com/", "https://cooking.nytimes.com/search?q="),
            g("Food Network", "https://www.foodnetwork.com/", "foodnetwork.com", "recipe"),
            g("Jamie Oliver", "https://www.jamieoliver.com/recipes/", "jamieoliver.com", "recipe"),
            g("Delish", "https://www.delish.com/cooking/recipe-ideas/", "delish.com", "recipe"),
            g("Taste", "https://www.taste.com.au/recipes", "taste.com.au", "recipe"),
        ]
        case "de": return [
            g("Chefkoch", "https://www.chefkoch.de/", "chefkoch.de", "Rezept"),
            g("Lecker", "https://www.lecker.de/", "lecker.de", "Rezept"),
            g("Springlane", "https://www.springlane.de/rezepte/", "springlane.de", "Rezept"),
            g("EatSmarter", "https://eatsmarter.de/rezepte", "eatsmarter.de", "Rezept"),
            g("Kochbar", "https://www.kochbar.de/", "kochbar.de", "Rezept"),
            g("DasKochrezept", "https://www.daskochrezept.de/", "daskochrezept.de", "Rezept"),
        ]
        case "es": return [
            g("Recetas de Rechupete", "https://www.recetasderechupete.com/", "recetasderechupete.com", "receta"),
            g("Directo al Paladar", "https://www.directoalpaladar.com/", "directoalpaladar.com", "receta"),
            g("Recetas Gratis", "https://www.recetasgratis.net/", "recetasgratis.net", "receta"),
            g("Divina Cocina", "https://divinacocina.es/", "divinacocina.es", "receta"),
            g("Pequerecetas", "https://www.pequerecetas.com/", "pequerecetas.com", "receta"),
            g("Cocina Delirante", "https://www.cocinadelirante.com/", "cocinadelirante.com", "receta"),
        ]
        case "it": return [
            g("GialloZafferano", "https://www.giallozafferano.it/", "giallozafferano.it", "ricetta"),
            g("Fatto in Casa da Benedetta", "https://www.fattoincasadabenedetta.it/", "fattoincasadabenedetta.it", "ricetta"),
            g("Misya", "https://www.misya.info/", "misya.info", "ricetta"),
            g("Cucchiaio d'Argento", "https://www.cucchiaio.it/", "cucchiaio.it", "ricetta"),
            g("Sale&Pepe", "https://www.salepepe.it/", "salepepe.it", "ricetta"),
            g("Ricette della Nonna", "https://www.ricettedellanonna.net/", "ricettedellanonna.net", "ricetta"),
        ]
        case "ja": return [
            ("Cookpad", "https://cookpad.com/", "https://cookpad.com/search/"),
            g("Kurashiru", "https://www.kurashiru.com/", "kurashiru.com", ""),
            g("Nadia", "https://oceans-nadia.com/", "oceans-nadia.com", ""),
            g("Delish Kitchen", "https://delishkitchen.tv/", "delishkitchen.tv", ""),
            g("Orange Page", "https://www.orangepage.net/", "orangepage.net", ""),
        ]
        case "ru": return [
            g("Povarenok", "https://www.povarenok.ru/", "povarenok.ru", ""),
            g("RussianFood", "https://www.russianfood.com/", "russianfood.com", ""),
            g("Gastronom", "https://www.gastronom.ru/", "gastronom.ru", ""),
            g("Edimdoma", "https://www.edimdoma.ru/", "edimdoma.ru", ""),
            g("1000.menu", "https://1000.menu/", "1000.menu", ""),
        ]
        case "zh": return [
            ("Xiachufang", "https://www.xiachufang.com/", "https://www.xiachufang.com/search/?keyword="),
            g("Douguo", "https://www.douguo.com/", "douguo.com", ""),
            g("Meishichina", "https://www.meishichina.com/", "meishichina.com", ""),
            g("Xiangha", "https://www.xiangha.com/", "xiangha.com", ""),
        ]
        default: return [
            ("Marmiton", "https://www.marmiton.org/recettes/",
             "https://www.marmiton.org/recettes/recherche.aspx?aqt="),
            g("750g", "https://www.750g.com/", "750g.com", "recette"),
            g("CuisineAZ", "https://www.cuisineaz.com/", "cuisineaz.com", "recette"),
            ("Chefclub", "https://www.chefclub.tv/fr/recettes",
             "https://www.chefclub.tv/fr/recettes?search="),
            g("Ptitchef", "https://www.ptitchef.com/recettes", "ptitchef.com", "recette"),
        ]
        }
    }

    static var userLanguage: String {
        let saved = UserDefaults.standard.string(forKey: "foodCountry") ?? "auto"
        switch saved {
        case "fr": return "fr"
        case "us": return "en"
        case "de": return "de"
        default:
            let lang = String(Locale.preferredLanguages.first?.prefix(2) ?? "fr")
            return ["fr", "en", "de", "es", "it", "ja", "ru", "zh"].contains(lang) ? lang : "fr"
        }
    }

    var customSites: [Site] {
        let raw = (try? JSONSerialization.jsonObject(with: Data(customSitesJSON.utf8))) as? [[String]] ?? []
        return raw.compactMap { pair in
            guard pair.count == 2, let host = URL(string: pair[1])?.host else { return nil }
            return (pair[0], pair[1], "https://www.google.com/search?q=site%3A\(host)+")
        }
    }
    var hiddenSites: Set<String> {
        Set((try? JSONSerialization.jsonObject(with: Data(hiddenSitesJSON.utf8))) as? [String] ?? [])
    }
    var sites: [Site] {
        (Self.defaultSites(for: Self.userLanguage) + customSites).filter { !hiddenSites.contains($0.name) }
    }
    func removeSite(_ name: String) {
        if customSites.contains(where: { $0.name == name }) {
            let raw = (try? JSONSerialization.jsonObject(with: Data(customSitesJSON.utf8))) as? [[String]] ?? []
            let kept = raw.filter { $0.first != name }
            customSitesJSON = String(data: (try? JSONSerialization.data(withJSONObject: kept)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
        } else {
            var hidden = hiddenSites; hidden.insert(name)
            hiddenSitesJSON = String(data: (try? JSONSerialization.data(withJSONObject: Array(hidden))) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
        }
        site = 0
        if let first = sites.first { url = URL(string: first.home) }
    }

    func addSite() {
        let name = newSiteName.trimmingCharacters(in: .whitespaces)
        var addr = newSiteURL.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, !addr.isEmpty else { return }
        if !addr.hasPrefix("http") { addr = "https://" + addr }
        guard URL(string: addr)?.host != nil else { return }
        var raw = (try? JSONSerialization.jsonObject(with: Data(customSitesJSON.utf8))) as? [[String]] ?? []
        raw.append([name, addr])
        customSitesJSON = String(data: (try? JSONSerialization.data(withJSONObject: raw)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
        newSiteName = ""; newSiteURL = ""
    }

    /// Domaine propre de la page ouverte (sans www), nil sur Google.
    var currentDomain: String? {
        guard let host = currentURL?.host?.lowercased() else { return nil }
        let clean = host.hasPrefix("www.") ? String(host.dropFirst(4)) : host
        if clean == "google.com" || clean.hasPrefix("google.") { return nil }
        return clean
    }
    /// Le site ouvert n'est pas encore dans la barre des sites.
    var canAddCurrentSite: Bool {
        guard let domain = currentDomain else { return false }
        return !sites.contains { s in
            guard let h = URL(string: s.home)?.host?.lowercased() else { return false }
            let clean = h.hasPrefix("www.") ? String(h.dropFirst(4)) : h
            return clean == domain || domain.hasSuffix("." + clean) || clean.hasSuffix("." + domain)
        }
    }
    func addCurrentSiteToBar() {
        guard let domain = currentDomain, canAddCurrentSite else { return }
        var raw = (try? JSONSerialization.jsonObject(with: Data(customSitesJSON.utf8))) as? [[String]] ?? []
        raw.append([domain, "https://" + domain + "/"])
        customSitesJSON = String(data: (try? JSONSerialization.data(withJSONObject: raw)) ?? Data("[]".utf8), encoding: .utf8) ?? "[]"
        if let idx = sites.firstIndex(where: { $0.name == domain }) { site = idx }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(sites.indices, id: \.self) { i in
                        Button {
                            site = i
                            url = URL(string: sites[i].home)
                        } label: {
                            Text(sites[i].name)
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(site == i ? Palette.primary : Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(site == i ? .white : .primary)
                        .contextMenu {
                            Button("Supprimer ce site", systemImage: "trash", role: .destructive) {
                                removeSite(sites[i].name)
                            }
                        }
                    }
                    Button { addingSite = true } label: { Image(systemName: "plus") }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(.primary)
                    Button("Tout le web") {
                            site = -1
                            let t = query.trimmingCharacters(in: .whitespaces)
                            if t.isEmpty {
                                url = URL(string: "https://www.google.com")
                            } else {
                                let q = t.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? t
                                url = URL(string: "https://www.google.com/search?q=" + q)
                            }
                        }
                        .font(.subheadline.weight(.medium))
                        .padding(.horizontal, 14).padding(.vertical, 7)
                        .background(site == -1 ? Palette.primary : Color(.secondarySystemGroupedBackground), in: Capsule())
                        .foregroundStyle(site == -1 ? .white : .primary)
                }.padding(.horizontal)
                }.padding(.vertical, 10)
                if canAddCurrentSite, let domain = currentDomain {
                    Button { addCurrentSiteToBar() } label: {
                        Label("Ajouter \(domain) à la barre", systemImage: "plus.circle.fill")
                            .font(.subheadline.weight(.medium))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                    }
                    .background(Palette.primary.opacity(0.15), in: Capsule())
                    .foregroundStyle(Palette.primary)
                    .padding(.horizontal).padding(.bottom, 10)
                }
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
                    let q = t.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? t
                    url = URL(string: "https://www.google.com/search?q=" + q)
                } else {
                    let q = t.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? t
                    url = URL(string: sites[site].search + q)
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
            .sheet(isPresented: $addingSite) {
                NavigationStack {
                    Form {
                        TextField("Nom du site", text: $newSiteName)
                        TextField("Adresse (ex. www.exemple.fr)", text: $newSiteURL)
                            .keyboardType(.URL).autocorrectionDisabled()
                            .textInputAutocapitalization(.never)
                    }
                    .navigationTitle("Ajouter un site").navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Annuler") { addingSite = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Ajouter") { addSite(); addingSite = false }
                        }
                    }
                }.presentationDetents([.medium])
            }
            .alert("Import", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { if message?.hasPrefix("Recette importée") == true { dismiss() } }
            } message: { Text(message ?? "") }
            .onAppear { if url == nil, let first = sites.first { url = URL(string: first.home) } }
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




