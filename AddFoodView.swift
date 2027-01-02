import SwiftUI
import PhotosUI
import UIKit
import VisionKit

struct AddFoodView: View {
    let day: Date
    /// Repas présélectionné par la section d'où vient l'ajout, modifiable ici.
    @State private var meal: Meal
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var mode = 0
    @State private var text = ""
    @State private var busy = false
    @State private var err = ""
    @State private var cands: [Cand] = []
    @State private var hits: [OFFResult] = []
    @State private var picked: OFFResult?
    /// Ligne dont la fiche quantité est dépliée, à son emplacement
    /// dans la liste (accordéon) : « hit:<id> », « fav:<id> » ou
    /// « custom:<id> ». Nil = fiche en section séparée (repli).
    /// Toucher une autre ligne replie celle-ci et déplie la nouvelle ;
    /// retoucher la même ligne la replie.
    @State private var pickedRowID: String?
    /// Quantité et unité de la portion choisie (défaut : 100 g).
    @State private var qty: Double = 100
    @State private var unit: PortionUnit = .gramme
    @State private var photo: PhotosPickerItem?
    @State private var scanning = false
    @State private var cam = false
    @State private var searchTask: Task<Void, Never>?
    /// Génération de recherche : seule la dernière frappe applique
    /// ses résultats (les tâches annulées ne doivent rien écraser).
    @State private var searchGeneration = 0
    @State private var aiFactors: [UUID: Double] = [:]
    @State private var showingCreateFood = false
    @State private var pendingAdd: Cand?
    @State private var showFastingAlert = false
    /// Ajout aux valeurs toutes à zéro : confirmation demandée,
    /// jamais un 0 inventé en silence (capture 18/12 : lait et
    /// framboises à 0 kcal au journal).
    @State private var pendingZeroAdd: Cand?
    @State private var showZeroAlert = false
    /// Nombre d'aliments ajoutés depuis l'ouverture (ajout multiple façon
    /// Yazio : l'écran reste ouvert, « Terminé » le referme).
    @State private var addedCount = 0
    /// Candidats estimation déjà ajoutés (individuellement ou via
    /// « Tout ajouter ») : bouton désactivé, aucun doublon au tap
    /// répété. Remis à zéro à chaque nouvelle estimation.
    @State private var addedCandIDs: Set<UUID> = []
    @State private var pendingBulk = false
    @State private var pendingBulkZero = false
    @State private var browsingRecipes = false
    @State private var modifyingRecipe: Recipe?
    /// Corrections locales de fiches (appliquées à l'affichage,
    /// journal jamais réécrit) et fiche en cours de correction.
    @State private var correctionStore = CorrectionStore.shared
    @State private var correctionTarget: OFFResult?
    /// Aliment personnalisé en cours d'envoi anonyme depuis sa
    /// fiche « Mes aliments » (confirmation avant tout envoi).
    @State private var customFoodToSend: CustomFood?

    init(meal: Meal, day: Date) {
        self.day = day
        _meal = State(initialValue: meal)
    }

    /// Aliments déjà saisis, triés par fréquence puis par récence (5 maximum).
    var recents: [Cand] {
        struct R { var name: String; var count: Int; var last: Date; var detail: String; var m: Macros; var source: String; var brand: String; var categories: [String]; var portionGrams: Double?; var info: FoodInfo? }
        var dict: [String: R] = [:]
        for e in store.entries {
            // Même nom, marques différentes = aliments différents.
            // Nom nettoyé : l'ancien pavé et le nom propre du même
            // produit ne font qu'un seul récent.
            let key = normSearch(displayName(e.name, brand: e.brand ?? ""))
                + "|" + normSearch(e.brand ?? "")
            if var r = dict[key] {
                r.count += 1
                // Quantité/macros/métadonnées de la DERNIÈRE occurrence.
                if e.date >= r.last {
                    r.last = e.date; r.detail = e.detail; r.m = e.m; r.source = e.source
                    r.brand = e.brand ?? ""; r.categories = e.categories ?? []
                    r.portionGrams = e.portionGrams; r.info = e.info
                }
                dict[key] = r
            } else {
                dict[key] = R(name: displayName(e.name, brand: e.brand ?? ""),
                              count: 1, last: e.date, detail: e.detail,
                              m: e.m, source: e.source, brand: e.brand ?? "",
                              categories: e.categories ?? [],
                              portionGrams: e.portionGrams, info: e.info)
            }
        }
        return dict.values.sorted { ($0.count, $0.last) > ($1.count, $1.last) }.prefix(5)
            .map { Cand(name: $0.name, detail: $0.detail, m: $0.m, source: $0.source,
                        brand: $0.brand,
                        categories: mergedFoodCategories($0.categories, name: $0.name, brand: $0.brand),
                        portionGrams: $0.portionGrams, info: $0.info) }
    }

    // MARK: - Personnalisation locale (sans compte, sans envoi)
    //
    // Le classement apprend du journal de l'appareil uniquement :
    // fréquence d'ajout, récence, même repas et favoris remontent
    // l'aliment habituel dans les résultats. Bonus plafonné pour ne
    // jamais faire passer un aliment hors sujet devant le résultat
    // exact cherché. Aucune donnée ne quitte l'iPhone.

    struct UsageStat {
        var count = 0
        var last = Date.distantPast
        var sameMealCount = 0
        var brands: Set<String> = []
    }

    func usageStats() -> [String: UsageStat] {
        var stats: [String: UsageStat] = [:]
        for e in store.entries {
            let key = normSearch(e.name)
            var st = stats[key] ?? UsageStat()
            st.count += 1
            if e.date > st.last { st.last = e.date }
            if e.meal == meal { st.sameMealCount += 1 }
            if let brand = e.brand, !brand.isEmpty {
                st.brands.insert(normSearch(brand))
            } else if let sep = e.detail.range(of: " · ") {
                let brand = String(e.detail[..<sep.lowerBound])
                if !brand.isEmpty, Double(brand) == nil {
                    st.brands.insert(normSearch(brand))
                }
            }
            stats[key] = st
        }
        return stats
    }

    /// Instantané de personnalisation passé à la recherche hors
    /// thread principal (le Store, lui, reste sur le principal).
    struct SearchContext {
        var stats: [String: UsageStat]
        var favoriteNames: Set<String>
    }

    func searchContext() -> SearchContext {
        SearchContext(stats: usageStats(),
                      favoriteNames: Set(store.favorites.map {
                          normSearch($0.name)
                      }))
    }

    nonisolated static func personalBonus(name: String, brand: String = "",
                                          ctx: SearchContext) -> Double {
        func norm(_ s: String) -> String {
            normalizeFoodName(s).trimmingCharacters(in: .whitespaces)
        }
        var bonus = 0.0
        let key = norm(name)
        if let st = ctx.stats[key] {
            bonus += min(6, log2(Double(st.count) + 1) * 1.8)
            let days = Date().timeIntervalSince(st.last) / 86400
            if days <= 7 { bonus += 3 }
            else if days <= 30 { bonus += 2 }
            else if days <= 90 { bonus += 1 }
            bonus += min(3, Double(st.sameMealCount))
            if !brand.isEmpty, st.brands.contains(norm(brand)) {
                bonus += 2
            }
        }
        if ctx.favoriteNames.contains(key) { bonus += 4 }
        return min(12, bonus)
    }

    /// Nom affiché d'un aliment déjà stocké (favori, récent, repas
    /// type) : le nettoyage des noms de produits s'applique aussi
    /// aux anciens noms pavés (« Auchan BioLAIT DEMI ECREME… »),
    /// sans réécrire les données stockées ni l'historique.
    func displayName(_ name: String, brand: String = "") -> String {
        let cleaned = FoodDB.cleanedProductName(name, brand: brand)
        return cleaned.isEmpty ? name : cleaned
    }

    /// Valeurs toutes à zéro hors boissons sans calories : fiche
    /// incomplète ou portion sans poids, pas un vrai 0.
    func hasUnknownValues(_ c: Cand) -> Bool {
        guard c.m.kcal == 0, c.m.p == 0, c.m.l == 0, c.m.g == 0
        else { return false }
        let n = normalizeFoodName(c.name)
        return ![" eau ", " water ", " zero ", " sans calories ",
                 " edulcorant "].contains { n.contains($0) }
    }

    /// Ajout avec garde-fou valeurs inconnues. `known` = macros
    /// calculées par l'écran appelant (fiche quantité après
    /// conversion d'unité, ajout rapide) : si le candidat arrive
    /// à zéro alors que des valeurs connues > 0 existent, ce sont
    /// elles qui comptent, jamais d'alerte en faux positif
    /// (captures 18/12 : lait en verre 97 kcal, Coca 105 kcal,
    /// alerte affichée à l'ouverture/fermeture de l'accordéon).
    func add(_ c: Cand, known: Macros? = nil) {
        var c = c
        if c.m.kcal == 0, c.m.p == 0, c.m.l == 0, c.m.g == 0 {
            if let known, known.kcal > 0 || known.p > 0
                || known.l > 0 || known.g > 0 {
                c.m = known
            } else if let p = picked,
                      displayName(c.name, brand: c.brand)
                        == displayName(p.name, brand: p.brand),
                      portionMacros.kcal > 0 || portionMacros.p > 0
                        || portionMacros.l > 0 || portionMacros.g > 0 {
                c.m = portionMacros
            }
        }
        if hasUnknownValues(c) {
            pendingZeroAdd = c
            showZeroAlert = true
            return
        }
        // Avertissement doux si on ajoute un aliment hors fenêtre de repas
        // (seulement pour aujourd'hui : un repas passé ne concerne pas le
        // jeûne en cours). Non bloquant : on peut toujours ajouter.
        if Calendar.current.isDateInToday(day),
           let status = store.fasting.status(), !status.isEating {
            pendingAdd = c
            showFastingAlert = true
            return
        }
        confirmAdd(c)
    }
    func confirmAdd(_ c: Cand) {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        store.add(Entry(date: day, meal: meal, name: c.name, detail: c.detail, m: c.m, source: c.source, brand: c.brand.isEmpty ? nil : c.brand, categories: c.categories.isEmpty ? nil : c.categories, portionGrams: c.portionGrams, info: c.info))
        // Ajout multiple : l'écran reste ouvert pour enchaîner les aliments,
        // le bouton « Terminé (n) » le referme.
        addedCount += 1
        if cands.contains(where: { $0.id == c.id }) {
            addedCandIDs.insert(c.id)
        }
        picked = nil
        pickedRowID = nil
    }
    /// Nouvelle estimation (texte ou photo) : remplace les candidats
    /// et réarme les boutons d'ajout.
    func setCands(_ new: [Cand]) {
        cands = new; hits = []
        addedCandIDs = []; aiFactors = [:]
        pendingBulk = false; pendingBulkZero = false
    }
    func scaledCand(_ c: Cand) -> Cand {
        let factor = aiFactors[c.id] ?? 1
        return Cand(id: c.id, name: c.name,
                    detail: scaledDetail(c.detail, factor),
                    m: c.m.scaled(factor), source: c.source,
                    brand: c.brand, categories: c.categories,
                    portionGrams: c.portionGrams.map { $0 * factor },
                    info: c.info)
    }
    /// Candidats pas encore ajoutés, portions choisies appliquées.
    var remainingCands: [Cand] {
        cands.filter { !addedCandIDs.contains($0.id) }.map(scaledCand)
    }
    var remainingKcal: Int {
        Int(remainingCands.reduce(0) { $0 + $1.m.kcal }.rounded())
    }
    /// « Tout ajouter » : tous les candidats restants en un tap,
    /// portions choisies respectées. Mêmes garde-fous que l'ajout
    /// individuel (jeûne, valeurs inconnues), une seule alerte.
    func addAll() {
        let rest = remainingCands
        guard !rest.isEmpty else { return }
        if Calendar.current.isDateInToday(day),
           let status = store.fasting.status(), !status.isEating {
            pendingBulk = true; showFastingAlert = true; return
        }
        if rest.contains(where: hasUnknownValues) {
            pendingBulkZero = true; showZeroAlert = true; return
        }
        doAddAll()
    }
    func doAddAll() {
        // Recalculé au moment de l'ajout : un tap répété ou une
        // alerte confirmée deux fois ne crée aucun doublon.
        for c in remainingCands { confirmAdd(c) }
        pendingBulk = false; pendingBulkZero = false
    }
    func run(_ job: @escaping () async throws -> Void) {
        busy = true; err = ""
        Task { do { try await job() } catch { err = error.localizedDescription }; busy = false }
    }
    /// Vrai si l'erreur vient du réseau (hors-ligne, délai dépassé…) plutôt
    /// que du service Open Food Facts lui-même.
    static func isNetworkError(_ error: Error) -> Bool {
        guard let e = error as? URLError else { return false }
        switch e.code {
        case .notConnectedToInternet, .networkConnectionLost, .timedOut,
             .cannotFindHost, .cannotConnectToHost, .dataNotAllowed:
            return true
        default:
            return false
        }
    }
    func go() {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return }
        if mode == 0 {
            scheduleSearch(q, debounce: false, explicit: true)
        } else {
            run { setCands(try await AI.estimate(q, nil)) }
        }
    }

    /// Recherche aliments : classement local et fusion HORS du
    /// thread principal (avant : 3 341 lignes × déduction de
    /// catégorie sur le principal à chaque frappe, clavier figé
    /// puis app tuée par le watchdog, build 110). Débounce,
    /// annulation coopérative et garde de génération : seule la
    /// dernière requête applique ses résultats.
    func scheduleSearch(_ q: String, debounce: Bool, explicit: Bool) {
        searchTask?.cancel()
        searchGeneration += 1
        let generation = searchGeneration
        let ctx = searchContext()
        if explicit { busy = true }
        searchTask = Task {
            if debounce {
                try? await Task.sleep(nanoseconds: 350_000_000)
            }
            guard !Task.isCancelled, generation == searchGeneration else {
                if explicit && generation == searchGeneration { busy = false }
                return
            }
            async let localTask = Self.localSearch(q, ctx: ctx)
            var off: [OFFResult] = []
            var offError: Error?
            do { off = try await FoodDB.search(q) } catch { offError = error }
            let ciqual = await localTask
            guard !Task.isCancelled, generation == searchGeneration else {
                if explicit && generation == searchGeneration { busy = false }
                return
            }
            let merged = await Self.mergeSearch(q, ciqual: ciqual,
                                                off: off, ctx: ctx)
            guard !Task.isCancelled, generation == searchGeneration else {
                if explicit && generation == searchGeneration { busy = false }
                return
            }
            hits = correctionStore.applying(to: merged)
            cands = []; picked = nil; pickedRowID = nil
            if explicit { busy = false }
            if let offError {
                let cause = Self.isNetworkError(offError)
                    ? String(localized: "Pas de connexion internet")
                    : String(localized: "Recherche en ligne injoignable pour le moment")
                err = hits.isEmpty
                    ? String(format: String(localized: "%@, et aucun résultat pour cette recherche."), cause)
                    : String(format: String(localized: "%@ : seuls les résultats hors-ligne sont affichés."), cause)
            } else if explicit && hits.isEmpty {
                err = String(localized: "Aucun résultat pour cette recherche.")
            } else {
                err = ""
            }
        }
    }

    nonisolated static func localSearch(_ q: String,
                                        ctx: SearchContext) async -> [OFFResult] {
        rankedCiqual(q, ctx: ctx)
    }

    nonisolated static func mergeSearch(_ q: String, ciqual: [OFFResult],
                                        off: [OFFResult],
                                        ctx: SearchContext) async -> [OFFResult] {
        mergedHits(q, ciqual: ciqual, off: off, ctx: ctx)
    }

    func analyze(_ img: UIImage) {
        run { setCands(try await AI.estimate(text, img)) }
    }
    func analyzeItem(_ item: PhotosPickerItem?) {
        guard let item else { return }
        run {
            guard let d = try await item.loadTransferable(type: Data.self), let img = UIImage(data: d) else { throw AIError.bad(String(localized: "Photo illisible.")) }
            setCands(try await AI.estimate(text, img))
        }
    }
    func lookup(_ code: String) {
        run {
            do {
                if let r = try await FoodDB.barcode(code) {
                    let shown = correctionStore.applying(to: r)
                    hits = [shown]; picked = shown
                    pickedRowID = "hit:\(shown.id)"; cands = []
                    resetQuantity()
                }
                else { err = String(localized: "Produit introuvable.") }
            } catch {
                err = Self.isNetworkError(error)
                    ? String(localized: "Pas de connexion internet : impossible de vérifier ce code-barres.")
                    : error.localizedDescription
            }
        }
    }

    // MARK: - Aliments personnalisés et favoris

    /// Favoris filtrés par la recherche (tous si le champ est vide).
    var favoriteMatches: [FavFood] {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.favorites }
        let ctx = searchContext()
        return store.favorites
            .filter { f in
                foodNameRank(name: f.name + " " + (f.brand ?? "") + " "
                             + foodCategorySearchText(name: f.name, brand: f.brand ?? "",
                                                      categories: f.categories ?? []),
                             query: q) <= 2
                || foodNameTypoMatch(name: f.name, query: q)
            }
            // Score calculé une fois par élément, pas à chaque
            // comparaison du tri (et à chaque rendu).
            .map { item in
                (item, foodRelevanceScore(name: item.name, query: q)
                    - Self.personalBonus(name: item.name,
                                         brand: item.brand ?? "", ctx: ctx))
            }
            .sorted { $0.1 < $1.1 }
            .map { $0.0 }
    }

    /// Aliments perso filtrés par la recherche (tous si le champ est vide).
    var customMatches: [CustomFood] {
        let q = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return store.customFoods }
        let ctx = searchContext()
        return store.customFoods
            .filter { cf in
                foodNameRank(name: cf.name + " " + (cf.brand ?? "") + " "
                             + foodCategorySearchText(name: cf.name, brand: cf.brand ?? "",
                                                      categories: cf.categories ?? []),
                             query: q) <= 2
                || foodNameTypoMatch(name: cf.name, query: q)
            }
            // Score calculé une fois par élément, pas à chaque
            // comparaison du tri (et à chaque rendu).
            .map { item in
                (item, foodRelevanceScore(name: item.name, query: q)
                    - Self.personalBonus(name: item.name,
                                         brand: item.brand ?? "", ctx: ctx))
            }
            .sorted { $0.1 < $1.1 }
            .map { $0.0 }
    }

    /// Sous-titre d'un résultat, façon Yazio : portion par défaut plutôt que
    /// 100 g quand l'aliment se compte (« CIQUAL · 1 unité (120 g) : … »).
    /// La marque, quand il y en a une, s'affiche sur sa propre ligne.
    func hitSubtitle(_ h: OFFResult) -> String {
        // Portion par défaut de la famille : 1 fruit, 1 pot, 1 bol,
        // 1 tranche, 1 biscuit, 1 canette, 250 ml, 1 c. à soupe de
        // sauce/huile, 150 g de pâtes, 40 g de céréales, sinon 100 g.
        let d = foodDefaultPortion(name: h.name, brand: h.brand,
                                   categories: h.categories,
                                   portionGrams: h.portionGrams)
        let detail = portionDetail(qty: d.qty, unit: d.unit, foodName: h.name,
                                   portionGrams: h.portionGrams,
                                   brand: h.brand, categories: h.categories)
        return "\(detail) : \(h.per100.scaled(d.grams / 100).line)"
    }

    /// Ajout rapide depuis un résultat (bouton +) : quantité par
    /// défaut de la famille, sans passer par le sélecteur.
    func quickAdd(_ h: OFFResult) {
        let d = foodDefaultPortion(name: h.name, brand: h.brand,
                                   categories: h.categories,
                                   portionGrams: h.portionGrams)
        let detail = portionDetail(qty: d.qty, unit: d.unit, foodName: h.name,
                                   portionGrams: h.portionGrams,
                                   brand: h.brand, categories: h.categories)
        let macros = h.per100.scaled(d.grams / 100)
        add(Cand(name: h.name,
                 detail: h.brand.isEmpty ? detail : "\(h.brand) · \(detail)",
                 m: macros, source: h.source,
                 brand: h.brand, categories: h.categories,
                 portionGrams: h.portionGrams, info: h.info),
            known: macros)
    }

    /// Nom court + précision : « Banane, chair sans peau, crue » donne
    /// (« Banane », « chair sans peau, crue »). Sans virgule : (nom, nil).
    /// Le nom complet reste celui enregistré au journal.
    func splitName(_ name: String) -> (short: String, qualifier: String?) {
        guard let i = name.firstIndex(of: ",") else { return (name, nil) }
        let short = String(name[..<i]).trimmingCharacters(in: .whitespaces)
        let qualifier = String(name[name.index(after: i)...]).trimmingCharacters(in: .whitespaces)
        guard !short.isEmpty, !qualifier.isEmpty else { return (name, nil) }
        return (short, qualifier)
    }

    /// Détail de la portion choisie, avec la marque devant quand il y en a
    /// une (« Andros · 100 g »). Les grammes restent en fin de chaîne pour
    /// que `gramsIn` continue de les extraire (favoris, récents).
    func pickedDetail() -> String {
        guard let p = picked else { return portionDetail(qty: qty, unit: unit, foodName: "") }
        let d = portionDetail(qty: qty, unit: unit, foodName: p.name, portionGrams: p.portionGrams, brand: p.brand, categories: p.categories)
        return p.brand.isEmpty ? d : "\(p.brand) · \(d)"
    }

    /// Marqueur d'une correction locale : crayon vert, distinct
    /// de la coche orange réservée aux fiches vérifiées par nos
    /// soins. Jamais les deux à la fois (isVerified l'interdit).
    @ViewBuilder func correctedBadge(_ h: OFFResult) -> some View {
        if h.isUserCorrected {
            Image(systemName: "pencil.circle.fill")
                .font(.inter(.footnote, .semibold))
                .foregroundStyle(Palette.primary)
                .accessibilityLabel(String(localized: "Valeurs corrigées par toi"))
        }
    }

    /// Coche « vérifié » à côté du nom (bases officielles
    /// embarquées et fiches complètes plausibles contrôlées),
    /// sans afficher la source. Orange corail de la charte
    /// assiette (Palette.coral, pas le bleu Yazio ni le vert),
    /// libellée pour VoiceOver.
    @ViewBuilder func verifiedBadge(_ h: OFFResult) -> some View {
        if h.isVerified {
            Image(systemName: "checkmark.seal.fill")
                .font(.inter(.footnote, .semibold))
                .foregroundStyle(Palette.coral)
                .accessibilityLabel(String(localized: "Produit vérifié"))
        }
    }

    /// Étoile favori (pleine si déjà favori).
    func starButton(name: String, source: String, fav: FavFood) -> some View {
        Button { store.toggleFavorite(fav) } label: {
            Image(systemName: store.isFavorite(name: name, source: source, detail: fav.detail) ? "star.fill" : "star")
                .foregroundStyle(store.isFavorite(name: name, source: source, detail: fav.detail) ? Palette.amber : Palette.muted)
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(store.isFavorite(name: name, source: source, detail: fav.detail)
                            ? String(format: String(localized: "Retirer %@ des favoris"), name) : String(format: String(localized: "Ajouter %@ aux favoris"), name))
    }

    /// Toucher un favori ouvre le sélecteur de quantité comme un résultat OFF
    /// quand sa portion s'exprime en grammes, sinon l'ajoute directement.
    func pickFavorite(_ f: FavFood) {
        if pickedRowID == "fav:\(f.id)", picked != nil {
            withAnimation(.easeInOut(duration: 0.25)) {
                picked = nil; pickedRowID = nil
            }
            return
        }
        let brand = f.brand ?? ""
        let cats = mergedFoodCategories(f.categories ?? [], name: f.name, brand: brand)
        if let g = gramsIn(f.detail), g > 0 {
            withAnimation(.easeInOut(duration: 0.25)) {
                picked = correctionStore.applying(to: OFFResult(
                                   name: displayName(f.name, brand: brand),
                                   brand: brand,
                                   per100: f.m.scaled(100 / g), source: f.source,
                                   portionGrams: f.portionGrams, categories: cats, info: f.info))
                pickedRowID = "fav:\(f.id)"
            }
            resetQuantity()
        } else {
            add(Cand(name: displayName(f.name, brand: brand),
                     detail: f.detail, m: f.m, source: f.source,
                     brand: brand, categories: cats,
                     portionGrams: f.portionGrams, info: f.info),
                known: f.m)
        }
    }

    /// Macros d'un favori après correction locale éventuelle
    /// (même portion en grammes, valeurs corrigées pour 100).
    func favoriteMacros(_ f: FavFood) -> Macros {
        guard let g = gramsIn(f.detail), g > 0,
              let c = correctionStore.correction(
                  name: displayName(f.name, brand: f.brand ?? ""),
                  brand: f.brand ?? "") else { return f.m }
        return c.per100.scaled(g / 100)
    }

    /// Nom affiché d'un favori après correction locale éventuelle.
    func favoriteName(_ f: FavFood) -> String {
        correctionStore.correction(
            name: displayName(f.name, brand: f.brand ?? ""),
            brand: f.brand ?? "")?.name
            ?? displayName(f.name, brand: f.brand ?? "")
    }

    /// Fréquent après correction locale éventuelle : mêmes
    /// grammes, valeurs corrigées. L'entrée d'origine du journal
    /// n'est jamais réécrite.
    func correctedRecent(_ c: Cand) -> Cand {
        guard let g = gramsIn(c.detail), g > 0,
              let corr = correctionStore.correction(
                  name: c.name, brand: c.brand) else { return c }
        var out = c
        out.name = corr.name
        out.brand = corr.brand
        out.m = corr.per100.scaled(g / 100)
        if let pg = corr.portionGrams, pg > 0 { out.portionGrams = pg }
        return out
    }

    /// Après enregistrement/suppression d'une correction :
    /// réafficher la fiche à jour, en place dans la liste.
    func refreshAfterCorrection(_ shown: OFFResult) {
        if picked?.id == shown.id { picked = shown }
        if let i = hits.firstIndex(where: { $0.id == shown.id }) {
            hits[i] = shown
        }
    }

    /// Extrait les grammes d'une portion : « 150 g », « Andros · 100 g »
    /// (marque devant) ou « 2 c. à soupe (27 g) » (grammes entre parenthèses).
    /// Renvoie nil si aucun poids en grammes n'est trouvé.
    func gramsIn(_ s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespaces)
        if t.hasSuffix(")"), let open = t.lastIndex(of: "(") {
            return gramsIn(String(t[t.index(after: open)..<t.index(before: t.endIndex)]))
        }
        guard t.hasSuffix("g") else { return nil }
        // Dernier mot avant le « g » (« Andros · 100 g » → « 100 ») : la
        // marque éventuelle devant ne gêne plus l'extraction.
        let before = t.dropLast().trimmingCharacters(in: .whitespaces)
        guard let last = before.split(separator: " ").last else { return nil }
        return Double(String(last).replacingOccurrences(of: ",", with: "."))
    }

    /// Détail d'une portion mise à l'échelle, préfixe marque conservé :
    /// « 150 g » × 1,5 → « 225 g », « Andros · 100 g » × 1,5 → « Andros · 150 g »,
    /// « 2 c. à soupe (27 g) » × 1,5 → « 3 c. à soupe (41 g) » (le nombre
    /// d'unités et les grammes sont mis à jour ensemble). Si le format n'est
    /// pas reconnu, le détail est renvoyé inchangé plutôt que cassé.
    func scaledDetail(_ detail: String, _ f: Double) -> String {
        guard f != 1, let g = gramsIn(detail) else { return detail }
        let newGrams = Int((g * f).rounded())
        // Sépare le préfixe marque éventuel (« Andros · … ») de la portion.
        var prefix = ""
        var portion = detail
        if let sep = detail.range(of: " · ", options: .backwards) {
            prefix = String(detail[..<sep.upperBound])
            portion = String(detail[sep.upperBound...])
        }
        if portion.hasSuffix(")"), let open = portion.lastIndex(of: "(") {
            // « 2 c. à soupe (27 g) » : quantité en tête + grammes entre parenthèses.
            let head = String(portion[..<open]).trimmingCharacters(in: .whitespaces)
            guard let first = head.split(separator: " ").first,
                  let qty = Double(String(first).replacingOccurrences(of: ",", with: ".")) else { return detail }
            let rest = String(head.dropFirst(first.count))
            return Units.portion == "oz" ? "\(prefix)\(formatQty(qty * f))\(rest) (\(Units.portionText(Double(newGrams))) · \(newGrams) g)" : "\(prefix)\(formatQty(qty * f))\(rest) (\(newGrams) g)"
        }
        return Units.portion == "oz" ? "\(prefix)\(Units.portionText(Double(newGrams))) (\(newGrams) g)" : "\(prefix)\(newGrams) g"
    }

    /// Normalisation pour la recherche : minuscules, sans accents, œ/æ dépliés.
    /// (« œuf » doit retrouver « Oeuf au plat » de la base CIQUAL.)
    func normSearch(_ s: String) -> String {
        normalizeFoodName(s).trimmingCharacters(in: .whitespaces)
    }

    /// Recherche dans la base générique embarquée, triée « aliment
    /// simple/cru d'abord » : exact en tête, puis score de simplicité
    /// (pénalités de préparation, bonus cru/nature — voir
    /// `simpleFoodScore`), puis rang de correspondance à frontière de
    /// mot (« poire » ne ramène plus « poireau »), ordre d'origine en
    /// dernier recours. Limite : 15 résultats. Tri d'affichage
    /// uniquement, les données ne sont pas touchées.
    /// Index de mots des lignes de la base embarquée, construit une
    /// fois (hors thread principal) et réutilisé par toutes les
    /// recherches ; reconstruit si la base change (pays, import).
    private static let rowWordsLock = NSLock()
    private static var cachedRowWords: [Set<String>] = []
    private static var cachedRowsIdentity = ""

    nonisolated static func rowWords(for rows: [OFFResult]) -> [Set<String>] {
        let identity = "\(rows.count)|\(rows.first?.name ?? "")|\(rows.last?.name ?? "")"
        rowWordsLock.lock()
        if identity == cachedRowsIdentity {
            let hit = cachedRowWords
            rowWordsLock.unlock(); return hit
        }
        rowWordsLock.unlock()
        let built = rows.map { Set(searchTokens($0.name)) }
        rowWordsLock.lock()
        cachedRowWords = built
        cachedRowsIdentity = identity
        rowWordsLock.unlock()
        return built
    }

    /// Mots de famille (texte de recherche des catégories) : la
    /// déduction de catégorie par ligne n'est nécessaire que si la
    /// requête contient un de ces mots (« yaourt », « skyr »…),
    /// sinon le nom seul décide et on ne déduit rien pour les
    /// 3 341 lignes.
    private static let familyQueryWords: Set<String> = [
        "boisson", "drink", "fruit", "fruits", "legume", "legumes",
        "vegetable", "legumineuse", "lentilles", "pois", "chiches",
        "haricots", "pates", "riz", "feculents", "farine", "cereales",
        "pain", "boulangerie", "viennoiserie", "patisserie", "gateau",
        "biscuit", "biscuits", "bonbon", "bonbons", "confiserie",
        "chocolat", "chips", "aperitif", "snack", "sale", "petit",
        "dejeuner", "muesli", "granola", "yaourt", "yogourt", "skyr",
        "fromage", "blanc", "compote", "produit", "laitier", "oeuf",
        "oeufs", "viande", "poisson", "mer", "charcuterie", "jambon",
        "saucisson", "plat", "prepare", "cuisine", "pizza", "quiche",
        "sandwich", "burger", "soupe", "veloute", "sauce", "condiment",
        "pate", "tartiner", "tartinable", "huile", "matiere", "grasse",
        "beurre", "confiture", "miel", "sucre", "noix", "graines",
        "secs", "glace", "sorbet", "dessert", "bebe", "pot", "proteine",
        "complement",
    ]

    /// Formes dérivées d'une marque (le biscuit, le cookie, le
    /// croissant au Nutella…) : reléguées quand on cherche la marque
    /// seule, jamais quand la forme est tapée dans la requête.
    private static let derivativeFormWords: Set<String> = [
        "biscuit", "biscuits", "cookie", "cookies", "croissant",
        "croissants", "crepe", "crepes", "gaufre", "gaufres", "glace",
        "glaces", "barre", "barres", "cereale", "cereales", "boisson",
        "gateau", "gateaux", "bonbon", "bonbons", "muffin", "muffins",
        "donut", "donuts", "beignet", "beignets", "cake",
    ]

    /// Descripteurs du produit phare d'une marque : ce qui peut
    /// suivre le nom cherché sans en faire une variante (« Nutella,
    /// Pâte à tartiner aux noisettes et au cacao », « Coca-Cola
    /// Original », « Monster Energy », « Milka Chocolat au lait »,
    /// « Activia Nature »). Tout autre mot en plus (« Peanut »,
    /// « Cherry », « Zéro », « Fraise ») est une variante, reléguée
    /// quand on cherche la marque ou la gamme seule.
    private static let flagshipDescriptorWords: Set<String> = [
        "pate", "tartiner", "tartinable", "spread", "spreads",
        "noisette", "noisettes", "cacao", "chocolat", "chocolate",
        "hazelnut", "cocoa", "original", "originale", "classique",
        "classic", "regular", "gout", "sabor", "taste", "energy",
        "energie", "drink", "cola", "nature", "natural", "plain",
        "lait", "milk", "pur", "pure",
    ]
    /// Descripteurs assez spécifiques pour identifier le produit
    /// phare même quand la marque affichée est la maison mère
    /// (« Nutella » marque Ferrero, la marque Nutella étant retirée
    /// de l'affichage quand elle égale le nom : le classique
    /// perdait le bonus marque que « Nutella Peanut » gardait,
    /// capture 18/12).
    private static let flagshipStrongWords: Set<String> = [
        "tartiner", "spread", "spreads", "energy", "energie",
        "original", "originale", "classique", "classic", "cola",
    ]

    nonisolated static func rankedCiqual(_ q: String,
                                         ctx: SearchContext) -> [OFFResult] {
        let nq = normalizeFoodName(q).trimmingCharacters(in: .whitespaces)
        guard !nq.isEmpty else { return [] }
        Ciqual.ensureLoaded()
        let rows = Ciqual.rows
        let queryTokens = searchTokens(q)
        let rowWords = rowWords(for: rows)
        var idf: [String: Double] = [:]
        for token in queryTokens {
            let df = rowWords.filter {
                $0.contains(token) || $0.contains(token + "s") || $0.contains(token + "x")
            }.count
            idf[token] = log((Double(rows.count) + 1) / (Double(df) + 1))
        }
        let needsCategory = !familyQueryWords.isDisjoint(with: queryTokens)
        var scored: [(Double, Int, OFFResult)] = []
        for (i, r) in rows.enumerated() {
            if i % 256 == 0, Task.isCancelled { return [] }
            let nameRank = foodNameRank(
                name: r.brand.isEmpty ? r.name : r.name + " " + r.brand,
                query: q)
            if nameRank > 2 {
                guard needsCategory else { continue }
                let categoryText = foodCategorySearchText(
                    name: r.name, brand: r.brand, categories: r.categories)
                guard foodNameRank(name: r.name + " " + categoryText,
                                   query: q) <= 2 else { continue }
            }
            var score = foodRelevanceScore(name: r.name, query: q)
                - personalBonus(name: r.name, brand: r.brand, ctx: ctx)
            for token in queryTokens
            where rowWords[i].contains(token) || rowWords[i].contains(token + "s")
                || rowWords[i].contains(token + "x") {
                score -= (idf[token] ?? 0) * 1.5
            }
            scored.append((score, i, r))
        }
        if Task.isCancelled { return [] }
        // Faute de frappe : seulement si la recherche normale ramène
        // presque rien (« bananne » ne doit pas rester sans résultat).
        if scored.count < 3 {
            let known = Set(scored.map { $0.1 })
            for (i, r) in rows.enumerated()
            where !known.contains(i) && foodNameTypoMatch(name: r.name, query: q) {
                if i % 256 == 0, Task.isCancelled { return [] }
                scored.append((foodRelevanceScore(name: r.name, query: q) + 15
                               - personalBonus(name: r.name, brand: r.brand, ctx: ctx), i, r))
            }
        }
        return Array(scored.sorted { ($0.0, $0.1) < ($1.0, $1.1) }
            .map { $0.2 }.prefix(25))
    }

    nonisolated static func mergedHits(_ q: String, ciqual: [OFFResult],
                                       off: [OFFResult],
                                       ctx: SearchContext) -> [OFFResult] {
        let all = FastFood.search(q) + ciqual + off
        let queryTokens = searchTokens(q)
        let queryWords = Set(queryTokens)
        // La requête est-elle une marque ou une gamme dans ces
        // résultats ? Marque affichée égale à la requête (« Nutella
        // Peanut » marque Nutella), ou gamme répétée sous la même
        // marque (« Activia Nature/Fraise » marque Danone, « Prince
        // goût chocolat/vanille » marque LU). Sans ce contexte, un
        // générique exact (« Pomme » Chiquita) ne devient pas un
        // produit phare de marque et le fruit générique reste premier.
        let queryIsBrand = all.contains {
            Set(searchTokens($0.brand)) == queryWords && !queryWords.isEmpty
        }
        var lineCounts: [String: Int] = [:]
        for r in all where !r.brand.isEmpty {
            if let head = searchTokens(r.name).first {
                lineCounts[head + "|" + normalizeFoodName(r.brand),
                           default: 0] += 1
            }
        }
        let queryIsLine = queryTokens.first.map { head in
            lineCounts.contains { $0.key.hasPrefix(head + "|") && $0.value >= 2 }
        } ?? false
        // Garde générique : si la base générique a un aliment simple
        // commençant par le mot cherché (« Yaourt nature », « Pomme,
        // crue »), la requête est un aliment générique, pas une
        // marque : l'extension marque/gamme ci-dessous ne doit pas
        // propulser les marques devant le générique (capture
        // yaourt 18/12). Nutella, Activia, Prince n'ont pas de
        // générique homonyme, l'extension s'applique.
        let queryIsGeneric = queryTokens.first.map { head in
            ciqual.contains { searchTokens($0.name).first == head }
        } ?? false
        var decorated: [(Double, Int, OFFResult)] = []
        for (offset, r) in all.enumerated() {
            if offset % 64 == 0, Task.isCancelled { return [] }
            let categoryText = foodCategorySearchText(name: r.name, brand: r.brand,
                                                      categories: r.categories)
            // Nom d'origine en alias : le nom affiché raccourci ne
            // doit pas faire perdre la correspondance (« solidaire »,
            // nom complet de l'emballage…).
            let combinedRank = foodNameRank(name: r.name + " " + r.brand + " " + categoryText + " " + r.searchAliases, query: q)
            // Faute de frappe (« choclat », « poullet ») : le repli
            // typo de rankedCiqual et les produits fuzzy de l'index
            // étaient tués ici par le filtre de rang (batterie
            // 18/12 : zéro résultat). Admis avec la même pénalité.
            let typoOnly = combinedRank > 3
                && (foodNameTypoMatch(name: r.name, query: q)
                    || foodNameTypoMatch(name: r.brand, query: q))
            guard combinedRank <= 3 || typoOnly else { continue }
            var score = foodRelevanceScore(name: r.name, query: q)
                + (typoOnly ? 15 : 0)
            // Faute de frappe : le mot corrigé en tête du nom
            // (« Poulet, viande crue » pour « poullet ») avant les
            // abats qui contiennent le mot en second.
            if typoOnly, let head = searchTokens(r.name).first,
               foodNameTypoMatch(name: head, query: q) {
                score -= 12
            }
            if foodNameRank(name: r.name + " " + r.brand, query: q) > 2,
               foodNameRank(name: categoryText, query: q) <= 2 {
                score += 6
            }
            score -= personalBonus(name: r.name, brand: r.brand, ctx: ctx)
            let brandWords = Set(searchTokens(r.brand))
            // Requête = la marque seule (« nutella », « red bull ») :
            // c'est le produit principal de la marque qui est cherché,
            // pas ses dérivés. Avant, tous les produits de la marque
            // avaient presque le même score et les biscuits/cookies
            // passaient devant la pâte à tartiner (capture build 111).
            // Un parfum dans le champ marque ne fait pas une
            // recherche de marque : « framboise » ne cherche pas la
            // marque « Tourtel Twist Framboise » (capture 18/12,
            // boisson aromatisée devant le fruit). La requête doit
            // couvrir la marque entière, ou être le mot de tête du
            // nom du produit (« coca » → Coca-Cola, « monster » →
            // Monster Energy).
            let nameHead = searchTokens(r.name).first
            // Le mot cherché doit aussi ouvrir la marque : « miel »
            // ne cherche pas la marque « Lune de Miel », qui
            // propulsait le miel d'acacia devant le miel générique
            // exact (batterie 18/12).
            let brandHead = searchTokens(r.brand).first
            let nameTokens = searchTokens(r.name)
            // Produit phare : nom = requête seule, ou requête en tête
            // suivie des seuls descripteurs du classique.
            let remainder = nameTokens.starts(with: queryTokens)
                ? Array(nameTokens.dropFirst(queryTokens.count)) : nil
            let flagship = nameTokens == queryTokens
                || (remainder.map {
                        Set($0).isSubset(of: Self.flagshipDescriptorWords)
                    } ?? false)
            let brandQueryExisting = !brandWords.isEmpty
                && (brandWords.isSubset(of: queryWords)
                    || queryWords.sorted().joined()
                        == brandWords.sorted().joined()
                    || (queryWords.isSubset(of: brandWords)
                        && nameHead.map { queryWords.contains($0) } == true
                        && brandHead.map { queryWords.contains($0) } == true))
            // Marque/gamme cherchée reconnue aussi quand la marque
            // affichée est la maison mère (Nutella/Ferrero) ou une
            // autre marque du groupe (Activia/Danone, Prince/LU) :
            // le nom commence par la requête et le contexte des
            // résultats confirme que c'est une marque ou une gamme,
            // ou le descripteur du classique est sans ambiguïté.
            let brandQuery = brandQueryExisting
                || (!queryIsGeneric && remainder != nil
                    && (queryIsBrand || queryIsLine
                        || (flagship && !Set(remainder ?? [])
                            .isDisjoint(with: Self.flagshipStrongWords))))
            if r.popularity > 0 {
                // Scans réels : petit bonus en général, différenciation
                // forte entre produits d'une même marque cherchée (le
                // produit principal est de loin le plus scanné).
                score -= brandQuery
                    ? min(13, log10(Double(r.popularity) + 1) * 2.2)
                    : min(4, log10(Double(r.popularity) + 1) * 0.8)
            }
            if brandQuery {
                // Variantes et formes dérivées reléguées quand la
                // requête ne les demande pas : parfum (« Nutella
                // Peanut », « Coca-Cola Cherry », « Activia
                // Fraise »), zéro/light, biscuit/cookie/croissant…
                // Le produit phare (nom = requête + descripteurs du
                // classique) n'est jamais pénalisé ; une variante
                // tapée (« nutella biscuits », « coca cherry »)
                // sort des mots en trop et n'est pas pénalisée.
                let nameWords = Set(nameTokens)
                if !flagship {
                    let packWords: Set<String> = ["x", "pack", "lot",
                        "format", "familial", "maxi", "piece", "portion",
                        "pot", "g", "kg", "ml", "cl", "l", "canette",
                        "bouteille", "plastic", "plastique", "pet"]
                    let extra = nameWords
                        .subtracting(queryWords)
                        .subtracting(brandWords)
                        .subtracting(Self.flagshipDescriptorWords)
                        .subtracting(packWords)
                        .filter { !$0.allSatisfy({ $0.isNumber }) }
                    if !extra.isEmpty {
                        score += extra.isDisjoint(
                            with: Self.derivativeFormWords) ? 10 : 12
                    }
                }
                // Produit principal à tartiner : le descripteur dans le
                // nom vaut plus que la seule catégorie.
                if !queryWords.contains("tartiner") {
                    if nameWords.contains("tartiner")
                        || nameWords.contains("spread")
                        || nameWords.contains("spreads") {
                        score -= 8
                    } else if categoryText.contains("tartiner")
                        || categoryText.contains("spread") {
                        score -= 4
                    }
                }
            }
            if combinedRank < foodNameRank(name: r.name, query: q) { score -= 6 }
            // Bonus marque seulement si la marque entière est
            // cherchée (même garde que brandQuery : le parfum
            // « framboise » dans « Tourtel Twist Framboise » ne
            // propulse plus la boisson devant le fruit).
            if brandQuery {
                score -= 12
            }
            // Requête générique d'un mot (« yaourt », « poulet »,
            // « pomme ») : aliment générique simple d'abord, puis
            // variantes, marques ensuite (capture 18/12 : « Yaourt »
            // ne montrait que des marques). Marque cherchée
            // (« nutella », « danone ») exemptée via brandQuery.
            // Marque non vide même si ses mots sont des liaisons
            // (« L'Or » → aucun token) : la pénalité s'applique.
            if queryWords.count == 1, !r.brand.isEmpty, !brandQuery {
                // Nom de marque exactement égal au mot cherché
                // (« Banane » Chiquita/Dole) : le bonus nom exact
                // écrasait le générique, pénalité renforcée pour
                // que « Banane, crue » reste première (batterie
                // 18/12), la marque suit juste derrière.
                score += Set(searchTokens(r.name)) == queryWords ? 18 : 8
            }
            // Requête précise multi-mots (« yaourt grec », « blanc
            // de poulet ») : le générique exact en tête de nom reste
            // mélangé aux marques exactes, pas derrière tout le bloc
            // de marques (façon Yazio).
            if queryWords.count >= 2, brandWords.isEmpty,
               foodNameRank(name: r.name, query: q) == 1 {
                score -= 2
            }
            // Fiche aux valeurs invraisemblables (Coca-Cola Cherry
            // 142 kcal/100 g, capture 18/12) : reléguée sous sa
            // jumelle plausible, que la déduplication garde ensuite
            // seule. Sans jumelle, elle reste trouvable, en bas.
            if FoodDB.implausibleValues(name: r.name, brand: r.brand,
                                        categories: r.categories,
                                        per100: r.per100) {
                score += 25
            }
            // Coche vérifiée : petit bonus de confiance, assez pour
            // départager deux fiches du même produit, trop faible
            // pour écraser le générique exact (lui aussi vérifié,
            // et la pénalité marque en requête générique reste).
            if r.isVerified { score -= 3 }
            decorated.append((score, offset, r))
        }
        let sorted = decorated.sorted { ($0.0, $0.1) < ($1.0, $1.1) }.map { $0.2 }
        return Array(FoodDB.deduplicated(sorted).prefix(40))
    }

    /// Grammes de la portion choisie (quantité × grammes par unité).
    var portionGrams: Double {
        guard let p = picked else { return 0 }
        return portionGrams(for: p)
    }

    /// Grammes pour une fiche donnée, indépendamment de `picked` :
    /// à la fermeture de l'accordéon, `picked` passe à nil et le
    /// même tap peut activer « Ajouter » ; les macros doivent
    /// venir de la fiche affichée, pas d'un état déjà refermé
    /// (sinon 0 kcal et alerte valeurs inconnues en faux positif).
    func portionGrams(for p: OFFResult) -> Double {
        if unit == .portion, let g = p.portionGrams, g > 0 {
            return qty * g
        }
        if let g = gramsPerUnit(unit, foodName: p.name, brand: p.brand,
                                categories: p.categories), g > 0 {
            return qty * g
        }
        // Portion sans poids connu (fiche incomplète, unité restée
        // d'un aliment précédent) : repli sur la portion logique
        // par défaut de la famille (lait 250 ml…), jamais 0 g donc
        // jamais 0 kcal pour une fiche aux valeurs connues
        // (capture 18/12 : lait 258 g au détail, 0 au journal).
        let d = foodDefaultPortion(name: p.name, brand: p.brand,
                                   categories: p.categories,
                                   portionGrams: p.portionGrams)
        return d.qty > 0 ? qty / d.qty * d.grams : d.grams
    }

    /// Macros de la portion choisie, calculées depuis les grammes.
    var portionMacros: Macros {
        guard let p = picked else { return Macros() }
        return portionMacros(for: p)
    }

    func portionMacros(for p: OFFResult) -> Macros {
        p.per100.scaled(portionGrams(for: p) / 100)
    }

    /// Détail de la portion pour une fiche donnée (marque devant),
    /// indépendant de `picked` pour la même raison que les macros.
    func detail(for p: OFFResult) -> String {
        let d = portionDetail(qty: qty, unit: unit, foodName: p.name,
                              portionGrams: p.portionGrams,
                              brand: p.brand, categories: p.categories)
        return p.brand.isEmpty ? d : "\(p.brand) · \(d)"
    }

    /// Quantité par défaut quand on choisit un nouvel aliment : 1 pièce
    /// pour les aliments qui se comptent (banane, œuf, pomme…), sinon 100 g.
    func resetQuantity() {
        if let p = picked {
            let d = foodDefaultPortion(name: p.name, brand: p.brand,
                                       categories: p.categories,
                                       portionGrams: p.portionGrams)
            qty = d.qty; unit = d.unit
        } else {
            qty = 100; unit = .gramme
        }
    }

    /// Quantité par défaut quand on change d'unité : 1 cuillère / tasse /
    /// pièce, 100 g ou ml. Convertir le poids donnait par exemple
    /// 22 c. à café pour 100 g d'huile, inutilisable.
    func defaultQuantity(for newUnit: PortionUnit) {
        switch newUnit {
        case .gramme, .millilitre: qty = 100
        case .cuillereCafe, .cuillereSoupe, .tasse, .verre, .canette, .bouteille, .portion, .unite: qty = 1
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                mealPicker
                actionTiles
                if mode == 1 { photoModeButtons } else { searchSection }
                statusRows
                // Fiche quantité en accordéon à l'emplacement de la
                // ligne touchée (voir hitRows) ; cette section ne sert
                // plus que de repli quand la fiche n'a pas de ligne
                // dans la liste. Le bouton + de chaque ligne reste
                // l'ajout rapide à la quantité par défaut.
                quantitySection
                // Perso et favoris correspondants, visibles aussi
                // pendant la recherche, avant les résultats des bases.
                if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    favoritesSection
                    customFoodsSection
                }
                // Résultats dynamiques juste sous la recherche, visibles
                // au-dessus du clavier.
                hitRows
                candidateRows
                addAllRow
                if text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    savedMealsSection
                    recipesSection
                    favoritesSection
                    customFoodsSection
                    recentsSection
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .navigationTitle(meal.title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(addedCount > 0 ? "Terminé (\(addedCount))" : "Fermer") { dismiss() }
                }
            }
            .onChange(of: photo) { _, item in analyzeItem(item) }
            .onChange(of: text) { _, v in
                guard mode == 0 else { return }
                let q = v.trimmingCharacters(in: .whitespacesAndNewlines)
                let isCJK = q.unicodeScalars.contains {
                    (0x3040...0x30FF).contains($0.value)
                        || (0x4E00...0x9FFF).contains($0.value)
                }
                guard q.count >= 3 || (isCJK && q.count >= 1) else {
                    searchTask?.cancel()
                    searchGeneration += 1
                    hits = []; err = ""; pickedRowID = nil; return
                }
                scheduleSearch(q, debounce: true, explicit: false)
            }
            .fullScreenCover(isPresented: $cam) { CameraView { analyze($0) }.ignoresSafeArea() }
            .fullScreenCover(isPresented: $scanning) { ScannerSheet { code in scanning = false; lookup(code) } }
            .sheet(isPresented: $showingCreateFood) { CustomFoodForm() }
            .confirmationDialog(
                "Envoyer cet aliment de façon anonyme ?",
                isPresented: Binding(
                    get: { customFoodToSend != nil },
                    set: { if !$0 { customFoodToSend = nil } }),
                titleVisibility: .visible) {
                Button("Envoyer de façon anonyme") {
                    if let food = customFoodToSend {
                        Task { @MainActor in
                            await correctionStore
                                .submitCustomFood(food)
                        }
                    }
                    customFoodToSend = nil
                }
                Button("Annuler", role: .cancel) {
                    customFoodToSend = nil
                }
            } message: {
                Text("Seuls le nom, la marque, la catégorie, la portion et les valeurs de cet aliment seront envoyés, sans compte ni identifiant. Nous le vérifierons avant de l'intégrer pour tout le monde.")
            }
            .sheet(item: $correctionTarget) { target in
                CorrectionFormView(
                    original: target.restoringPreCorrection(),
                    existing: correctionStore.correction(for: target),
                    onChange: refreshAfterCorrection)
            }
            .onAppear {
                // Une correction supprimée dans Réglages pendant
                // que cet écran vivait : fiches restaurées.
                hits = correctionStore.applying(to: hits)
                if let p = picked {
                    picked = correctionStore.applying(to: p)
                }
            }
            .alert("Valeurs inconnues", isPresented: $showZeroAlert) {
                Button("Ajouter quand même") {
                    if pendingBulkZero { doAddAll() }
                    else if let c = pendingZeroAdd { confirmAdd(c) }
                    pendingZeroAdd = nil
                }
                Button("Annuler", role: .cancel) {
                    pendingZeroAdd = nil; pendingBulkZero = false
                }
            } message: {
                Text("Cette fiche ne donne aucune valeur nutritionnelle : l'ajout compterait 0 kcal. Vérifiez la quantité ou choisissez une autre fiche.")
            }
            .alert("Vous êtes en période de jeûne", isPresented: $showFastingAlert) {
                Button("Ajouter quand même") {
                    if pendingBulk {
                        // Jeûne confirmé : le garde-fou valeurs
                        // inconnues s'applique encore si besoin.
                        pendingBulk = false
                        if remainingCands.contains(where: hasUnknownValues) {
                            pendingBulkZero = true; showZeroAlert = true
                        } else { doAddAll() }
                    } else if let c = pendingAdd { confirmAdd(c) }
                }
                Button("Annuler", role: .cancel) {
                    pendingAdd = nil; pendingBulk = false
                }
            } message: {
                if let resume = store.fasting.status()?.resumeTime {
                    Text("Reprise de la fenêtre de repas à \(frDate(resume, "HH:mm")). Ajouter quand même ?")
                } else {
                    Text("Ajouter quand même ?")
                }
            }
        }
        .keyboardDismissToolbar()
    }

    // MARK: - Sections extraites du body : le compilateur ne parvenait
    // plus à inférer le type de ce gros Form en un seul bloc
    // (« unable to type-check this expression in reasonable time »).
    // Comportement strictement identique, mêmes sections et même ordre.

    /// Sélecteur du repas (présélectionné par la section d'origine).
    @ViewBuilder private var mealPicker: some View {
        Picker("Repas", selection: $meal) {
            ForEach(Meal.allCases.filter { MealPlan.isActive($0, fasting: store.fasting) || $0 == meal }) { Text($0.shortTitle).tag($0) }
        }
        .pickerStyle(.segmented).listRowBackground(Color.clear)
    }

    /// Tuiles d'action façon Yazio : recherche, caméra, code-barres, texte IA.
    @ViewBuilder private var actionTiles: some View {
        HStack(spacing: 10) {
            actionTile("Recherche", icon: "magnifyingglass", selected: mode == 0) { mode = 0 }
            actionTile("Caméra", icon: "camera.fill", selected: mode == 1) { mode = 1 }
            actionTile("Code-barres", icon: "barcode.viewfinder", selected: false) { scanning = true }
                .disabled(!DataScannerViewController.isSupported)
            actionTile("Texte", icon: "text.bubble", selected: mode == 2) { mode = 2 }
        }
        .listRowBackground(Color.clear)
        .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
    }

    func actionTile(_ label: LocalizedStringKey, icon: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.inter(.title3))
                    .foregroundStyle(selected ? Palette.primary : .primary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.white,
                                in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(selected ? Palette.primary : Color.clear, lineWidth: 2)
                    }
                Text(label).font(.inter(.caption)).foregroundStyle(.primary)
            }
        }
        .buttonStyle(.plain)
    }

    /// Boutons photo quand le mode Photo est actif.
    @ViewBuilder private var photoModeButtons: some View {
        Button { cam = true } label: { Label("Prendre une photo du plat", systemImage: "camera.fill") }
        PhotosPicker(selection: $photo, matching: .images) { Label("Choisir dans la photothèque", systemImage: "photo") }
    }

    /// Question du champ de recherche, selon le repas (façon Yazio).
    var searchPlaceholder: String {
        if mode == 2 { return String(localized: "Ex. 2 œufs, 1 tranche de pain complet") }
        switch meal {
        case .breakfast: return String(localized: "Qu'avez-vous mangé ce matin ?")
        case .lunch: return String(localized: "Qu'avez-vous mangé ce midi ?")
        case .dinner: return String(localized: "Qu'avez-vous mangé ce soir ?")
        case .snack: return String(localized: "Qu'avez-vous mangé en collation ?")
        }
    }

    /// Champ de recherche + bouton Rechercher/Estimer.
    @ViewBuilder private var searchSection: some View {
        Section {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass").foregroundStyle(Palette.muted)
                TextField(searchPlaceholder, text: $text)
                    .font(.inter(.body))
                    .onSubmit(go)
                if !text.isEmpty {
                    Button { text = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Palette.muted) }.buttonStyle(.plain).accessibilityLabel("Effacer la recherche")
                }
            }
            Button(mode == 0 ? "Rechercher" : "Estimer", action: go).disabled(text.trimmingCharacters(in: .whitespaces).isEmpty)
        }
    }

    /// Indicateur de chargement et message d'erreur.
    @ViewBuilder private var statusRows: some View {
        if busy { HStack { ProgressView(); Text("Analyse… veuillez patienter, moins d'une minute en général.").foregroundStyle(Palette.muted) } }
        if !err.isEmpty { Text(err).foregroundStyle(.red) }
    }

    /// Sélecteur de quantité pour l'aliment choisi : unité (g, ml, cuillères,
    /// tasse, unité) + stepper adapté à l'unité. Les macros sont calculées
    /// depuis les grammes ; changer d'unité convertit la quantité (même poids).
    /// Affiché en accordéon sous la ligne touchée (résultats, favoris,
    /// aliments perso) ; cette section séparée ne sert que de repli
    /// quand la fiche n'a pas de ligne dans la liste.
    @ViewBuilder private var quantitySection: some View {
        if let p = picked, pickedRowID == nil {
            Section("Quantité") {
                quantityControls(p, showHeader: true)
            }
        }
    }

    /// Fiche dépliée sous une ligne : infos aliment, unité, quantité,
    /// macros et bouton d'ajout, à l'emplacement de la ligne.
    @ViewBuilder func expandedQuantity(rowID: String) -> some View {
        if pickedRowID == rowID, let p = picked {
            Divider()
            quantityControls(p, showHeader: false, rowID: rowID)
        }
    }

    /// Chevron d'accordéon d'une ligne (décoratif : c'est la ligne
    /// entière, nom compris, qui déplie/replie au toucher).
    func accordionChevron(rowID: String) -> some View {
        Image(systemName: "chevron.down")
            .font(.inter(.caption, .semibold))
            .foregroundStyle(Palette.muted)
            .rotationEffect(.degrees(pickedRowID == rowID ? 180 : 0))
            .accessibilityHidden(true)
    }

    /// Bascule accordéon d'un résultat : même ligne retouchée =
    /// repli, autre ligne = repli de l'ancienne, dépli de la nouvelle.
    func togglePick(rowID: String, result: OFFResult) {
        if pickedRowID == rowID, picked != nil {
            withAnimation(.easeInOut(duration: 0.25)) {
                picked = nil; pickedRowID = nil
            }
        } else {
            withAnimation(.easeInOut(duration: 0.25)) {
                picked = result; pickedRowID = rowID
            }
            resetQuantity()
        }
    }

    @ViewBuilder func quantityControls(_ p: OFFResult, showHeader: Bool,
                                       rowID: String? = nil) -> some View {
        if showHeader {
            let parts = splitName(p.name)
            HStack(spacing: 5) {
                Text(parts.short).font(.inter(.body))
                verifiedBadge(p)
                correctedBadge(p)
            }
            if let qualifier = parts.qualifier {
                Text(qualifier).font(.inter(.footnote)).foregroundStyle(Palette.muted)
            }
            if !p.brand.isEmpty {
                Text(p.brand).font(.inter(.footnote, .bold)).foregroundStyle(Palette.primary)
            }
        } else {
            Text("Quantité").font(.inter(.caption, .semibold)).foregroundStyle(Palette.muted)
        }
        FoodInfoView(per100: p.per100, info: p.info,
                     isDrink: isDrink(p.name, brand: p.brand, categories: p.categories))
        HStack {
            Text("Unité")
            Spacer()
            Menu {
                Picker("Unité", selection: Binding(get: { unit }, set: { newUnit in
                    defaultQuantity(for: newUnit)
                    unit = newUnit
                })) {
                    ForEach(availableUnits(for: p.name, portionGrams: p.portionGrams, brand: p.brand, categories: p.categories)) { u in
                        Text(unitDisplayLabel(u, foodName: p.name, brand: p.brand, categories: p.categories)).tag(u)
                    }
                }
            } label: {
                Label(unitDisplayLabel(unit, foodName: p.name, qty: qty, brand: p.brand, categories: p.categories), systemImage: "chevron.up.chevron.down")
            }
        }
        // Quantité modifiable au tap sur le nombre, ou au stepper.
        HStack(spacing: 8) {
            TextField("Quantité", value: $qty, format: .number)
                .keyboardType(.decimalPad)
                .font(.inter(.title3, .semibold))
                .frame(width: 90)
                .onSubmit { qty = min(max(qty, unit.range.lowerBound), unit.range.upperBound) }
            Text(unitDisplayLabel(unit, foodName: p.name, qty: qty, brand: p.brand, categories: p.categories)).foregroundStyle(Palette.muted)
            Spacer()
            Stepper("", value: $qty, in: unit.range, step: unit.step)
                .labelsHidden()
        }
        // Détail fiche dépliée : macros à une décimale comme sur
        // l'emballage (capture Skyr 19/12), listes en entiers.
        Text("\(Units.portion == "oz" ? "\(Units.portionText(portionGrams(for: p))) · \(Int(portionGrams(for: p).rounded())) g" : "\(Int(portionGrams(for: p).rounded())) g") · \(portionMacros(for: p).lineDetailed)")
            .font(.inter(.caption)).foregroundStyle(Palette.muted)
        // Zone tactile propre obligatoire : en-tête accordéon et
        // fiche dépliée partagent la même ligne de Form, et un
        // bouton au style par défaut y rend toute la ligne
        // tappable — un tap sur « Ajouter » déclenchait aussi
        // l'en-tête, qui refermait la fiche avant l'ajout, et le
        // garde ci-dessous bloquait alors l'ajout légitime
        // (capture Beurre 18/12 23h33 : menu réduit, rien au
        // journal). Même mécanisme, dans l'autre sens, que le
        // tap de fermeture qui déclenchait « Ajouter » à zéro
        // (Coca/lait). En .borderless, chaque bouton de la ligne
        // ne répond qu'à son propre tap.
        Button {
            // Fermeture de l'accordéon : le tap qui replie la fiche
            // ne doit pas ajouter (ni déclencher l'alerte valeurs
            // inconnues avec des macros retombées à zéro parce que
            // `picked` vient de passer à nil, captures Coca/lait
            // 18/12). L'ajout volontaire, fiche ouverte, passe.
            if let rowID, pickedRowID != rowID { return }
            let macros = portionMacros(for: p)
            add(Cand(name: p.name, detail: detail(for: p),
                     m: macros, source: p.source,
                     brand: p.brand, categories: p.categories,
                     portionGrams: p.portionGrams, info: p.info),
                known: macros)
        } label: {
            Text("Ajouter \(splitName(p.name).short)")
                .frame(maxWidth: .infinity, alignment: .leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.borderless)
        .foregroundStyle(Palette.primary)
        correctionRow(p, rowID: rowID)
    }

    /// Bas de fiche : « Suggérer une correction », ou l'état de
    /// ma correction si elle existe déjà (modification et
    /// suppression dans le formulaire). Bouton .borderless comme
    /// « Ajouter » : même ligne d'accordéon, tap propre.
    @ViewBuilder func correctionRow(_ p: OFFResult,
                                     rowID: String?) -> some View {
        if p.source != "Mes aliments" {
            if p.isUserCorrected,
               let c = correctionStore.correction(for: p) {
                Label(correctionStateText(c.sendState),
                      systemImage: "pencil.circle.fill")
                    .font(.inter(.footnote))
                    .foregroundStyle(Palette.primary)
                Button {
                    if let rowID, pickedRowID != rowID { return }
                    correctionTarget = p
                } label: {
                    Text("Modifier ma correction")
                        .font(.inter(.footnote, .semibold))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.muted)
            } else {
                Button {
                    if let rowID, pickedRowID != rowID { return }
                    correctionTarget = p
                } label: {
                    Label("Suggérer une correction",
                          systemImage: "pencil")
                        .font(.inter(.footnote))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                .foregroundStyle(Palette.muted)
            }
        }
    }

    func correctionStateText(_ state: CorrectionSendState) -> String {
        switch state {
        case .localOnly:
            return String(localized: "Valeurs corrigées par toi, appliquées sur ton téléphone")
        case .pending:
            return String(localized: "Valeurs corrigées par toi, envoi en attente")
        case .sent:
            return String(localized: "Valeurs corrigées par toi, envoyées pour vérification")
        case .rejected:
            return String(localized: "Valeurs corrigées par toi, envoi refusé")
        }
    }

    /// Bas de fiche d'un aliment personnalisé : état de l'envoi
    /// anonyme, ou bouton pour l'envoyer (aussi après un refus).
    /// Bouton .borderless comme « Ajouter » : tap propre dans
    /// l'accordéon, sans replier la fiche.
    @ViewBuilder func customFoodSubmissionRow(
        _ cf: CustomFood) -> some View {
        let submission = correctionStore.submission(
            forCustomFood: cf.id)
        if let submission, submission.sendState != .rejected {
            Label(customFoodSubmissionText(submission.sendState),
                  systemImage: "paperplane.circle.fill")
                .font(.inter(.footnote))
                .foregroundStyle(Palette.primary)
        } else {
            if submission != nil {
                Label(customFoodSubmissionText(.rejected),
                      systemImage: "paperplane.circle")
                    .font(.inter(.footnote))
                    .foregroundStyle(Palette.coral)
            }
            Button {
                if pickedRowID != "custom:\(cf.id)" { return }
                customFoodToSend = cf
            } label: {
                Label("Envoyer cet aliment de façon anonyme",
                      systemImage: "paperplane")
                    .font(.inter(.footnote))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .foregroundStyle(Palette.muted)
        }
    }

    func customFoodSubmissionText(
        _ state: CorrectionSendState) -> String {
        switch state {
        case .localOnly:
            return String(localized: "Aliment sur ton téléphone, non envoyé")
        case .pending:
            return String(localized: "Envoi anonyme en attente")
        case .sent:
            return String(localized: "Aliment envoyé de façon anonyme pour vérification")
        case .rejected:
            return String(localized: "Envoi refusé, aliment conservé sur ton téléphone")
        }
    }

    /// Bouton + d'ajout rapide, façon Yazio.
    func plusButton(action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: "plus.circle").font(.inter(.title3)).foregroundStyle(Palette.primary)
                .frame(minWidth: 44, minHeight: 44)
        }.buttonStyle(.plain).accessibilityLabel("Ajouter")
    }

    /// Repas types enregistrés (« Enregistrer ce repas » sur l'accueil) :
    /// visibles ici pour les réajouter en un tap, supprimables au swipe.
    @ViewBuilder private var savedMealsSection: some View {
        if mode == 0 && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !store.savedMeals.isEmpty {
            Section("Repas types") {
                ForEach(store.savedMeals) { meal in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(meal.name).font(.inter(.body, .medium))
                            Text(String(localized: "\(meal.items.count) aliment") + " · \(Units.energyText(meal.totalKcal))")
                                .font(.inter(.caption)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        plusButton {
                            store.addSavedMeal(meal, date: day, to: self.meal)
                            addedCount += meal.items.count
                        }
                    }
                }
                .onDelete { offsets in
                    let ids = offsets.map { store.savedMeals[$0].id }
                    ids.forEach { store.removeSavedMeal($0) }
                }
            }
        }
    }

    /// Mes recettes : ajout en un tap (1 portion) au repas en cours,
    /// ou création/import via le navigateur de recettes du web.
    @ViewBuilder private var recipesSection: some View {
        if mode == 0 && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            Section("Mes recettes") {
                ForEach(store.recipes.sorted { $0.created > $1.created }) { r in
                    HStack(spacing: 12) {
                        RecipeImage(data: r.imageData)
                            .frame(width: 48, height: 48).clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                        VStack(alignment: .leading) {
                            Text(r.title).font(.inter(.body, .medium)).lineLimit(2)
                            Text("\(Units.energyText(r.m.kcal)) · 1 \(String(localized: "portion"))").font(.inter(.caption)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Button { modifyingRecipe = r } label: {
                            Label("Modifier pour ce repas", systemImage: "pencil")
                                .font(.inter(.caption, .semibold)).frame(minHeight: 44)
                        }
                        .buttonStyle(.plain).foregroundStyle(Palette.primary)
                        .accessibilityLabel("Modifier pour ce repas")
                        plusButton {
                            store.addRecipe(recipe: r, date: day, meal: self.meal, portions: 1)
                            addedCount += 1
                        }
                    }
                }
                Button { browsingRecipes = true } label: {
                    HStack {
                        Image(systemName: "plus.circle").font(.inter(.title3)).foregroundStyle(Palette.primary)
                        Text("Créer ou importer une recette").foregroundStyle(Palette.primary)
                    }
                }
            }
            .sheet(isPresented: $browsingRecipes) { RecipeBrowserView() }
            .sheet(item: $modifyingRecipe) { r in
                if let occurrence = store.makeRecipeEntry(recipe: r, date: day, meal: self.meal, portions: 1).recipeOccurrence {
                    RecipeOccurrenceEditorView(occurrence: occurrence, variantStore: store) { updated in
                        store.addRecipeOccurrence(updated, date: day, meal: self.meal)
                        addedCount += 1
                    }
                }
            }
        }
    }

    /// Favoris (tous sans recherche, correspondants pendant) : toucher
    /// la ligne ouvre la quantité, le + ajoute la portion favorite.
    @ViewBuilder private var favoritesSection: some View {
        if mode == 0 && !favoriteMatches.isEmpty {
            Section("Favoris") {
                ForEach(favoriteMatches) { f in
                    VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Button { pickFavorite(f) } label: {
                            HStack(spacing: 8) {
                                VStack(alignment: .leading) {
                                    Text(favoriteName(f)).font(.inter(.body, .medium)).foregroundStyle(.primary)
                                    Text(f.detail).font(.inter(.caption)).foregroundStyle(Palette.muted)
                                }
                                Spacer()
                                accordionChevron(rowID: "fav:\(f.id)")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        Text(Units.energyText(favoriteMacros(f).kcal)).foregroundStyle(Palette.muted)
                        Button {
                            if pickedRowID == "fav:\(f.id)" { picked = nil; pickedRowID = nil }
                            store.removeFavorite(f.id)
                        } label: {
                            Image(systemName: "star.fill").foregroundStyle(Palette.amber).frame(minWidth: 44, minHeight: 44)
                        }.buttonStyle(.plain)
                        .accessibilityLabel(String(format: String(localized: "Retirer %@ des favoris"), f.name))
                        plusButton {
                            let m = favoriteMacros(f)
                            add(Cand(name: favoriteName(f), detail: f.detail, m: m, source: f.source, brand: f.brand ?? "", categories: mergedFoodCategories(f.categories ?? [], name: f.name, brand: f.brand ?? ""), portionGrams: f.portionGrams, info: f.info), known: m)
                        }
                    }
                    expandedQuantity(rowID: "fav:\(f.id)")
                    }
                }
            }
        }
    }

    /// Aliments personnalisés + création.
    @ViewBuilder private var customFoodsSection: some View {
        if mode == 0 && (text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || !customMatches.isEmpty) {
            Section("Mes aliments") {
                ForEach(customMatches) { cf in
                    VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Button {
                            togglePick(rowID: "custom:\(cf.id)",
                                       result: OFFResult(name: cf.name, brand: cf.brand ?? "",
                                               per100: cf.per100, source: "Mes aliments",
                                               portionGrams: cf.portionGrams,
                                               categories: mergedFoodCategories(cf.categories ?? [], name: cf.name, brand: cf.brand ?? "")))
                        } label: {
                            HStack(spacing: 8) {
                            VStack(alignment: .leading) {
                                Text(cf.name).font(.inter(.body)).foregroundStyle(.primary)
                                if let brand = cf.brand, !brand.isEmpty {
                                    Text(brand).font(.inter(.footnote, .bold)).foregroundStyle(Palette.primary)
                                }
                                Text(hitSubtitle(OFFResult(name: cf.name, brand: cf.brand ?? "",
                                                           per100: cf.per100, source: "Mes aliments",
                                                           portionGrams: cf.portionGrams,
                                                           categories: mergedFoodCategories(cf.categories ?? [], name: cf.name, brand: cf.brand ?? ""))))
                                    .font(.inter(.caption)).foregroundStyle(Palette.muted)
                            }
                            Spacer()
                            accordionChevron(rowID: "custom:\(cf.id)")
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.borderless)
                        starButton(name: cf.name, source: "Mes aliments",
                                   fav: FavFood(name: cf.name, detail: "100 g", m: cf.per100, source: "Mes aliments",
                                                brand: cf.brand,
                                                categories: mergedFoodCategories(cf.categories ?? [], name: cf.name, brand: cf.brand ?? ""),
                                                portionGrams: cf.portionGrams))
                        plusButton {
                            quickAdd(OFFResult(name: cf.name, brand: cf.brand ?? "", per100: cf.per100,
                                               source: "Mes aliments",
                                               portionGrams: cf.portionGrams,
                                               categories: mergedFoodCategories(cf.categories ?? [], name: cf.name, brand: cf.brand ?? "")))
                        }
                    }
                    expandedQuantity(rowID: "custom:\(cf.id)")
                    if pickedRowID == "custom:\(cf.id)" {
                        customFoodSubmissionRow(cf)
                    }
                    }
                }
                .onDelete { offsets in
                    for i in offsets {
                        if pickedRowID == "custom:\(customMatches[i].id)" {
                            picked = nil; pickedRowID = nil
                        }
                        correctionStore.removeCustomFoodSubmission(
                            customMatches[i].id)
                        store.removeCustomFood(customMatches[i].id)
                    }
                }
                if customMatches.isEmpty {
                    Text(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                         ? "Aucun aliment personnalisé pour l'instant."
                         : "Aucun aliment personnalisé ne correspond.")
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                }
                Button { showingCreateFood = true } label: { Label("Créer un aliment", systemImage: "plus.circle") }
            }
        }
    }

    /// Aliments fréquents (5 maximum, triés par fréquence puis récence) :
    /// portion habituelle, calories à droite, + pour ajouter directement.
    @ViewBuilder private var recentsSection: some View {
        if mode == 0 && text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !recents.isEmpty {
            Section("Fréquents") {
                ForEach(recents) { raw in
                    let c = correctedRecent(raw)
                    HStack {
                        VStack(alignment: .leading) {
                            Text(c.name).font(.inter(.body, .medium))
                            Text(c.detail).font(.inter(.caption)).foregroundStyle(Palette.muted)
                        }
                        Spacer()
                        Text(Units.energyText(c.m.kcal)).foregroundStyle(Palette.muted)
                        starButton(name: c.name, source: c.source,
                                   fav: FavFood(name: c.name, detail: c.detail, m: c.m, source: c.source,
                                                brand: c.brand.isEmpty ? nil : c.brand,
                                                categories: c.categories,
                                                portionGrams: c.portionGrams))
                        plusButton { add(c) }
                    }
                }
            }
        }
    }

    /// Résultats de recherche (CIQUAL / Open Food Facts). Toucher un
    /// produit déplie sa fiche quantité à son emplacement dans la
    /// liste (accordéon) ; toucher un autre produit replie celle-ci,
    /// retoucher le même la replie. Avant, la fiche s'ouvrait en
    /// section séparée tout en haut, loin de la ligne touchée.
    @ViewBuilder private var hitRows: some View {
        ForEach(hits) { h in
            VStack(alignment: .leading, spacing: 8) {
            HStack {
                Button { togglePick(rowID: "hit:\(h.id)", result: h) } label: {
                    let parts = splitName(h.name)
                    HStack(spacing: 8) {
                    VStack(alignment: .leading) {
                        HStack(spacing: 5) {
                            Text(parts.short).font(.inter(.body, .medium)).foregroundStyle(Palette.ink)
                            verifiedBadge(h)
                            correctedBadge(h)
                        }
                        if let qualifier = parts.qualifier {
                            Text(qualifier).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        }
                        if !h.brand.isEmpty {
                            Text(h.brand).font(.inter(.footnote, .bold)).foregroundStyle(Palette.primary)
                        }
                        Text(hitSubtitle(h)).font(.inter(.caption)).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    accordionChevron(rowID: "hit:\(h.id)")
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.borderless)
                starButton(name: h.name, source: h.source,
                           fav: favorite(for: h))
                plusButton { quickAdd(h) }
            }
            expandedQuantity(rowID: "hit:\(h.id)")
            }
        }
    }

    /// Favori créé depuis un résultat : portion logique par défaut
    /// de la famille (1 fruit, 1 pot, 1 canette…), marque, catégories
    /// et portion produit conservées pour rouvrir avec les mêmes unités.
    func favorite(for h: OFFResult) -> FavFood {
        let d = foodDefaultPortion(name: h.name, brand: h.brand,
                                   categories: h.categories,
                                   portionGrams: h.portionGrams)
        let detail = portionDetail(qty: d.qty, unit: d.unit, foodName: h.name,
                                   portionGrams: h.portionGrams,
                                   brand: h.brand, categories: h.categories)
        return FavFood(name: h.name,
                       detail: h.brand.isEmpty ? detail : "\(h.brand) · \(detail)",
                       m: h.per100.scaled(d.grams / 100), source: h.source,
                       brand: h.brand.isEmpty ? nil : h.brand,
                       categories: h.categories,
                       portionGrams: h.portionGrams, info: h.info)
    }

    /// Bouton « Tout ajouter » sous les résultats d'estimation
    /// (texte et photo) : total kcal des aliments restants,
    /// portions choisies comprises. Une fois tout ajouté,
    /// confirmation à la place du bouton.
    @ViewBuilder private var addAllRow: some View {
        if !cands.isEmpty {
            if remainingCands.isEmpty {
                Label("\(cands.count) aliments ajoutés",
                      systemImage: "checkmark.circle.fill")
                    .font(.inter(.body, .semibold))
                    .foregroundStyle(Palette.primary)
            } else if cands.count > 1 {
                Button {
                    addAll()
                } label: {
                    Text(String(format: String(localized: "Tout ajouter · %@"), Units.energyText(Double(remainingKcal))))
                        .font(.inter(.body, .semibold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
                .listRowBackground(Color.clear)
            }
        }
    }

    /// Candidats estimation avec sélecteur de portion.
    @ViewBuilder private var candidateRows: some View {
        ForEach(cands) { c in
            let factor = aiFactors[c.id] ?? 1
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(c.name).font(.inter(.body, .medium))
                        Text("\(scaledDetail(c.detail, factor)) · \(c.m.scaled(factor).line)").font(.inter(.caption)).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    if addedCandIDs.contains(c.id) {
                        Label("Ajouté", systemImage: "checkmark")
                            .font(.inter(.body, .semibold))
                            .foregroundStyle(Palette.primary)
                    } else {
                        Button("Ajouter") {
                            add(scaledCand(c), known: c.m.scaled(factor))
                        }.buttonStyle(.borderedProminent)
                    }
                }
                HStack(spacing: 6) {
                    Text("Portion").font(.inter(.caption)).foregroundStyle(Palette.muted)
                    Picker("", selection: Binding(get: { aiFactors[c.id] ?? 1 }, set: { aiFactors[c.id] = $0 })) {
                        Text("×0,5").tag(0.5); Text("×1").tag(1.0); Text("×1,5").tag(1.5); Text("×2").tag(2.0)
                    }
                    .pickerStyle(.segmented)
                }
            }
        }
    }
}

/// Feuille de création d'un aliment personnalisé (valeurs pour 100 g).
struct CustomFoodForm: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var correctionStore = CorrectionStore.shared
    @State private var name = ""
    @State private var brand = ""
    @State private var categoryTag = ""
    @State private var portion = ""
    @State private var kcal = ""
    @State private var p = ""
    @State private var l = ""
    @State private var g = ""
    /// Envoi anonyme optionnel, désactivé la première fois,
    /// dernier choix reproposé visible comme pour les
    /// corrections. Rien ne part sans activation explicite.
    @State private var sendAnonymous = false
    @State private var saving = false
    @State private var savedState: CorrectionSendState?
    var valid: Bool {
        let k = Double(kcal.replacingOccurrences(of: ",", with: ".")) ?? 0
        return !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && k.isFinite && k > 0 && k < 10000
            && [p, l, g].allSatisfy { s in
                let v = Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0
                return v.isFinite && v >= 0 && v < 1000
            }
    }
    func num(_ s: String) -> Double {
        let v = Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0
        return v.isFinite ? min(max(v, 0), 10000) : 0
    }
    /// Aliment tel qu'il sera enregistré (et, si l'envoi est
    /// activé, tel qu'il sera transmis : rien d'autre).
    var candidate: CustomFood {
        let cleanName = name.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let cleanBrand = brand.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let portionGrams = num(portion)
        return CustomFood(
            name: cleanName,
            per100: Macros(kcal: num(kcal), p: num(p),
                           l: num(l), g: num(g)),
            brand: cleanBrand.isEmpty ? nil : cleanBrand,
            categories: mergedFoodCategories(
                categoryTag.isEmpty ? [] : [categoryTag],
                name: cleanName, brand: cleanBrand),
            portionGrams: portionGrams > 0 ? portionGrams : nil)
    }
    var canSend: Bool {
        CorrectionStore.canSubmitCustomFood(candidate)
    }
    var body: some View {
        NavigationStack {
            Form {
                if let savedState {
                    confirmationSection(savedState)
                } else {
                Section("Aliment") {
                    TextField("Nom (ex. sauce maison)", text: $name)
                    TextField("Marque (optionnel)", text: $brand)
                    Picker("Type d'aliment", selection: $categoryTag) {
                        ForEach(customFoodCategoryOptions, id: \.tag) { option in
                            Text(LocalizedStringKey(option.label)).tag(option.tag)
                        }
                    }
                    TextField("Portion habituelle en grammes (optionnel)", text: $portion)
                        .keyboardType(.decimalPad)
                }
                Section("Valeurs pour 100 g") {
                    TextField("Calories (kcal)", text: $kcal).keyboardType(.decimalPad)
                    TextField("Protéines (g)", text: $p).keyboardType(.decimalPad)
                    TextField("Lipides (g)", text: $l).keyboardType(.decimalPad)
                    TextField("Glucides (g)", text: $g).keyboardType(.decimalPad)
                }
                Section {
                    Toggle("Envoyer aussi cet aliment de façon anonyme",
                           isOn: $sendAnonymous)
                    Text("Si tu l'envoies, nous le vérifierons avant de l'intégrer pour tout le monde. L'envoi ne contient que cet aliment et ses valeurs : aucun compte, aucun identifiant, rien qui permette de te reconnaître.")
                        .font(.inter(.footnote))
                        .foregroundStyle(Palette.muted)
                    if sendAnonymous && valid && !canSend {
                        Text("Ces valeurs ne peuvent pas être envoyées telles quelles (calories et macros pour 100 g à vérifier) : l'aliment restera sur ton téléphone.")
                            .font(.inter(.footnote))
                            .foregroundStyle(Palette.coral)
                    }
                }
                }
            }
            .navigationTitle("Nouvel aliment").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(savedState == nil
                           ? LocalizedStringKey("Annuler")
                           : LocalizedStringKey("Terminé")) {
                        dismiss()
                    }
                }
                if savedState == nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Enregistrer") { save() }
                            .disabled(!valid || saving)
                    }
                }
            }
            .onAppear {
                sendAnonymous = UserDefaults.standard.bool(
                    forKey: CorrectionStore.sendChoiceKey)
            }
        }
    }

    @ViewBuilder private func confirmationSection(
        _ state: CorrectionSendState) -> some View {
        Section {
            Label("Merci, ton aliment est enregistré sur ton téléphone.",
                  systemImage: "checkmark.circle.fill")
                .foregroundStyle(Palette.primary)
            switch state {
            case .sent:
                Text("Il a été envoyé de façon anonyme pour vérification. S'il est validé, il profitera à tout le monde.")
                    .font(.inter(.footnote))
                    .foregroundStyle(Palette.muted)
            case .pending:
                Text("L'envoi anonyme est en attente : il partira tout seul dès que la connexion le permettra. Ton aliment est déjà utilisable ici.")
                    .font(.inter(.footnote))
                    .foregroundStyle(Palette.muted)
            case .localOnly, .rejected:
                Text("L'envoi n'a pas été accepté, mais ton aliment reste enregistré sur ton téléphone.")
                    .font(.inter(.footnote))
                    .foregroundStyle(Palette.muted)
            }
            Button("Terminé") { dismiss() }
        }
    }

    private func save() {
        saving = true
        UserDefaults.standard.set(
            sendAnonymous, forKey: CorrectionStore.sendChoiceKey)
        let food = candidate
        store.addCustomFood(food)
        guard sendAnonymous else {
            saving = false
            dismiss()
            return
        }
        Task { @MainActor in
            savedState = await correctionStore
                .submitCustomFood(food)
            saving = false
        }
    }
}

