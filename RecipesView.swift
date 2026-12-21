import SwiftUI
import PhotosUI

struct RecipeImage: View {
    let data: Data?
    var body: some View {
        if let d = data, let i = UIImage(data: d) {
            Image(uiImage: i).resizable().scaledToFill()
        } else {
            LinearGradient(colors: [Palette.primary.opacity(0.35), Palette.teal.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                .overlay { Image(systemName: "fork.knife").font(.inter(.largeTitle)).foregroundStyle(.white.opacity(0.85)) }
        }
    }
}

struct RecipeCard: View {
    let r: Recipe
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // scaledToFill déborde du cadre de 120 pt : sans contentShape,
            // ce débordement reste tappable et la carte du dessous captait
            // les taps sur le bas du texte de la carte du dessus.
            RecipeImage(data: r.imageData).frame(maxWidth: .infinity).frame(height: 120)
                .clipped().contentShape(Rectangle())
            VStack(alignment: .leading, spacing: 4) {
                Text(r.title).font(.inter(.subheadline, .bold)).foregroundStyle(Palette.ink)
                    .lineLimit(2, reservesSpace: true).multilineTextAlignment(.leading)
                HStack {
                    Text(String(format: String(localized: "%@ · %lld pers."), Units.energyText(r.m.kcal), r.servings)).font(.inter(.caption).monospacedDigit()).foregroundStyle(Palette.muted)
                    Spacer()
                    if r.isFavorite == true { Image(systemName: "heart.fill").font(.inter(.caption)).foregroundStyle(Palette.coral) }
                }
            }.padding(12).frame(maxWidth: .infinity, alignment: .leading)
        }
        // Toute la cellule de la grille, et rien que la cellule :
        // zone tactile = la carte arrondie affichée, fond et
        // rembourrages compris, sans débordement sur les voisines.
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
    }
}

/// Catégorie de recette déduite du titre : l'import classait
/// tout en « Plats » (capture 18/12 : sablés de Noël en plats
/// au lieu de desserts). Sert à l'import et, pour les recettes
/// déjà enregistrées en « Plats » par défaut, au classement
/// affiché sans toucher aux données. Un titre salé explicite
/// (tarte salée, cake au jambon, quiche, pizza) reste un plat.
func inferredRecipeCategory(title: String) -> String {
    let words = Set(searchTokens(title))
    func has(_ list: [String]) -> Bool { !words.isDisjoint(with: list) }
    let savory = has(["sale", "salee", "sales", "salees", "jambon",
        "fromage", "chevre", "thon", "saumon", "poulet", "lardons",
        "quiche", "pizza", "tourte", "feuillete", "empanada",
        "canard", "foie", "champignons", "poireaux", "legumes"])
    if has(["salade", "salades"]) && has(["fruit", "fruits"]) {
        return "Desserts"
    }
    if has(["salade", "salades", "taboule", "coleslaw", "poke"]) {
        return "Salades"
    }
    // Desserts nommés sans ambiguïté, plus les locutions
    // (riz au lait, pain d'épices, crème brûlée, Paris-Brest,
    // panna cotta) : les mots seuls riz/pain/crème ne suffisent
    // pas (« crème de champignons » reste un plat).
    let dessertPhrase = (words.contains("riz") && words.contains("lait"))
        || (words.contains("pain") && words.contains("epices"))
        || (words.contains("creme") && words.contains("brulee"))
        || (words.contains("paris") && words.contains("brest"))
        || (words.contains("panna") && words.contains("cotta"))
    if !savory && (dessertPhrase || has(["sable", "sables",
            "biscuit", "biscuits", "cookie", "cookies", "gateau",
            "gateaux", "brownie", "brownies", "mousse", "tiramisu",
            "crumble", "flan", "glace", "glaces", "sorbet",
            "sorbets", "buche", "madeleine", "madeleines",
            "financier", "financiers", "macaron", "macarons",
            "meringue", "meringues", "eclair", "eclairs",
            "millefeuille", "clafoutis", "charlotte", "cheesecake",
            "pavlova", "speculoos", "bredele", "bredeles",
            "gingerbread", "cupcake", "cupcakes", "muffin",
            "muffins", "donut", "donuts", "beignet", "beignets",
            "churros", "gaufre", "gaufres", "crepe", "crepes",
            "dessert", "desserts"])) {
        return "Desserts"
    }
    if has(["tarte", "tartes", "tartelette", "tartelettes"])
        && !savory
        && has(["pomme", "pommes", "citron", "fraise", "fraises",
                "framboise", "chocolat", "poire", "abricot",
                "myrtille", "sucre", "amande", "noix", "pecan",
                "bourdaloue", "tatin"]) {
        return "Desserts"
    }
    if has(["barre", "barres", "energy", "balls", "houmous",
            "hummus", "crackers", "cracker", "chips", "dip",
            "tartinade", "rillettes", "tapenade", "guacamole",
            "salsa", "popcorn", "trail", "snack", "snacks",
            "aperitif", "apero", "verrines", "verrine",
            "brochettes", "samoussas", "nems", "falafels",
            "falafel", "accras"]) {
        return "Snacks"
    }
    if has(["porridge", "overnight", "oats", "granola", "muesli",
            "brunch", "breakfast", "pancake", "pancakes"])
        || (words.contains("petit") && words.contains("dejeuner")) {
        return "Petit déjeuner"
    }
    return "Plats"
}

/// Catégorie affichée d'une recette : celle choisie, sauf le
/// « Plats » par défaut des anciens imports quand le titre dit
/// clairement dessert, snack, salade ou petit déjeuner.
func effectiveRecipeCategory(_ recipe: Recipe) -> String {
    let stored = recipe.category ?? "Plats"
    guard stored == "Plats" else { return stored }
    return inferredRecipeCategory(title: recipe.title)
}

struct RecipesView: View {
    @Environment(Store.self) var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var filter = 0
    @State private var category = "Toutes"
    @State private var kcalRange = "Toutes calories"
    static let kcalRanges: [(label: String, range: ClosedRange<Double>)] = [
        ("Toutes calories", 0...100000), ("< 200 kcal", 0...200), ("200-300 kcal", 200...300),
        ("300-400 kcal", 300...400), ("400-500 kcal", 400...500), ("500 kcal et +", 500...100000),
    ]
    func kcalRangeLabel(_ r: (label: String, range: ClosedRange<Double>)) -> String {
        guard Units.energy == "kJ" else {
            return NSLocalizedString(r.label, comment: "")
        }
        if r.range.upperBound >= 100000 && r.range.lowerBound == 0 {
            return String(localized: "Toutes calories")
        }
        if r.range.lowerBound == 0 {
            return "< \(Units.energyText(r.range.upperBound))"
        }
        if r.range.upperBound >= 100000 {
            return String(format: String(localized: "%@ et +"), Units.energyText(r.range.lowerBound))
        }
        return "\(Int(Units.energyValue(r.range.lowerBound).rounded()))-\(Units.energyText(r.range.upperBound))"
    }
    @State private var q = ""
    @State private var importing = false
    @State private var showPaywall = false
    /// Gratuit : 10 recettes. Au-delà, ajout = Premium ; lecture et
    /// cuisine des recettes existantes toujours libres.
    var atFreeLimit: Bool {
        !PremiumAccess.effective && store.recipes.count >= 10
    }
    @State private var browsingWeb = false
    static let categories = ["Toutes", "Petit déjeuner", "Plats", "Salades", "Snacks", "Desserts"]
    var shown: [Recipe] {
        store.recipes.filter {
            (filter == 0 || (filter == 1 && $0.isFavorite == true) || (filter == 2 && $0.cooked > 0))
                && (category == "Toutes" || effectiveRecipeCategory($0) == category)
                && (Self.kcalRanges.first { $0.label == kcalRange }?.range.contains($0.m.kcal) ?? true)
                && (q.isEmpty || $0.title.localizedCaseInsensitiveContains(q))
        }
        .sorted { filter == 2 ? ($0.lastCooked ?? .distantPast) > ($1.lastCooked ?? .distantPast) : $0.created > $1.created }
    }
    var body: some View {
        NavigationStack {
            ScrollView {
                Picker("", selection: $filter) { Text("Toutes").tag(0); Text("Favorites").tag(1); Text("Déjà cuisinées").tag(2) }
                    .pickerStyle(.segmented).padding(.horizontal)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Self.categories, id: \.self) { c in
                            Button { category = c } label: { Text(LocalizedStringKey(c)) }
                                .font(.inter(.subheadline, .medium))
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .frame(minHeight: 44)
                                .background(category == c ? Palette.primary.opacity(0.28) : Color.white, in: Capsule())
                                .foregroundStyle(Palette.ink)
                                .accessibilityAddTraits(category == c ? [.isSelected] : [])
                        }
                    }.padding(.horizontal)
                }
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(Self.kcalRanges, id: \.label) { r in
                            Button { kcalRange = r.label } label: { Text(kcalRangeLabel(r)) }
                                .font(.inter(.subheadline, .medium))
                                .padding(.horizontal, 14).padding(.vertical, 7)
                                .frame(minHeight: 44)
                                .background(kcalRange == r.label ? Palette.amber.opacity(0.35) : Color.white, in: Capsule())
                                .foregroundStyle(Palette.ink)
                                .accessibilityAddTraits(kcalRange == r.label ? [.isSelected] : [])
                        }
                    }.padding(.horizontal)
                }
                // Carte entièrement tappable : fond plein + contentShape sur
                // toute la surface + onTapGesture (le Button ne répondait
                // qu'à droite chez l'utilisateur).
                HStack(spacing: 12) {
                    Image(systemName: "safari.fill").font(.inter(.title3)).foregroundStyle(Palette.primary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Recettes du web").font(.inter(.headline)).foregroundStyle(Palette.ink)
                        Text("Les meilleurs sites de recettes, import en un tap")
                            .font(.inter(.caption)).foregroundStyle(Palette.muted)
                    }
                    Spacer()
                    Image(systemName: "chevron.right").foregroundStyle(Palette.muted)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                .onTapGesture { if atFreeLimit { showPaywall = true } else { browsingWeb = true } }
                .padding(.horizontal)
                if shown.isEmpty {
                    ContentUnavailableView("Aucune recette", systemImage: "book.closed", description: Text("Importez un lien, une photo de livre ou demandez une idée avec votre frigo."))
                        .padding(.top, 60)
                }
                LazyVGrid(columns: [GridItem(.adaptive(minimum: dynamicTypeSize.isAccessibilitySize ? 240 : 160), spacing: 14)], spacing: 14) {
                    ForEach(shown) { r in
                        NavigationLink(value: r.id) { RecipeCard(r: r) }.buttonStyle(.plain)
                            .contextMenu { Button("Supprimer", systemImage: "trash", role: .destructive) { store.drop(r.id) } }
                    }
                }.padding()
            }
            .scrollDismissesKeyboard(.interactively)
            .keyboardDismissToolbar()
            .background(Palette.cream)
            .navigationTitle("Recettes").navigationBarTitleDisplayMode(.large).searchable(text: $q, prompt: "Rechercher une recette")
            .navigationDestination(for: UUID.self) { RecipeDetail(id: $0) }
            .fullScreenCover(isPresented: $browsingWeb) { RecipeBrowserView() }
            .toolbar { Button { if atFreeLimit { showPaywall = true } else { importing = true } } label: { Image(systemName: "plus") }.accessibilityLabel("Ajouter une recette") }
            .sheet(isPresented: $showPaywall) { NavigationStack { PaywallView() } }
            .sheet(isPresented: $importing) { ImportView() }
        }
    }
}

struct RecipeDetail: View {
    let id: UUID
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var renaming = false
    @State private var deleting = false
    @State private var name = ""
    @State private var cooking = false
    @State private var servingsShown: Int?
    @State private var shoppingMessage: String?
    @State private var sendingShopping = false
    @State private var editing = false
    @State private var showShopping = false

    var body: some View {
        if let r = store.recipes.first(where: { $0.id == id }) { content(r) } else { Color.clear.onAppear { dismiss() } }
    }
    func durationLabel(_ min: Int) -> String {
        min >= 60 ? "\(min / 60) h\(min % 60 > 0 ? " \(min % 60) min" : "")" : "\(min) min"
    }
    func chip(_ v: String, _ l: String, _ c: Color) -> some View {
        VStack(spacing: 2) { Text(v).font(.inter(.headline).monospacedDigit()); Text(l).font(.inter(.caption2)).foregroundStyle(Palette.muted) }
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(c.opacity(0.14), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
    func block<C: View>(_ t: String, @ViewBuilder _ c: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 10) { Text(t).font(.inter(.title3, .bold)); c() }
            .frame(maxWidth: .infinity, alignment: .leading).padding(18)
            .card(22)
    }
    func content(_ r: Recipe) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Color.clear.frame(height: 240)
                    .overlay { RecipeImage(data: r.imageData) }
                    .clipped()
                    .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
                Text(r.title).font(.inter(.largeTitle, .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                HStack(spacing: 10) {
                    chip("\(Int(Units.energyValue(r.m.kcal).rounded()))", Units.energy, Palette.primary); chip("\(Int(r.m.p)) g", String(localized: "protéines"), Palette.coral)
                    chip("\(Int(r.m.l)) g", String(localized: "lipides"), Palette.amber); chip("\(Int(r.m.g)) g", String(localized: "glucides"), Palette.teal)
                }
                Text(String(localized: "Valeurs par portion · \(r.servings) portion")).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                if (r.prepMinutes ?? 0) > 0 || (r.cookMinutes ?? 0) > 0 {
                    HStack(spacing: 16) {
                        if let p = r.prepMinutes, p > 0 { Label("Préparation \(durationLabel(p))", systemImage: "timer") }
                        if let c = r.cookMinutes, c > 0 { Label("Cuisson \(durationLabel(c))", systemImage: "flame") }
                    }.font(.inter(.subheadline, .medium))
                }
                block("Ingrédients") {
                    Stepper(value: Binding(get: { servingsShown ?? r.servings },
                                           set: { servingsShown = $0 }), in: 1...20) {
                        Text(String(localized: "Pour \(servingsShown ?? r.servings) personne"))
                            .font(.inter(.subheadline, .medium))
                    }
                    ForEach(r.ingredients, id: \.self) { Text("• \(scaledIngredient($0, from: r.servings, to: servingsShown ?? r.servings))") }
                }
                block("Préparation") {
                    ForEach(Array(r.steps.enumerated()), id: \.offset) { i, s in
                        HStack(alignment: .top, spacing: 12) {
                            Text("\(i + 1)").font(.inter(.footnote, .bold)).frame(width: 24, height: 24).background(Palette.primary.opacity(0.2), in: Circle())
                            Text(s)
                        }
                    }
                }
                Button { showShopping = true } label: {
                    Label("Courses", systemImage: "basket.fill").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).controlSize(.large)
                .sheet(isPresented: $showShopping) {
                    RecipeShoppingSheet(recipe: r, servings: servingsShown ?? r.servings)
                }
                .alert("Liste de courses", isPresented: Binding(
                    get: { shoppingMessage != nil }, set: { if !$0 { shoppingMessage = nil } })) {
                    Button("OK", role: .cancel) {}
                } message: { Text(shoppingMessage ?? "") }
                Button { cooking = true } label: {
                    Label("Cuisiner", systemImage: "chef.hat").frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent).controlSize(.large)
                .fullScreenCover(isPresented: $cooking) { CookingModeView(recipe: r) }
                Menu {
                    ForEach(Meal.allCases) { m in
                        Menu(m.title) {
                            ForEach([0.5, 1.0, 1.5, 2.0], id: \.self) { n in
                                Button(n == 1 ? "1 portion" : "\(portionLabel(n)) portions") {
                                    store.add(Entry(date: Date(), meal: m, name: r.title,
                                                    detail: n == 1 ? "1 portion" : "\(portionLabel(n)) portions",
                                                    m: r.m.scaled(n), source: "Recette",
                                                    categories: [r.category == "Desserts"
                                                                 ? "assiette:dessert"
                                                                 : "assiette:preparedMeal"]))
                                }
                            }
                        }
                    }
                } label: { Label("Ajouter au journal", systemImage: "plus.circle.fill").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                if let u = r.url, let link = URL(string: u) { Link("Voir la source", destination: link).font(.inter(.footnote)) }
            }.padding().frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .keyboardDismissToolbar()
        .background(Palette.cream).navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    var x = r; x.isFavorite = !(x.isFavorite ?? false); store.put(x)
                } label: {
                    Image(systemName: r.isFavorite == true ? "heart.fill" : "heart")
                        .foregroundStyle(r.isFavorite == true ? Palette.coral : Palette.ink)
                }
                .accessibilityLabel(r.isFavorite == true ? String(localized: "Retirer des favoris") : String(localized: "Ajouter aux favoris"))
            }
            ToolbarItem(placement: .topBarTrailing) {
            Menu {
                Button("Modifier", systemImage: "pencil") { editing = true }
                Button("Supprimer", systemImage: "trash", role: .destructive) { deleting = true }
            } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Options de la recette")
            }
        }
        .sheet(isPresented: $editing) { RecipeEditorView(recipe: r) }
        .alert("Renommer", isPresented: $renaming) {
            TextField("Nom", text: $name)
            Button("OK") { var x = r; x.title = name; store.put(x) }
            Button("Annuler", role: .cancel) {}
        }
        .confirmationDialog("Supprimer cette recette ?", isPresented: $deleting, titleVisibility: .visible) {
            Button("Supprimer", role: .destructive) { store.drop(id) }
        }
    }
}


/// Liste de courses d'une recette : portions ajustables, ingrédients
/// cochables (coché = à acheter), envoi des cochés vers Rappels.
struct RecipeShoppingSheet: View {
    let recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @State private var servings: Int
    @State private var excluded: Set<Int> = []
    @State private var sending = false
    @State private var message: String?

    init(recipe: Recipe, servings: Int) {
        self.recipe = recipe
        _servings = State(initialValue: max(1, servings))
    }

    var lines: [String] {
        recipe.ingredients.enumerated().compactMap { i, ing in
            excluded.contains(i) ? nil : scaledIngredient(ing, from: recipe.servings, to: servings)
        }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Stepper(value: $servings, in: 1...50) {
                        Text(String(localized: "Pour \(servings) personne"))
                    }
                } footer: {
                    Text("Décochez ce que vous avez déjà : seuls les ingrédients cochés partent dans Rappels.")
                }
                Section("Ingrédients") {
                    ForEach(Array(recipe.ingredients.enumerated()), id: \.offset) { i, ing in
                        Button {
                            if excluded.contains(i) { excluded.remove(i) } else { excluded.insert(i) }
                        } label: {
                            HStack {
                                Image(systemName: excluded.contains(i) ? "circle" : "checkmark.circle.fill")
                                    .foregroundStyle(excluded.contains(i) ? Palette.muted : Palette.primary)
                                Text(scaledIngredient(ing, from: recipe.servings, to: servings))
                                    .strikethrough(excluded.contains(i))
                                    .foregroundStyle(excluded.contains(i) ? Palette.muted : .primary)
                            }
                        }.buttonStyle(.plain)
                    }
                }
                Section {
                    Button {
                        sending = true
                        Task {
                            message = await ShoppingList.sendToReminders(lines: lines)
                            sending = false
                        }
                    } label: {
                        HStack {
                            if sending { ProgressView() }
                            Label("Envoyer dans Rappels (\(lines.count))", systemImage: "list.bullet")
                        }
                    }.disabled(sending || lines.isEmpty)
                }
            }
            .navigationTitle("Courses — \(recipe.title)")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } }
            }
            .alert("Liste de courses", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK", role: .cancel) { dismiss() }
            } message: { Text(message ?? "") }
        }
    }
}

/// Estimation locale des macros d'une ligne d'ingrédient en texte libre
/// (« 350 g de riz », « 6 œufs », « 2 c. à soupe d'huile d'olive »),
/// à partir de la base alimentaire embarquée. Sert à recalculer les
/// macros d'une recette quand un ingrédient est ajouté, retiré ou
/// modifié : on applique le delta estimé au total existant, donc les
/// ingrédients inchangés gardent leurs valeurs d'origine.
enum RecipeIngredientMacros {
    private static let stopWords: Set<String> = ["de", "du", "des", "d", "a", "au", "aux", "en", "et",
        "le", "la", "les", "un", "une", "pour", "avec", "sans", "hache", "hachee", "rape", "rapee",
        "emince", "emincee", "coupe", "coupee", "concassee", "concassees", "gros", "petit", "petite",
        "grand", "grande", "environ", "bio"]
    private static let penalties = ["plantain", "chevre", "brebis", "jument", "sauvage", "pilon",
        "grisons", "orge", "avoine", "allongee", "cerise", "cuit", "cuite", "conserve", "appertise",
        "sirop", "preemballe", "rayon", "surgele", "deshydrate", "fume", "grille", "roti", "frit",
        "pane", "instantane", "precuis"]
    private static let synonyms: [String: String] = [
        "tahini": "tahin", "farine": "farine de ble tendre t55", "lait": "lait entier",
        "fromage rape": "emmental rape", "viande hachee": "boeuf", "viandes hachees": "boeuf",
        "flocons de piment": "piment", "creme fraiche": "creme fraiche epaisse",
        "pates": "pates seches", "huile": "huile d olive", "sucre roux": "sucre roux",
        "cassonade": "sucre roux", "maizena": "fecule de mais", "fecule": "fecule de mais",
    ]

    private static func tokens(_ s: String) -> [String] {
        normalizeFoodName(s).split(separator: " ").map(String.init).compactMap { w in
            if stopWords.contains(w) || w.count < 3 { return nil }
            return w.count > 3 && w.hasSuffix("s") ? String(w.dropLast()) : w
        }
    }

    /// Cache des noms normalisés de la base (recalculé si la base change).
    private static var cachedRows: [(OFFResult, [String], String)] = []
    private static var cachedKey = ""

    /// Aliment de la base embarquée le plus proche du nom demandé.
    private static func match(_ food: String) -> OFFResult? {
        if Ciqual.rows.isEmpty { Ciqual.load() }
        let cacheKey = "\(Ciqual.rows.count)|\(Ciqual.rows.first?.name ?? "")"
        if cacheKey != cachedKey {
            cachedKey = cacheKey
            cachedRows = Ciqual.rows.map { ($0, tokens($0.name), normalizeFoodName($0.name)) }
        }
        let key = normalizeFoodName(food).trimmingCharacters(in: .whitespaces)
        let query = synonyms[key] ?? food
        let qt = tokens(query)
        guard let main = qt.first else { return nil }
        let qn = normalizeFoodName(query)
        var best: (Double, OFFResult)?
        for (row, nt, nn) in cachedRows {
            let ns = Set(nt)
            guard ns.contains(main) else { continue }
            let hits = qt.filter { ns.contains($0) }.count
            var score = Double(hits) * 10 - Double(nt.count) * 0.7
            if nt.first == main { score += 6 }
            for p in penalties where nn.contains(" \(p)") && !qn.contains(" \(p)") { score -= 4 }
            if nn.contains(" cru") || nn.contains(" crue") { score += 2 }
            if best == nil || score > best!.0 { best = (score, row) }
        }
        return best?.1
    }

    /// Repli générique (pour 100 g) quand aucun aliment de la base ne
    /// correspond : ordre de grandeur par famille, jamais un faux zéro.
    private static func genericPer100(_ food: String) -> Macros {
        let table: [(String, Macros)] = [
            ("huile", Macros(kcal: 900, p: 0, l: 100, g: 0)),
            ("beurre", Macros(kcal: 750, p: 1, l: 82, g: 0)),
            ("sucre", Macros(kcal: 400, p: 0, l: 0, g: 100)),
            ("miel", Macros(kcal: 320, p: 0, l: 0, g: 82)),
            ("chocolat", Macros(kcal: 550, p: 7, l: 35, g: 55)),
            ("fromage", Macros(kcal: 350, p: 25, l: 28, g: 2)),
            ("creme", Macros(kcal: 300, p: 3, l: 30, g: 4)),
            ("farine", Macros(kcal: 350, p: 10, l: 1, g: 73)),
            ("riz", Macros(kcal: 350, p: 7, l: 1, g: 78)),
            ("pate", Macros(kcal: 350, p: 12, l: 2, g: 71)),
            ("pain", Macros(kcal: 260, p: 9, l: 3, g: 50)),
            ("viande", Macros(kcal: 200, p: 25, l: 11, g: 0)),
            ("poulet", Macros(kcal: 165, p: 28, l: 6, g: 0)),
            ("poisson", Macros(kcal: 150, p: 22, l: 7, g: 0)),
            ("lait", Macros(kcal: 64, p: 3.4, l: 3.5, g: 4.8)),
            ("yaourt", Macros(kcal: 60, p: 4, l: 3, g: 5)),
            ("fruit", Macros(kcal: 55, p: 1, l: 0, g: 13)),
            ("legume", Macros(kcal: 30, p: 2, l: 0, g: 5)),
            ("sauce", Macros(kcal: 120, p: 2, l: 8, g: 10)),
            ("noix", Macros(kcal: 620, p: 18, l: 55, g: 12)),
            ("graine", Macros(kcal: 560, p: 20, l: 45, g: 15)),
        ]
        for (k, m) in table where foodNameMatches(food, k) { return m }
        return Macros(kcal: 120, p: 4, l: 5, g: 14)
    }

    /// Macros totales estimées pour la ligne telle qu'écrite
    /// (nil si la ligne est vide ou sans aliment identifiable).
    static func estimate(line: String) -> Macros? {
        let raw = line.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !raw.isEmpty else { return nil }
        var qty: Double?
        var rest = raw
        // Quantité numérique en tête, fraction comprise (« 1/2 citron »).
        if let rx = try? NSRegularExpression(pattern: #"^\s*(\d+(?:[.,]\d+)?)\s*(?:/\s*(\d+(?:[.,]\d+)?))?\s*(.*)$"#),
           let m = rx.firstMatch(in: raw, range: NSRange(raw.startIndex..., in: raw)),
           let r1 = Range(m.range(at: 1), in: raw) {
            qty = Double(raw[r1].replacingOccurrences(of: ",", with: "."))
            if m.range(at: 2).location != NSNotFound, let r2 = Range(m.range(at: 2), in: raw),
               let den = Double(raw[r2].replacingOccurrences(of: ",", with: ".")), den != 0 {
                qty = (qty ?? 0) / den
            }
            if let r3 = Range(m.range(at: 3), in: raw) { rest = String(raw[r3]) }
        }
        var words = normalizeFoodName(rest).split(separator: " ").map(String.init)
        // Quantité en toutes lettres.
        if qty == nil, let first = words.first {
            let wordQty: [String: Double] = ["un": 1, "une": 1, "deux": 2, "trois": 3, "quatre": 4,
                "cinq": 5, "six": 6, "sept": 7, "huit": 8, "neuf": 9, "dix": 10, "demi": 0.5, "demie": 0.5]
            if let q = wordQty[first] { qty = q; words.removeFirst() }
        }
        let smallAmount = words.first == "quelques" || Array(words.prefix(2)) == ["un", "peu"]
            || Array(words.prefix(2)) == ["une", "pincee"]
        if words.first == "quelques" { words.removeFirst() }
        if Array(words.prefix(2)) == ["un", "peu"] { words.removeFirst(2) }
        // Unité éventuelle juste après la quantité.
        func starts(_ seq: [String]) -> Bool { Array(words.prefix(seq.count)) == seq }
        var unitGrams: ((String) -> Double)?
        var consumed = 0
        let units: [([String], (String) -> Double)] = [
            (["kg"], { _ in 1000 }), (["kilo"], { _ in 1000 }), (["kilos"], { _ in 1000 }),
            (["g"], { _ in 1 }), (["gr"], { _ in 1 }), (["gramme"], { _ in 1 }), (["grammes"], { _ in 1 }),
            (["mg"], { _ in 0.001 }),
            (["l"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 1000 }), (["litre"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 1000 }),
            (["cl"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 10 }), (["ml"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) }),
            (["dl"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 100 }),
            (["c", "a", "soupe"], { gramsPerUnit(.cuillereSoupe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 15 }),
            (["cuillere", "a", "soupe"], { gramsPerUnit(.cuillereSoupe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 15 }),
            (["cuilleres", "a", "soupe"], { gramsPerUnit(.cuillereSoupe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 15 }),
            (["c", "a", "s"], { gramsPerUnit(.cuillereSoupe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 15 }),
            (["cas"], { gramsPerUnit(.cuillereSoupe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 15 }),
            (["c", "a", "cafe"], { gramsPerUnit(.cuillereCafe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 5 }),
            (["cuillere", "a", "cafe"], { gramsPerUnit(.cuillereCafe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 5 }),
            (["cuilleres", "a", "cafe"], { gramsPerUnit(.cuillereCafe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 5 }),
            (["c", "a", "c"], { gramsPerUnit(.cuillereCafe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 5 }),
            (["cac"], { gramsPerUnit(.cuillereCafe, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 5 }),
            (["tasse"], { gramsPerUnit(.tasse, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 240 }),
            (["tasses"], { gramsPerUnit(.tasse, foodName: $0, categories: mergedFoodCategories([], name: $0)) ?? 240 }),
            (["verre"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 200 }),
            (["bol"], { density(for: $0, categories: mergedFoodCategories([], name: $0)) * 300 }),
            (["pincee"], { _ in 1 }), (["pincees"], { _ in 1 }),
            (["poignee"], { _ in 30 }), (["poignees"], { _ in 30 }),
            (["boite"], { foodNameMatches($0, "thon") ? 140 : 400 }),
            (["boites"], { foodNameMatches($0, "thon") ? 140 : 400 }),
            (["sachet"], { foodNameMatches($0, "levure") ? 11 : 10 }),
            (["pot"], { _ in 125 }), (["brique"], { foodNameMatches($0, "lait") ? 1000 : 200 }),
            (["tranche"], { unitWeight(for: $0, categories: mergedFoodCategories([], name: $0)) ?? 30 }), (["tranches"], { unitWeight(for: $0, categories: mergedFoodCategories([], name: $0)) ?? 30 }),
            (["gousse"], { _ in 5 }), (["gousses"], { _ in 5 }),
            (["escalope"], { _ in 120 }), (["escalopes"], { _ in 120 }),
            (["steak"], { _ in 125 }), (["steaks"], { _ in 125 }),
            (["pave"], { _ in 150 }), (["paves"], { _ in 150 }),
            (["cuisse"], { _ in 150 }), (["cuisses"], { _ in 150 }),
            (["filet"], { (foodNameMatches($0, "poulet") || foodNameMatches($0, "poisson") || foodNameMatches($0, "saumon")) ? 150 : 10 }),
            (["filets"], { (foodNameMatches($0, "poulet") || foodNameMatches($0, "poisson") || foodNameMatches($0, "saumon")) ? 150 : 10 }),
            (["feuille"], { _ in 2 }), (["feuilles"], { _ in 2 }),
            (["branche"], { _ in 10 }), (["branches"], { _ in 10 }),
            (["botte"], { _ in 100 }), (["tete"], { foodNameMatches($0, "ail") ? 50 : 300 }),
        ]
        for (seq, grams) in units where starts(seq) {
            unitGrams = grams; consumed = seq.count; break
        }
        words.removeFirst(consumed)
        while let f = words.first, ["de", "du", "des", "d", "a", "au", "aux"].contains(f) { words.removeFirst() }
        let food = words.joined(separator: " ")
        guard !tokens(food).isEmpty else { return nil }
        // Assaisonnements sans apport mesurable.
        let zero: Set<String> = ["sel", "poivre", "epice", "herbe", "eau"]
        if tokens(food).allSatisfy({ zero.contains($0) }) { return Macros() }
        // La fiche de base correspondante apporte ses catégories :
        // « 2 yaourts », « 1 soupe », « 3 biscuits » se convertissent
        // avec le poids de pièce de leur famille.
        let matched = match(food)
        let cats = matched?.categories
            ?? mergedFoodCategories([], name: food)
        let grams: Double
        if let unitGrams {
            grams = (qty ?? 1) * unitGrams(food)
        } else if let qty {
            grams = qty * (unitWeight(for: food, categories: cats) ?? 100)
        } else if smallAmount {
            grams = 5
        } else {
            grams = unitWeight(for: food, categories: cats) ?? 100
        }
        guard grams > 0 else { return nil }
        let per100 = matched?.per100 ?? genericPer100(food)
        return per100.scaled(grams / 100)
    }
}

/// Édition complète d'une recette : titre, photo, portions, catégorie,
/// ingrédients, étapes et macros par portion.
struct RecipeEditorView: View {
    let recipe: Recipe
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var title = ""
    @State private var servings = 2
    @State private var category = "Plats"
    @State private var ingredients: [String] = []
    @State private var steps: [String] = []
    @State private var kcal = ""
    @State private var prot = ""
    @State private var lip = ""
    @State private var gluc = ""
    @State private var prep = ""
    @State private var cook = ""
    @State private var photo: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var loaded = true
    /// Ingrédients au dernier recalcul des macros : le delta entre cette
    /// liste et la liste courante est appliqué aux macros par portion.
    @State private var ingredientSnapshot: [String] = []
    @State private var recalcTask: Task<Void, Never>?
    @State private var recalcNotice = ""
    static let cats = ["Petit déjeuner", "Plats", "Salades", "Snacks", "Desserts"]

    init(recipe: Recipe) {
        self.recipe = recipe
        _title = State(initialValue: recipe.title)
        _servings = State(initialValue: recipe.servings)
        _category = State(initialValue: effectiveRecipeCategory(recipe))
        _ingredients = State(initialValue: recipe.ingredients)
        _steps = State(initialValue: recipe.steps)
        _kcal = State(initialValue: "\(Int(recipe.m.kcal))")
        _prot = State(initialValue: "\(Int(recipe.m.p))")
        _lip = State(initialValue: "\(Int(recipe.m.l))")
        _gluc = State(initialValue: "\(Int(recipe.m.g))")
        _prep = State(initialValue: recipe.prepMinutes.map { "\($0)" } ?? "")
        _cook = State(initialValue: recipe.cookMinutes.map { "\($0)" } ?? "")
        _ingredientSnapshot = State(initialValue: recipe.ingredients)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Photo") {
                    RecipeImage(data: imageData ?? recipe.imageData)
                        .frame(maxWidth: .infinity).frame(height: 180).clipped()
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    PhotosPicker(selection: $photo, matching: .images) {
                        Label("Changer la photo", systemImage: "photo")
                    }
                    if imageData != nil || recipe.imageData != nil {
                        Button("Retirer la photo", role: .destructive) { imageData = Data() }
                    }
                }
                Section("Recette") {
                    TextField("Titre", text: $title)
                    Stepper("Portions : \(servings)", value: $servings, in: 1...50)
                    Picker("Catégorie", selection: $category) {
                        ForEach(Self.cats, id: \.self) { Text($0) }
                    }
                    HStack { Text("Préparation (min)"); Spacer(); TextField("0", text: $prep).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 90) }
                    HStack { Text("Cuisson (min)"); Spacer(); TextField("0", text: $cook).keyboardType(.numberPad).multilineTextAlignment(.trailing).frame(width: 90) }
                }
                Section {
                    HStack { Text("Total de la recette"); Spacer(); Text("\(Units.energyText(num(kcal) * Double(servings))) · P \(Int((num(prot) * Double(servings)).rounded())) · L \(Int((num(lip) * Double(servings)).rounded())) · G \(Int((num(gluc) * Double(servings)).rounded()))").foregroundStyle(Palette.muted) }
                    HStack { Text("Calories (kcal)"); Spacer(); TextField("0", text: $kcal).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90) }
                    HStack { Text("Protéines (g)"); Spacer(); TextField("0", text: $prot).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90) }
                    HStack { Text("Lipides (g)"); Spacer(); TextField("0", text: $lip).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90) }
                    HStack { Text("Glucides (g)"); Spacer(); TextField("0", text: $gluc).keyboardType(.decimalPad).multilineTextAlignment(.trailing).frame(width: 90) }
                } header: { Text("Macros par portion") } footer: {
                    Text(recalcNotice.isEmpty
                         ? String(localized: "Recalculées automatiquement quand un ingrédient est ajouté, retiré ou modifié. Vous pouvez aussi les ajuster à la main.")
                         : recalcNotice)
                }
                Section("Ingrédients") {
                    ForEach(ingredients.indices, id: \.self) { i in
                        TextField("Ingrédient", text: $ingredients[i], axis: .vertical)
                    }
                    .onDelete { ingredients.remove(atOffsets: $0) }
                    .onMove { ingredients.move(fromOffsets: $0, toOffset: $1) }
                    Button { ingredients.append("") } label: { Label("Ajouter un ingrédient", systemImage: "plus") }
                }
                Section("Préparation") {
                    ForEach(steps.indices, id: \.self) { i in
                        TextField("Étape \(i + 1)", text: $steps[i], axis: .vertical)
                    }
                    .onDelete { steps.remove(atOffsets: $0) }
                    .onMove { steps.move(fromOffsets: $0, toOffset: $1) }
                    Button { steps.append("") } label: { Label("Ajouter une étape", systemImage: "plus") }
                }
            }
            .navigationTitle("Modifier la recette").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Enregistrer") { save() }.bold() }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .onChange(of: servings) { old, new in
                // Le total de la recette ne change pas : les macros par
                // portion sont recalculées proportionnellement.
                guard loaded, old > 0, new > 0, old != new else { return }
                let f = Double(old) / Double(new)
                kcal = "\(Int((num(kcal) * f).rounded()))"
                prot = "\(Int((num(prot) * f).rounded()))"
                lip = "\(Int((num(lip) * f).rounded()))"
                gluc = "\(Int((num(gluc) * f).rounded()))"
            }
            .onChange(of: ingredients) { _, _ in
                // Recalcul différé : laisse finir la saisie de la ligne.
                recalcTask?.cancel()
                recalcTask = Task {
                    try? await Task.sleep(for: .milliseconds(700))
                    if !Task.isCancelled { applyIngredientDelta() }
                }
            }
            .onChange(of: photo) { _, item in
                Task {
                    if let d = try? await item?.loadTransferable(type: Data.self),
                       let img = UIImage(data: d) {
                        imageData = img.resized(900).jpegData(compressionQuality: 0.8)
                    }
                }
            }
        }
    }

    func num(_ s: String) -> Double { Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0 }

    /// Applique aux macros par portion le delta estimé entre les
    /// ingrédients du dernier recalcul et la liste courante : ajout,
    /// retrait et modification (retrait + ajout) sont couverts, les
    /// ingrédients inchangés s'annulent. Le total de la recette bouge
    /// du delta, la portion du delta divisé par le nombre de portions.
    func applyIngredientDelta() {
        func cleaned(_ lines: [String]) -> [String] {
            lines.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        }
        var removed = cleaned(ingredientSnapshot)
        var added: [String] = []
        for line in cleaned(ingredients) {
            if let i = removed.firstIndex(of: line) { removed.remove(at: i) } else { added.append(line) }
        }
        guard !removed.isEmpty || !added.isEmpty else { return }
        var delta = Macros()
        for line in added {
            guard let m = RecipeIngredientMacros.estimate(line: line) else {
                recalcNotice = String(format: String(localized: "Recalcul impossible pour « %@ » : précisez la quantité ou ajustez les macros à la main."), line)
                return
            }
            delta = delta + m
        }
        for line in removed {
            guard let m = RecipeIngredientMacros.estimate(line: line) else {
                recalcNotice = String(format: String(localized: "Recalcul impossible pour « %@ » : ajustez les macros à la main."), line)
                return
            }
            delta = delta + m.scaled(-1)
        }
        let per = delta.scaled(1 / Double(max(1, servings)))
        kcal = "\(Int(max(0, num(kcal) + per.kcal).rounded()))"
        prot = "\(Int(max(0, num(prot) + per.p).rounded()))"
        lip = "\(Int(max(0, num(lip) + per.l).rounded()))"
        gluc = "\(Int(max(0, num(gluc) + per.g).rounded()))"
        ingredientSnapshot = ingredients
        recalcNotice = ""
    }

    func save() {
        // Filet de sécurité : recalcul immédiat si l'utilisateur
        // enregistre avant la fin du délai de saisie.
        recalcTask?.cancel()
        applyIngredientDelta()
        var x = recipe
        x.title = title.trimmingCharacters(in: .whitespaces).isEmpty ? recipe.title : title
        x.servings = servings
        x.category = category
        x.ingredients = ingredients.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        x.steps = steps.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        x.m = Macros(kcal: num(kcal), p: num(prot), l: num(lip), g: num(gluc))
        x.prepMinutes = Int(prep).flatMap { $0 > 0 ? $0 : nil }
        x.cookMinutes = Int(cook).flatMap { $0 > 0 ? $0 : nil }
        if let d = imageData {
            x.image = d.isEmpty ? nil : d
            x.imageFile = nil
        }
        store.put(x)
        dismiss()
    }
}

struct ImportView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var mode = 0
    @State private var text = ""
    @State private var meal = Meal.dinner
    @State private var busy = false
    @State private var err = ""
    @State private var photo: PhotosPickerItem?
    @State private var cam = false

    @State private var prefillImage: Data?
    @State private var autoStarted = false
    @State private var showPaywall = false

    /// Pré-remplissage depuis l'extension de partage (URL, texte, image).
    init(prefill: String = "", prefillImage: Data? = nil) {
        _text = State(initialValue: prefill)
        _prefillImage = State(initialValue: prefillImage)
    }

    func bookImage(_ img: UIImage) {
        run {
            let dto = try await AI.json(RecipeDTO.self, prompt: "Lis la recette sur cette photo de livre. " + Importer.fmt, image: img)
            try await save(dto, img.resized(900).jpegData(compressionQuality: 0.8), nil)
        }
    }

    func save(_ d: RecipeDTO, _ img: Data?, _ url: String?) async throws {
        var d = await Importer.sane(d)
        if (d.kcal ?? 0) == 0, let ings = d.ingredients, !ings.isEmpty {
            struct Est: Decodable { var kcal: Double?; var p: Double?; var l: Double?; var g: Double? }
            let q = "Estime les valeurs nutritionnelles PAR PORTION (\(d.servings ?? 2) portions) de cette recette : " + ings.joined(separator: " ; ") + ". JSON uniquement : {\"kcal\":0,\"p\":0,\"l\":0,\"g\":0}, nombres seuls, jamais 0."
            if let m = try? await AI.json(Est.self, prompt: q) { d.kcal = m.kcal; d.p = m.p; d.l = m.l; d.g = m.g }
        }
        guard let t = d.title, !t.isEmpty else { throw AIError.bad(d.error ?? "Recette introuvable. Collez la description du lien.") }
        var recipe = Recipe(title: t, servings: max(1, d.servings ?? 2), ingredients: d.ingredients ?? [], steps: d.steps ?? [],
                            m: Macros(kcal: d.kcal ?? 0, p: d.p ?? 0, l: d.l ?? 0, g: d.g ?? 0), image: nil, url: url, category: inferredRecipeCategory(title: t),
                            prepMinutes: (d.prepMinutes ?? 0) > 0 ? d.prepMinutes : nil,
                            cookMinutes: (d.cookMinutes ?? 0) > 0 ? d.cookMinutes : nil)
        // L'image est stockée en fichier, pas dans le journal JSON.
        if let img { recipe.imageFile = Store.saveRecipeImage(img, for: recipe.id) }
        store.put(recipe)
        dismiss()
    }
    func run(_ job: @escaping () async throws -> Void) {
        busy = true; err = ""
        Task { do { try await job() } catch { err = error.localizedDescription }; busy = false }
    }
    func importText() {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        // Lien d'un réseau social collé ou partagé : Premium, paywall
        // doux plutôt qu'un échec d'import. Le lien web classique
        // n'est pas concerné par ce contrôle.
        if !PremiumAccess.effective && SocialRecipeLink.isSocial(inText: t) {
            showPaywall = true
            return
        }
        run {
            // Lien seul, ou lien + légende partagés ensemble : on garde
            // les deux, la légende sert si la page bloque l'accès.
            if let url = Importer.firstURL(in: t) {
                let caption = t.replacingOccurrences(of: url, with: "").trimmingCharacters(in: .whitespacesAndNewlines)
                let (d, img) = try await Importer.fromURL(url, sharedText: caption.isEmpty ? nil : caption)
                try await save(d, img, url)
            } else { try await save(try await AI.json(RecipeDTO.self, prompt: Importer.prompt(t)), nil, nil) }
        }
    }
    func fridge() {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        run { try await save(try await AI.json(RecipeDTO.self, prompt: "Invente une recette de \(meal.title.lowercased()) simple et gourmande avec principalement : \(t). Tu peux ajouter des basiques (huile, sel, épices). " + Importer.fmt), nil, nil) }
    }
    func book(_ item: PhotosPickerItem?) {
        guard let item else { return }
        run {
            guard let d = try await item.loadTransferable(type: Data.self), let img = UIImage(data: d) else { throw AIError.bad("Photo illisible.") }
            let dto = try await AI.json(RecipeDTO.self, prompt: "Lis la recette sur cette photo de livre. " + Importer.fmt, image: img)
            try await save(dto, img.resized(900).jpegData(compressionQuality: 0.8), nil)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("", selection: $mode) { Text("Lien").tag(0); Text("Photo").tag(1); Text("Frigo").tag(2) }
                    .pickerStyle(.segmented).listRowBackground(Color.clear)
                if mode == 0 {
                    Section {
                        TextField("Lien ou texte de la recette", text: $text, axis: .vertical).lineLimit(3...8)
                        Button("Coller depuis le presse-papiers") { text = UIPasteboard.general.string ?? text }
                        Button("Importer", action: importText).disabled(text.isEmpty || busy)
                    } footer: { Text("Instagram, TikTok, Facebook, YouTube… : le partage de recettes depuis les réseaux sociaux fait partie d'assiette premium. Partagez la publication vers assiette, ou collez son lien. Si le lien est bloqué, collez la description : une recette seulement dite ou montrée dans la vidéo ne peut pas être lue.") }
                }
                if mode == 1 {
                    PhotosPicker(selection: $photo, matching: .images) { Label("Choisir la photo d’une page de livre", systemImage: "book") }
                    Button { cam = true } label: { Label("Prendre une photo", systemImage: "camera.fill") }
                }
                if mode == 2 {
                    Section("Ce que vous avez") {
                        TextField("Ex. poulet, riz, courgettes, crème…", text: $text, axis: .vertical).lineLimit(3...8)
                        Picker("Repas", selection: $meal) { ForEach(Meal.allCases) { Text($0.title).tag($0) } }
                        Button("Créer une recette", action: fridge).disabled(text.isEmpty || busy)
                    }
                }
                if busy { HStack { ProgressView(); Text("Préparation de votre recette…").foregroundStyle(Palette.muted) } }
                if !err.isEmpty { Text(err).foregroundStyle(.red) }
            }
            .scrollDismissesKeyboard(.interactively)
            .keyboardDismissToolbar()
            .navigationTitle("Nouvelle recette").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .onChange(of: photo) { _, item in book(item) }
            .task {
                // Partage explicite vers assiette : import direct, sans
                // second tap. L'utilisateur peut fermer pendant le travail.
                guard !autoStarted else { return }
                autoStarted = true
                if let d = prefillImage, let img = UIImage(data: d) {
                    mode = 1
                    bookImage(img)
                } else if !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                    importText()
                }
            }
            .fullScreenCover(isPresented: $cam) { CameraView { bookImage($0) }.ignoresSafeArea() }
            .sheet(isPresented: $showPaywall) { NavigationStack { PaywallView() } }
        }
    }
}






/// Met à l'échelle les quantités en début de ligne d'ingrédient
/// (« 200 g de riz » pour 2 → « 300 g de riz » pour 3).
func scaledIngredient(_ line: String, from base: Int, to target: Int) -> String {
    guard base > 0, target != base else { return line }
    let factor = Double(target) / Double(base)
    let pattern = #"^(\d+(?:[.,]\d+)?)(\s*/\s*\d+)?"#
    guard let regex = try? NSRegularExpression(pattern: pattern),
          let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
          let range = Range(match.range, in: line) else { return line }
    let numberPart = String(line[range])
    var value: Double?
    if numberPart.contains("/") {
        let parts = numberPart.split(separator: "/")
        if parts.count == 2, let a = Double(parts[0].trimmingCharacters(in: .whitespaces)),
           let b = Double(parts[1].trimmingCharacters(in: .whitespaces)), b != 0 {
            value = a / b
        }
    } else {
        value = Double(numberPart.replacingOccurrences(of: ",", with: "."))
    }
    guard let v = value else { return line }
    let scaled = v * factor
    let rounded = (scaled * 10).rounded() / 10
    let formatted = rounded == rounded.rounded()
        ? String(Int(rounded))
        : Units.decimal(Double(rounded), digits: 0)
    return formatted + String(line[range.upperBound...])
}


/// « 0,5 », « 1,5 », « 2 » — nombre de portions en français.
func portionLabel(_ n: Double) -> String {
    Units.decimal(n, digits: 2)
}


