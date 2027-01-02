import SwiftUI
import PhotosUI
import VisionKit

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
    @State private var creatingManually = false
    @State private var showPaywall = false
    /// Gratuit : 10 recettes. Au-delà, ajout = Premium ; lecture et
    /// cuisine des recettes existantes toujours libres.
    var atFreeLimit: Bool {
        !PremiumAccess.canAddRecipe(currentCount: store.recipes.count)
    }
    @State private var browsingWeb = false
    /// Pile de navigation liée, en mémoire seulement : la recette
    /// ouverte survit à un changement d'app / arrière-plan tant
    /// que le processus vit ; lancement à froid = liste (et
    /// accueil), comportement voulu. Sans path lié, la pile
    /// interne du NavigationStack pouvait être reconstruite et
    /// la recette ouverte perdue au retour au premier plan.
    @State private var path: [UUID] = []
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
        NavigationStack(path: $path) {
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
                    ContentUnavailableView("Aucune recette", systemImage: "book.closed", description: Text("Créez une recette manuellement, importez un lien, une photo de livre ou demandez une idée avec votre frigo."))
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
            .toolbar {
                Menu {
                    Button { if atFreeLimit { showPaywall = true } else { creatingManually = true } } label: {
                        Label("Créer manuellement", systemImage: "square.and.pencil")
                    }
                    Button { if atFreeLimit { showPaywall = true } else { importing = true } } label: {
                        Label("Importer", systemImage: "square.and.arrow.down")
                    }
                    Button { if atFreeLimit { showPaywall = true } else { browsingWeb = true } } label: {
                        Label("Recettes du web", systemImage: "safari.fill")
                    }
                } label: { Image(systemName: "plus") }
                .accessibilityLabel("Ajouter une recette")
            }
            .sheet(isPresented: $showPaywall) { NavigationStack { PaywallView() } }
            .sheet(isPresented: $importing) { ImportView() }
            .sheet(isPresented: $creatingManually) { ManualRecipeCreatorView() }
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
    @State private var modifyingForMeal: Meal?
    @State private var planning = false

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
    func block<C: View>(_ t: LocalizedStringKey, @ViewBuilder _ c: () -> C) -> some View {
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
                            Button { modifyingForMeal = m } label: {
                                Label("Modifier pour ce repas", systemImage: "pencil")
                            }
                            ForEach([0.5, 1.0, 1.5, 2.0], id: \.self) { n in
                                Button(n == 1 ? "1 portion" : "\(portionLabel(n)) portions") {
                                    store.addRecipe(recipe: r, date: Date(), meal: m, portions: n)
                                }
                            }
                        }
                    }
                } label: { Label("Ajouter au journal", systemImage: "plus.circle.fill").frame(maxWidth: .infinity) }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                Button { planning = true } label: {
                    Label("Planifier dans Semaine", systemImage: "calendar").frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered).controlSize(.large)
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
                Button("Modifier la recette", systemImage: "pencil") { editing = true }
                Button("Supprimer", systemImage: "trash", role: .destructive) { deleting = true }
            } label: { Image(systemName: "ellipsis.circle") }.accessibilityLabel("Options de la recette")
            }
        }
        .sheet(isPresented: $editing) { RecipeEditorView(recipe: r) }
        .sheet(isPresented: $planning) {
            RecipePlanSheet(recipe: r, initialPortions: Double(servingsShown ?? 1))
        }
        .sheet(item: $modifyingForMeal) { m in
            // Portions de départ : celles choisies sur la fiche
            // (« Pour N personne ») si l'utilisateur les a réglées,
            // sinon 1 portion comme avant.
            if let occurrence = store.makeRecipeEntry(recipe: r, date: Date(), meal: m, portions: Double(servingsShown ?? 1)).recipeOccurrence {
                RecipeOccurrenceEditorView(occurrence: occurrence, variantStore: store) { updated in
                    store.addRecipeOccurrence(updated, date: Date(), meal: m)
                }
            }
        }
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


/// Planification d'une recette depuis sa fiche : jour de la
/// semaine en cours, déjeuner ou dîner seulement (Semaine ne
/// planifie que les plats), portions, avec « Modifier pour ce
/// repas » avant de planifier.
/// Pose une exception pour ce seul jour dans le planificateur
/// partagé ; la recette de base n'est jamais modifiée et le
/// planifié ne compte au journal qu'après « J'ai mangé ça ».
struct RecipePlanSheet: View {
    let recipe: Recipe
    @Environment(Store.self) var store
    @EnvironmentObject private var planner: PlannerStore
    @Environment(\.dismiss) var dismiss
    @State private var day: Int
    @State private var meal: Meal
    @State private var portions: Double
    @State private var modifying = false

    init(recipe: Recipe, initialPortions: Double = 1) {
        self.recipe = recipe
        let weekday = Calendar.current.component(.weekday, from: Date())
        _day = State(initialValue: (weekday + 5) % 7) // lundi = 0
        _meal = State(initialValue: .lunch)
        _portions = State(initialValue: min(max(initialPortions, 0.25), 10))
    }

    /// Semaine : déjeuner et dîner seulement, indépendamment de
    /// Répartition des calories.
    let plannedMeals: [Meal] = [.lunch, .dinner]

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Text(recipe.title).font(.inter(.headline))
                    Text("Le planifié ne compte dans le journal qu’après « J’ai mangé ça ».")
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                }
                Section("Jour") {
                    Picker("Jour", selection: $day) {
                        ForEach(0..<7, id: \.self) { d in
                            Text("\(frDate(PlannerStore.date(for: d), "EEEE")) \(frDate(PlannerStore.date(for: d), "d MMM"))")
                                .tag(d)
                        }
                    }.pickerStyle(.inline).labelsHidden()
                }
                Section("Repas") {
                    Picker("Repas", selection: $meal) {
                        ForEach(plannedMeals) { m in Text(m.title).tag(m) }
                    }.pickerStyle(.segmented).labelsHidden()
                    Stepper(value: $portions, in: 0.25...10, step: 0.25) {
                        Text(portions == 1 ? "1 portion"
                             : "\(portionLabel(portions)) portions")
                            .font(.inter(.body, .medium))
                    }
                }
                Section {
                    Button { modifying = true } label: {
                        Label("Modifier pour ce repas", systemImage: "pencil")
                    }
                    Button { plan(occurrence()) } label: {
                        Label("Planifier dans Semaine", systemImage: "calendar")
                            .font(.inter(.body, .semibold))
                    }
                }
            }
            .scrollContentBackground(.hidden).background(Palette.cream)
            .navigationTitle("Planifier dans Semaine").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
            .sheet(isPresented: $modifying) {
                if let occurrence = occurrence() {
                    RecipeOccurrenceEditorView(
                        occurrence: occurrence,
                        subtitle: "\(frDate(PlannerStore.date(for: day), "EEEE")) — \(meal.title)") { updated in
                        plan(updated)
                    }
                }
            }
        }
    }

    func occurrence() -> RecipeOccurrence? {
        store.makeRecipeEntry(recipe: recipe,
                              date: PlannerStore.date(for: day),
                              meal: meal, portions: portions).recipeOccurrence
    }

    func plan(_ occurrence: RecipeOccurrence?) {
        guard let occurrence else { return }
        planner.setException(
            PlannedMeal(kind: .recipe, recipeID: recipe.id,
                        title: occurrence.title,
                        macros: occurrence.totalMacros,
                        recipeOccurrence: occurrence),
            day: day, meal: meal)
        dismiss()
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
                                    .foregroundStyle(excluded.contains(i) ? Palette.muted : Palette.ink)
                            }
                        }.buttonStyle(.plain)
                    }
                }
                Section {
                    Button {
                        sending = true
                        Task {
                            message = await ShoppingList.sendToReminders(lines: lines).message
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
    /// Comportement historique, conservé tel quel : c'est `parse`
    /// qui fait le travail, `estimate` n'en garde que les macros.
    static func estimate(line: String) -> Macros? {
        parse(line: line)?.macros
    }

    /// Ligne d'ingrédient en texte libre analysée en ingrédient
    /// structuré : nom affiché (accents de la ligne d'origine),
    /// grammes déduits de la quantité écrite, valeurs pour 100 g de
    /// la fiche correspondante (ou repli générique par famille),
    /// macros de la quantité, et `isEstimated` quand la quantité
    /// n'est pas écrite en grammes ou que les valeurs viennent du
    /// repli générique. Nil si la ligne est vide ou sans aliment
    /// identifiable, comme `estimate` avant le refactor.
    static func parse(line: String) -> RecipeIngredientSnapshot? {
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
        let initialWordCount = words.count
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
        var consumedUnit: [String] = []
        for (seq, grams) in units where starts(seq) {
            unitGrams = grams; consumed = seq.count; consumedUnit = seq; break
        }
        // Quantité écrite en grammes (ou kg/mg) : la seule qui ne
        // demande aucune conversion approximative.
        let explicitGrams = qty != nil && [["kg"], ["kilo"], ["kilos"], ["g"],
            ["gr"], ["gramme"], ["grammes"], ["mg"]].contains(consumedUnit)
        words.removeFirst(consumed)
        while let f = words.first, ["de", "du", "des", "d", "a", "au", "aux"].contains(f) { words.removeFirst() }
        let food = words.joined(separator: " ")
        guard !tokens(food).isEmpty else { return nil }
        // Nom affiché relu dans la ligne d'origine (accents et
        // apostrophes conservés) : les mots retirés en tête
        // (quantité en lettres, unité, « de »…) correspondent aux
        // premiers mots du reste de la ligne.
        let displayName: String = {
            let removed = initialWordCount - words.count
            var remaining = removed
            var nameTokens: [String] = []
            for token in rest.split(separator: " ").map(String.init) {
                if remaining <= 0 {
                    nameTokens.append(token)
                    continue
                }
                let tokenWords = normalizeFoodName(token)
                    .split(separator: " ").count
                if tokenWords <= remaining {
                    remaining -= tokenWords
                } else {
                    // Mot à cheval (« d'huile » dont seul le « d »
                    // est retiré) : garder la partie après
                    // l'apostrophe.
                    if let apos = token.firstIndex(where: { $0 == "'" || $0 == "\u{2019}" }) {
                        nameTokens.append(String(token[token.index(after: apos)...]))
                    } else {
                        nameTokens.append(token)
                    }
                    remaining = 0
                }
            }
            let joined = nameTokens.joined(separator: " ")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let cleaned = joined.trimmingCharacters(
                in: CharacterSet(charactersIn: " ,;:"))
            let base = cleaned.isEmpty ? food : cleaned
            return base.prefix(1).uppercased() + base.dropFirst()
        }()
        // Assaisonnements sans apport mesurable.
        let zero: Set<String> = ["sel", "poivre", "epice", "herbe", "eau"]
        if tokens(food).allSatisfy({ zero.contains($0) }) {
            let zeroGrams: Double? = {
                if let unitGrams { return (qty ?? 1) * unitGrams(food) }
                if let qty { return qty * (unitWeight(for: food, categories: mergedFoodCategories([], name: food)) ?? 100) }
                return nil
            }()
            return RecipeIngredientSnapshot(
                name: displayName,
                quantityText: zeroGrams.map { "\(formatQty($0)) g" }
                    ?? String(localized: "au goût"),
                grams: zeroGrams, per100: Macros(), macros: Macros(),
                isEstimated: !explicitGrams, originalLine: raw)
        }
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
        return RecipeIngredientSnapshot(
            name: displayName,
            quantityText: "\(formatQty(grams)) g",
            grams: grams, per100: per100,
            macros: per100.scaled(grams / 100),
            // Estimé si les valeurs viennent du repli générique ou
            // si la quantité a été convertie/déduite (cuillère,
            // pièce, quantité absente) plutôt qu'écrite en grammes.
            isEstimated: matched == nil || !explicitGrams,
            originalLine: raw)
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
            delta = delta.subtracting(m)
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
        // Ingrédients structurés (création manuelle) : conservés
        // seulement si ni les lignes ni les portions n'ont changé,
        // sinon ils décriraient une autre recette que le texte
        // enregistré et la copie du journal repart de l'analyse
        // des lignes.
        if x.ingredients != recipe.ingredients || x.servings != recipe.servings {
            x.structuredIngredients = nil
        }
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
    @State private var importedTitle: String?

    /// Import d'un partage réseau/web : retour visible en cours,
    /// réussi, échec ; l'élément de file n'est retiré que sur succès
    /// (onShareImported) ou abandon explicite (onShareDiscarded).
    let isShareImport: Bool
    let shareRemaining: Int
    var onShareImported: ((String) -> Void)? = nil
    var onShareDiscarded: (() -> Void)? = nil
    var onShareLater: (() -> Void)? = nil
    var onShowRecipes: (() -> Void)? = nil
    var onNextShare: (() -> Void)? = nil

    /// Pré-remplissage depuis l'extension de partage (URL, texte, image).
    init(prefill: String = "", prefillImage: Data? = nil,
         isShareImport: Bool = false, shareRemaining: Int = 0,
         onShareImported: ((String) -> Void)? = nil,
         onShareDiscarded: (() -> Void)? = nil,
         onShareLater: (() -> Void)? = nil,
         onShowRecipes: (() -> Void)? = nil,
         onNextShare: (() -> Void)? = nil) {
        _text = State(initialValue: prefill)
        _prefillImage = State(initialValue: prefillImage)
        self.isShareImport = isShareImport
        self.shareRemaining = shareRemaining
        self.onShareImported = onShareImported
        self.onShareDiscarded = onShareDiscarded
        self.onShareLater = onShareLater
        self.onShowRecipes = onShowRecipes
        self.onNextShare = onNextShare
    }

    func retryShare() {
        if let d = prefillImage, let img = UIImage(data: d),
           text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            bookImage(img)
        } else {
            importText()
        }
    }

    func bookImage(_ img: UIImage) {
        run {
            let dto = try await AI.json(RecipeDTO.self, prompt: "Lis la recette sur cette photo de livre. " + Importer.fmt, image: img)
            try await save(dto, img.resized(900).jpegData(compressionQuality: 0.8), nil)
        }
    }

    func save(_ d: RecipeDTO, _ img: Data?, _ url: String?, freeWebRecipeImport: Bool = false) async throws {
        var d = await Importer.sane(d, freeWebRecipeImport: freeWebRecipeImport)
        if (d.kcal ?? 0) == 0, let ings = d.ingredients, !ings.isEmpty {
            struct Est: Decodable { var kcal: Double?; var p: Double?; var l: Double?; var g: Double? }
            let q = "Estime les valeurs nutritionnelles PAR PORTION (\(d.servings ?? 2) portions) de cette recette : " + ings.joined(separator: " ; ") + ". JSON uniquement : {\"kcal\":0,\"p\":0,\"l\":0,\"g\":0}, nombres seuls, jamais 0."
            if let m = try? await AI.json(Est.self, prompt: q, freeWebRecipeImport: freeWebRecipeImport) { d.kcal = m.kcal; d.p = m.p; d.l = m.l; d.g = m.g }
        }
        guard let t = d.title, !t.isEmpty else { throw AIError.bad(d.error ?? String(localized: "Recette introuvable. Collez la description du lien.")) }
        var recipe = Recipe(title: t, servings: max(1, d.servings ?? 2), ingredients: d.ingredients ?? [], steps: d.steps ?? [],
                            m: Macros(kcal: d.kcal ?? 0, p: d.p ?? 0, l: d.l ?? 0, g: d.g ?? 0), image: nil, url: url, category: inferredRecipeCategory(title: t),
                            prepMinutes: (d.prepMinutes ?? 0) > 0 ? d.prepMinutes : nil,
                            cookMinutes: (d.cookMinutes ?? 0) > 0 ? d.cookMinutes : nil)
        // L'image est stockée en fichier, pas dans le journal JSON.
        if let img { recipe.imageFile = Store.saveRecipeImage(img, for: recipe.id) }
        store.put(recipe)
        if isShareImport {
            // Succès visible, pas de fermeture silencieuse : la file
            // est purgée maintenant, l'utilisateur choisit la suite.
            importedTitle = t
            onShareImported?(t)
        } else {
            dismiss()
        }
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
                // Lien web simple : gratuit (limite 10 vérifiée à
                // l'entrée et au partage). Lien social : Premium,
                // déjà filtré ci-dessus en gratuit.
                try await save(d, img, url,
                               freeWebRecipeImport: !SocialRecipeLink.isSocial(urlString: url))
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
            guard let d = try await item.loadTransferable(type: Data.self), let img = UIImage(data: d) else { throw AIError.bad(String(localized: "Photo illisible.")) }
            let dto = try await AI.json(RecipeDTO.self, prompt: "Lis la recette sur cette photo de livre. " + Importer.fmt, image: img)
            try await save(dto, img.resized(900).jpegData(compressionQuality: 0.8), nil)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                if isShareImport, let importedTitle {
                    Section {
                        Label(String(format: String(localized: "Recette importée : %@"), importedTitle),
                              systemImage: "checkmark.circle.fill")
                            .foregroundStyle(Palette.primary)
                        Button("Voir mes recettes") {
                            onShowRecipes?()
                            dismiss()
                        }
                        if shareRemaining > 0 {
                            Button("Recette suivante") {
                                dismiss()
                                onNextShare?()
                            }
                        }
                        Button("Fermer") { dismiss() }
                    }
                } else {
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
                if busy {
                    HStack {
                        ProgressView()
                        Text(isShareImport ? "Import de la recette partagée…" : "Préparation de votre recette…")
                            .foregroundStyle(Palette.muted)
                    }
                }
                if !err.isEmpty {
                    Section {
                        Text(err).foregroundStyle(.red)
                        if isShareImport {
                            Text("Vérifiez que les ingrédients et les étapes sont écrits dans la description de la publication. Une recette seulement dite ou montrée dans la vidéo ne peut pas être récupérée.")
                                .foregroundStyle(Palette.muted)
                            Button("Réessayer", action: retryShare).disabled(busy)
                            Button("Abandonner cette recette", role: .destructive) {
                                onShareDiscarded?()
                                dismiss()
                            }
                            Button("Plus tard") {
                                onShareLater?()
                                dismiss()
                            }
                        }
                    }
                }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .keyboardDismissToolbar()
            .navigationTitle(isShareImport ? "Recette partagée" : "Nouvelle recette").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") {
                        // Partage non importé : reste en file pour la
                        // prochaine ouverture, pas perdu.
                        if isShareImport && importedTitle == nil { onShareLater?() }
                        dismiss()
                    }
                }
            }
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
        : Units.decimal(Double(rounded), digits: 1)
    return formatted + String(line[range.upperBound...])
}


/// « 0,5 », « 1,5 », « 2 » — nombre de portions en français.
func portionLabel(_ n: Double) -> String {
    Units.decimal(n, digits: 2)
}



// MARK: - Copie modifiable d'une recette au journal

extension Store {
    /// Entrée de journal pour une recette, avec sa copie modifiable
    /// figée à l'ajout. Ingrédients structurés de la recette
    /// (création manuelle) en priorité ; sinon lignes de texte
    /// analysées ; sinon (aucun ingrédient, ou une ligne illisible)
    /// repli honnête : un ingrédient unique au nom de la recette,
    /// valeurs de la base, marqué estimé. Dans tous les cas le
    /// total vaut exactement les valeurs par portion de la recette
    /// × portions tant que la copie n'est pas modifiée, et la
    /// recette de base n'est jamais touchée.
    func makeRecipeEntry(recipe: Recipe, date: Date, meal: Meal, portions: Double) -> Entry {
        let baseServings = max(1, recipe.servings)
        let safePortions = portions.isFinite ? min(max(portions, 0.25), 10) : 1
        let factor = safePortions / Double(baseServings)
        let ingredients: [RecipeIngredientSnapshot]
        if let structured = recipe.structuredIngredients, !structured.isEmpty {
            ingredients = structured.map { $0.scaled(by: factor) }
        } else if !recipe.ingredients.isEmpty {
            let parsed = recipe.ingredients.map { RecipeIngredientMacros.parse(line: $0) }
            if parsed.allSatisfy({ $0 != nil }) {
                ingredients = parsed.compactMap { $0 }.map { $0.scaled(by: factor) }
            } else {
                ingredients = [Self.recipeFallbackIngredient(recipe: recipe, portions: safePortions)]
            }
        } else {
            ingredients = [Self.recipeFallbackIngredient(recipe: recipe, portions: safePortions)]
        }
        let category = effectiveRecipeCategory(recipe)
        let occurrence = RecipeOccurrence(
            recipeID: recipe.id, title: recipe.title,
            baseServings: baseServings, portions: safePortions,
            ingredients: ingredients, originalIngredients: ingredients,
            baseMacrosPerPortion: recipe.m, steps: recipe.steps,
            category: category)
        return Entry(date: date, meal: meal, name: recipe.title,
                     detail: safePortions == 1 ? String(localized: "1 portion")
                         : String(format: String(localized: "%@ portions"), portionLabel(safePortions)),
                     m: occurrence.totalMacros, source: "Recette",
                     categories: [category == "Desserts"
                                  ? "assiette:dessert" : "assiette:preparedMeal"],
                     recipeOccurrence: occurrence)
    }

    /// Ajoute une recette au journal (copie modifiable incluse).
    func addRecipe(recipe: Recipe, date: Date, meal: Meal, portions: Double) {
        add(makeRecipeEntry(recipe: recipe, date: date, meal: meal, portions: portions))
    }

    /// Ajoute une occurrence déjà modifiée pour un repas précis,
    /// telle quelle, sans revenir à la recette de base.
    func addRecipeOccurrence(_ occurrence: RecipeOccurrence, date: Date, meal: Meal) {
        add(Entry(date: date, meal: meal, name: occurrence.title,
                  detail: occurrence.portions == 1 ? String(localized: "1 portion")
                      : String(format: String(localized: "%@ portions"), portionLabel(occurrence.portions)),
                  m: occurrence.totalMacros, source: "Recette",
                  categories: [occurrence.category == "Desserts"
                               ? "assiette:dessert" : "assiette:preparedMeal"],
                  recipeOccurrence: occurrence))
    }

    /// Ingrédient de repli d'une recette sans ingrédients
    /// exploitables : titre, valeurs de la base pour les portions
    /// choisies, estimé, macros éditables, remplaçable.
    static func recipeFallbackIngredient(recipe: Recipe, portions: Double) -> RecipeIngredientSnapshot {
        RecipeIngredientSnapshot(
            name: recipe.title,
            quantityText: portions == 1 ? String(localized: "1 portion")
                : String(format: String(localized: "%@ portions"), portionLabel(portions)),
            grams: nil, per100: nil,
            macros: recipe.m.scaled(portions),
            isEstimated: true, originalLine: nil)
    }
}

/// Grammes relus dans un détail (« 150 g », « Marque · 100 g »,
/// « 2 c. à soupe (27 g) »), nil sans poids écrit.
func structuredGramsIn(_ detail: String) -> Double? {
    let t = detail.trimmingCharacters(in: .whitespaces)
    if t.hasSuffix(")"), let open = t.lastIndex(of: "(") {
        return structuredGramsIn(String(t[t.index(after: open)..<t.index(before: t.endIndex)]))
    }
    guard t.hasSuffix("g") else { return nil }
    let before = t.dropLast().trimmingCharacters(in: .whitespaces)
    guard let last = before.split(separator: " ").last else { return nil }
    return Double(String(last).replacingOccurrences(of: ",", with: "."))
}

/// Ligne de texte reconstruite depuis un ingrédient structuré, pour
/// l'affichage et les courses existants : grammes toujours quand
/// ils sont connus (« 200 g de Poulet »), sinon nom et quantité.
func structuredIngredientLine(_ ingredient: RecipeIngredientSnapshot) -> String {
    if let grams = ingredient.grams, grams > 0 {
        return String(format: String(localized: "%@ g de %@"), formatQty(grams), ingredient.name)
    }
    return "\(ingredient.name) — \(ingredient.quantityText)"
}

/// Ingrédients structurés d'une entrée du journal, pour
/// transformer un repas en recette sans ressaisie : la copie
/// modifiable est aplatie telle quelle, un aliment ordinaire
/// devient un ingrédient figé (valeurs pour 100 g déduites des
/// grammes du détail quand ils y sont écrits).
func structuredSnapshots(from entry: Entry) -> [RecipeIngredientSnapshot] {
    if let occurrence = entry.recipeOccurrence {
        return occurrence.ingredients
    }
    let grams = structuredGramsIn(entry.detail)
    let brand = entry.brand ?? ""
    let name = (!brand.isEmpty && !entry.name.localizedCaseInsensitiveContains(brand))
        ? "\(entry.name) · \(brand)" : entry.name
    return [RecipeIngredientSnapshot(
        name: name, quantityText: entry.detail, grams: grams,
        per100: grams.map { entry.m.scaled(100 / $0) },
        macros: entry.m,
        isEstimated: entry.source == "Recette",
        originalLine: nil)]
}

/// Même conversion depuis un aliment de repas type.
func structuredSnapshots(from item: SavedMealItem) -> [RecipeIngredientSnapshot] {
    if let occurrence = item.recipeOccurrence {
        return occurrence.ingredients
    }
    let grams = structuredGramsIn(item.detail)
    let brand = item.brand ?? ""
    let name = (!brand.isEmpty && !item.name.localizedCaseInsensitiveContains(brand))
        ? "\(item.name) · \(brand)" : item.name
    return [RecipeIngredientSnapshot(
        name: name, quantityText: item.detail, grams: grams,
        per100: grams.map { item.m.scaled(100 / $0) },
        macros: item.m,
        isEstimated: item.source == "Recette",
        originalLine: nil)]
}

/// Aliment candidat du sélecteur d'ingrédient structuré : recherche
/// habituelle, scan, favori ou aliment personnalisé, ramenés à une
/// même forme. `per100` connu = quantité libre en unité logique ;
/// favori sans grammes connus = valeurs figées de sa portion.
private struct StructuredPickCandidate {
    var name: String
    var brand: String
    var per100: Macros?
    var portionGrams: Double?
    var categories: [String]
    var defaultGrams: Double?
    var fixedMacros: Macros?
    var fixedQuantityText: String?

    init(result: OFFResult) {
        name = result.name
        brand = result.brand
        per100 = result.per100
        portionGrams = result.portionGrams
        categories = result.categories
        defaultGrams = nil
        fixedMacros = nil
        fixedQuantityText = nil
    }

    init(customFood: CustomFood) {
        name = customFood.name
        brand = customFood.brand ?? ""
        per100 = customFood.per100
        portionGrams = customFood.portionGrams
        categories = mergedFoodCategories(customFood.categories ?? [],
                                          name: customFood.name,
                                          brand: customFood.brand ?? "")
        defaultGrams = nil
        fixedMacros = nil
        fixedQuantityText = nil
    }

    init(favorite: FavFood) {
        name = favorite.name
        brand = favorite.brand ?? ""
        portionGrams = favorite.portionGrams
        categories = mergedFoodCategories(favorite.categories ?? [],
                                          name: favorite.name,
                                          brand: favorite.brand ?? "")
        if let grams = structuredGramsIn(favorite.detail), grams > 0 {
            per100 = favorite.m.scaled(100 / grams)
            defaultGrams = grams
            fixedMacros = nil
            fixedQuantityText = nil
        } else {
            per100 = nil
            defaultGrams = nil
            fixedMacros = favorite.m
            fixedQuantityText = favorite.detail
        }
    }
}

/// Sélecteur d'ingrédient structuré, partagé par la copie
/// modifiable du journal (ajout et remplacement) et la création
/// manuelle de recette : recherche habituelle (génériques embarqués
/// hors ligne, marques en ligne), scan de code-barres, favoris et
/// aliments personnalisés, puis quantité en unité logique avec les
/// grammes toujours visibles. Aucune source affichée. En
/// remplacement, `initialGrams` conserve la quantité de
/// l'ingrédient remplacé (poulet 150 g → saumon 150 g), ajustable
/// ensuite dans le même écran.
struct StructuredIngredientPickerView: View {
    let title: String
    var initialGrams: Double? = nil
    let onPick: (RecipeIngredientSnapshot) -> Void

    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var query = ""
    @State private var hits: [OFFResult] = []
    @State private var searching = false
    @State private var errorText = ""
    @State private var searchTask: Task<Void, Never>?
    @State private var searchGeneration = 0
    @State private var scanning = false
    @State private var picked: StructuredPickCandidate?
    @State private var qty: Double = 100
    @State private var unit: PortionUnit = .gramme
    @State private var qtyText = "100"

    var trimmedQuery: String {
        query.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var favoriteMatches: [FavFood] {
        let q = trimmedQuery
        let list = q.isEmpty ? store.favorites : store.favorites.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || ($0.brand ?? "").localizedCaseInsensitiveContains(q)
        }
        return Array(list.prefix(q.isEmpty ? 20 : 5))
    }

    var customMatches: [CustomFood] {
        let q = trimmedQuery
        let list = q.isEmpty ? store.customFoods : store.customFoods.filter {
            $0.name.localizedCaseInsensitiveContains(q)
                || ($0.brand ?? "").localizedCaseInsensitiveContains(q)
        }
        return Array(list.prefix(q.isEmpty ? 20 : 5))
    }

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
            List {
                Section {
                    TextField("Rechercher un aliment", text: $query)
                        .autocorrectionDisabled()
                    Button { scanning = true } label: {
                        Label("Scanner un code-barres", systemImage: "barcode.viewfinder")
                    }
                    .disabled(!DataScannerViewController.isSupported)
                }
                if let picked {
                    quantitySection(picked).id("pickedQuantity")
                }
                if searching {
                    Section { HStack { ProgressView(); Text("Recherche…").foregroundStyle(Palette.muted) } }
                }
                if !errorText.isEmpty {
                    Section { Text(errorText).foregroundStyle(Palette.muted) }
                }
                if !favoriteMatches.isEmpty {
                    Section("Favoris") {
                        ForEach(favoriteMatches) { favorite in
                            candidateRow(name: favorite.name, brand: favorite.brand ?? "",
                                         subtitle: "\(favorite.detail) · \(favorite.m.line)") {
                                select(StructuredPickCandidate(favorite: favorite))
                            }
                        }
                    }
                }
                if !customMatches.isEmpty {
                    Section("Mes aliments") {
                        ForEach(customMatches) { customFood in
                            candidateRow(name: customFood.name, brand: customFood.brand ?? "",
                                         subtitle: String(format: String(localized: "%@ pour 100 g"), customFood.per100.line)) {
                                select(StructuredPickCandidate(customFood: customFood))
                            }
                        }
                    }
                }
                if !hits.isEmpty {
                    Section("Résultats") {
                        ForEach(hits) { hit in
                            candidateRow(name: hit.name, brand: hit.brand,
                                         subtitle: String(format: String(localized: "%@ pour 100 g"), hit.per100.line),
                                         verified: hit.isVerified) {
                                select(StructuredPickCandidate(result: hit))
                            }
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .keyboardDismissToolbar()
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
            }
            .onChange(of: query) { _, _ in scheduleSearch() }
            .onChange(of: qty) { _, new in
                let text = formatQty(new)
                if qtyText != text { qtyText = text }
            }
            .onChange(of: qtyText) { _, new in
                if let value = Double(new.replacingOccurrences(of: ",", with: ".")), value > 0 {
                    let clamped = min(max(value, unit.range.lowerBound), unit.range.upperBound)
                    if qty != clamped { qty = clamped }
                }
            }
            .onChange(of: picked?.name) { _, name in
                if name != nil {
                    withAnimation { proxy.scrollTo("pickedQuantity", anchor: .top) }
                }
            }
            }
            .fullScreenCover(isPresented: $scanning) {
                ScannerSheet { code in
                    scanning = false
                    lookupBarcode(code)
                }
            }
        }
    }

    func candidateRow(name: String, brand: String, subtitle: String,
                      verified: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        Text(name).font(.inter(.body, .medium)).foregroundStyle(Palette.ink)
                        if verified {
                            Image(systemName: "checkmark.seal.fill")
                                .font(.inter(.footnote, .semibold))
                                .foregroundStyle(Palette.coral)
                                .accessibilityLabel(String(localized: "Produit vérifié"))
                        }
                    }
                    if !brand.isEmpty {
                        Text(brand).font(.inter(.footnote, .bold)).foregroundStyle(Palette.primary)
                    }
                    Text(subtitle).font(.inter(.caption).monospacedDigit()).foregroundStyle(Palette.muted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Quantité de l'aliment choisi : unité logique, grammes
    /// toujours affichés, macros recalculées en direct.
    @ViewBuilder fileprivate func quantitySection(_ candidate: StructuredPickCandidate) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 2) {
                Text(candidate.name).font(.inter(.headline))
                if !candidate.brand.isEmpty {
                    Text(candidate.brand).font(.inter(.footnote, .bold)).foregroundStyle(Palette.primary)
                }
            }
            if candidate.per100 != nil {
                HStack {
                    Text("Unité")
                    Spacer()
                    Menu {
                        Picker("Unité", selection: Binding(
                            get: { unit }, set: { switchUnit(to: $0, candidate: candidate) })) {
                            ForEach(units(for: candidate)) { u in
                                Text(unitDisplayLabel(u, foodName: candidate.name,
                                                      brand: candidate.brand,
                                                      categories: candidate.categories)).tag(u)
                            }
                        }
                    } label: {
                        Label(unitDisplayLabel(unit, foodName: candidate.name, qty: qty,
                                               brand: candidate.brand,
                                               categories: candidate.categories),
                              systemImage: "chevron.up.chevron.down")
                            .foregroundStyle(Palette.primary)
                    }
                }
                HStack(spacing: 8) {
                    TextField("Quantité", text: $qtyText)
                        .keyboardType(.decimalPad)
                        .font(.inter(.title3, .semibold))
                        .frame(width: 90)
                    Text(unitDisplayLabel(unit, foodName: candidate.name, qty: qty,
                                          brand: candidate.brand,
                                          categories: candidate.categories))
                        .foregroundStyle(Palette.muted)
                    Spacer()
                    Stepper("", value: $qty, in: unit.range, step: unit.step)
                        .labelsHidden()
                }
                Text("\(Int(grams(for: candidate).rounded())) g · \(previewMacros(candidate).lineDetailed)")
                    .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
            } else if let fixed = candidate.fixedMacros {
                Text("\(candidate.fixedQuantityText ?? "") · \(fixed.lineDetailed)")
                    .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
            }
            Button { confirm(candidate) } label: {
                Label("Choisir cet ingrédient", systemImage: "checkmark.circle.fill")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent).controlSize(.large)
        } header: {
            Text("Quantité")
        }
    }

    fileprivate func units(for candidate: StructuredPickCandidate) -> [PortionUnit] {
        var list = availableUnits(for: candidate.name,
                                  portionGrams: candidate.portionGrams,
                                  brand: candidate.brand,
                                  categories: candidate.categories)
        if !list.contains(.gramme) { list.append(.gramme) }
        return list
    }

    fileprivate func candidateGramsPerUnit(for candidate: StructuredPickCandidate, unit: PortionUnit) -> Double? {
        if unit == .portion { return candidate.portionGrams }
        return gramsPerUnit(unit, foodName: candidate.name,
                            brand: candidate.brand, categories: candidate.categories)
    }

    fileprivate func grams(for candidate: StructuredPickCandidate) -> Double {
        if unit == .gramme { return qty }
        guard let gpu = candidateGramsPerUnit(for: candidate, unit: unit), gpu > 0 else { return qty }
        return qty * gpu
    }

    fileprivate func previewMacros(_ candidate: StructuredPickCandidate) -> Macros {
        candidate.per100?.scaled(grams(for: candidate) / 100) ?? Macros()
    }

    fileprivate func select(_ candidate: StructuredPickCandidate) {
        picked = candidate
        errorText = ""
        if candidate.per100 == nil {
            unit = .gramme
            qty = 100
        } else if let initialGrams, initialGrams > 0 {
            // Remplacement : quantité en grammes conservée.
            unit = .gramme
            qty = min(max(initialGrams, 1), 2000)
        } else if let defaultGrams = candidate.defaultGrams, defaultGrams > 0 {
            unit = .gramme
            qty = min(max(defaultGrams, 1), 2000)
        } else {
            let d = foodDefaultPortion(name: candidate.name, brand: candidate.brand,
                                       categories: candidate.categories,
                                       portionGrams: candidate.portionGrams)
            unit = d.unit
            qty = min(max(d.qty, d.unit.range.lowerBound), d.unit.range.upperBound)
        }
        qtyText = formatQty(qty)
    }

    /// Changer d'unité convertit à poids constant, grammes inchangés.
    fileprivate func switchUnit(to newUnit: PortionUnit, candidate: StructuredPickCandidate) {
        guard newUnit != unit else { return }
        let currentGrams = grams(for: candidate)
        guard let gpu = candidateGramsPerUnit(for: candidate, unit: newUnit), gpu > 0 else { return }
        unit = newUnit
        qty = min(max(currentGrams / gpu, newUnit.range.lowerBound), newUnit.range.upperBound)
        qtyText = formatQty(qty)
    }

    fileprivate func confirm(_ candidate: StructuredPickCandidate) {
        let displayName = (!candidate.brand.isEmpty
                           && !candidate.name.localizedCaseInsensitiveContains(candidate.brand))
            ? "\(candidate.name) · \(candidate.brand)" : candidate.name
        let snapshot: RecipeIngredientSnapshot
        if let per100 = candidate.per100 {
            let g = grams(for: candidate)
            snapshot = RecipeIngredientSnapshot(
                name: displayName,
                quantityText: portionDetail(qty: qty, unit: unit,
                                            foodName: candidate.name,
                                            portionGrams: candidate.portionGrams,
                                            brand: candidate.brand,
                                            categories: candidate.categories),
                grams: g, per100: per100,
                macros: per100.scaled(g / 100),
                isEstimated: false, originalLine: nil)
        } else {
            snapshot = RecipeIngredientSnapshot(
                name: displayName,
                quantityText: candidate.fixedQuantityText ?? "",
                grams: nil, per100: nil,
                macros: candidate.fixedMacros ?? Macros(),
                isEstimated: false, originalLine: nil)
        }
        onPick(snapshot)
        dismiss()
    }

    /// Recherche habituelle, même classement que l'ajout d'aliment,
    /// sans personnalisation (contexte vide) : résultats locaux
    /// embarqués et marques en ligne fusionnés, corrections locales
    /// appliquées, aucune source affichée. Débounce et garde de
    /// génération : seule la dernière frappe applique ses résultats.
    func scheduleSearch() {
        let q = trimmedQuery
        searchTask?.cancel()
        searchGeneration += 1
        let generation = searchGeneration
        let isCJK = q.unicodeScalars.contains {
            (0x3040...0x30FF).contains($0.value) || (0x4E00...0x9FFF).contains($0.value)
        }
        guard q.count >= 3 || (isCJK && !q.isEmpty) else {
            hits = []
            searching = false
            errorText = ""
            return
        }
        searching = true
        let ctx = AddFoodView.SearchContext(stats: [:], favoriteNames: [])
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 350_000_000)
            guard !Task.isCancelled, generation == searchGeneration else { return }
            async let localTask = AddFoodView.localSearch(q, ctx: ctx)
            var online: [OFFResult] = []
            var onlineFailed = false
            do { online = try await FoodDB.search(q) } catch { onlineFailed = true }
            let local = await localTask
            guard !Task.isCancelled, generation == searchGeneration else { return }
            let merged = await AddFoodView.mergeSearch(q, ciqual: local, off: online, ctx: ctx)
            guard !Task.isCancelled, generation == searchGeneration else { return }
            hits = CorrectionStore.shared.applying(to: merged)
            searching = false
            if onlineFailed {
                errorText = hits.isEmpty
                    ? String(localized: "Recherche en ligne injoignable, et aucun résultat pour cette recherche.")
                    : String(localized: "Recherche en ligne injoignable : seuls les résultats hors-ligne sont affichés.")
            } else if hits.isEmpty {
                errorText = String(localized: "Aucun résultat pour cette recherche.")
            } else {
                errorText = ""
            }
        }
    }

    func lookupBarcode(_ code: String) {
        searching = true
        errorText = ""
        Task {
            do {
                if let result = try await FoodDB.barcode(code) {
                    select(StructuredPickCandidate(
                        result: CorrectionStore.shared.applying(to: result)))
                } else {
                    errorText = String(localized: "Produit introuvable.")
                }
            } catch {
                errorText = String(localized: "Recherche en ligne injoignable pour le moment.")
            }
            searching = false
        }
    }
}

/// Modification d'un ingrédient structuré : quantité en unité
/// logique (grammes toujours visibles) recalculée depuis les
/// valeurs pour 100 g quand elles sont connues ; sinon repli
/// honnête, macros éditables à la main et grammes facultatifs.
struct StructuredIngredientQuantityEditorView: View {
    let ingredient: RecipeIngredientSnapshot
    let onSave: (RecipeIngredientSnapshot) -> Void

    @Environment(\.dismiss) var dismiss
    @State private var qty: Double
    @State private var unit: PortionUnit = .gramme
    @State private var qtyText: String
    @State private var kcalText: String
    @State private var proteinText: String
    @State private var fatText: String
    @State private var carbText: String
    @State private var gramsText: String

    init(ingredient: RecipeIngredientSnapshot,
         onSave: @escaping (RecipeIngredientSnapshot) -> Void) {
        self.ingredient = ingredient
        self.onSave = onSave
        let grams = ingredient.grams ?? 100
        _qty = State(initialValue: min(max(grams, 1), 2000))
        _qtyText = State(initialValue: formatQty(min(max(grams, 1), 2000)))
        _kcalText = State(initialValue: formatQty(Units.energyValue(ingredient.macros.kcal)))
        _proteinText = State(initialValue: formatQty(ingredient.macros.p))
        _fatText = State(initialValue: formatQty(ingredient.macros.l))
        _carbText = State(initialValue: formatQty(ingredient.macros.g))
        _gramsText = State(initialValue: ingredient.grams.map { formatQty($0) } ?? "")
    }

    var categories: [String] {
        mergedFoodCategories([], name: ingredient.name)
    }

    var units: [PortionUnit] {
        var list = availableUnits(for: ingredient.name, categories: categories)
        if !list.contains(.gramme) { list.append(.gramme) }
        return list
    }

    var grams: Double {
        if unit == .gramme { return qty }
        guard let gpu = gramsPerUnit(unit, foodName: ingredient.name,
                                     categories: categories), gpu > 0 else { return qty }
        return qty * gpu
    }

    func number(_ text: String) -> Double {
        Double(text.replacingOccurrences(of: ",", with: ".")) ?? 0
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(ingredient.name).font(.inter(.headline))
                        Text(ingredient.quantityText)
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        if ingredient.isEstimated {
                            Text("Valeurs estimées")
                                .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.amber)
                        }
                    }
                }
                if let per100 = ingredient.per100 {
                    Section("Quantité") {
                        HStack {
                            Text("Unité")
                            Spacer()
                            Menu {
                                Picker("Unité", selection: Binding(
                                    get: { unit }, set: { switchUnit(to: $0) })) {
                                    ForEach(units) { u in
                                        Text(unitDisplayLabel(u, foodName: ingredient.name,
                                                              categories: categories)).tag(u)
                                    }
                                }
                            } label: {
                                Label(unitDisplayLabel(unit, foodName: ingredient.name, qty: qty,
                                                       categories: categories),
                                      systemImage: "chevron.up.chevron.down")
                                    .foregroundStyle(Palette.primary)
                            }
                        }
                        HStack(spacing: 8) {
                            TextField("Quantité", text: $qtyText)
                                .keyboardType(.decimalPad)
                                .font(.inter(.title3, .semibold))
                                .frame(width: 90)
                            Text(unitDisplayLabel(unit, foodName: ingredient.name, qty: qty,
                                                  categories: categories))
                                .foregroundStyle(Palette.muted)
                            Spacer()
                            Stepper("", value: $qty, in: unit.range, step: unit.step)
                                .labelsHidden()
                        }
                        Text("\(Int(grams.rounded())) g · \(per100.scaled(grams / 100).lineDetailed)")
                            .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                } else {
                    Section {
                        macroField("Calories", text: $kcalText, unit: Units.energy)
                        macroField("Protéines", text: $proteinText, unit: "g")
                        macroField("Lipides", text: $fatText, unit: "g")
                        macroField("Glucides", text: $carbText, unit: "g")
                        HStack {
                            Text("Quantité (g, facultatif)")
                            Spacer()
                            TextField("—", text: $gramsText)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                        }
                    } header: {
                        Text("Valeurs de cette quantité")
                    } footer: {
                        Text("Les valeurs pour 100 g de cet ingrédient ne sont pas connues : ajustez directement les valeurs de la quantité utilisée.")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .keyboardDismissToolbar()
            .navigationTitle("Modifier l'ingrédient").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") { save() }.bold()
                }
            }
            .onChange(of: qty) { _, new in
                let text = formatQty(new)
                if qtyText != text { qtyText = text }
            }
            .onChange(of: qtyText) { _, new in
                if let value = Double(new.replacingOccurrences(of: ",", with: ".")), value > 0 {
                    let clamped = min(max(value, unit.range.lowerBound), unit.range.upperBound)
                    if qty != clamped { qty = clamped }
                }
            }
        }
    }

    func macroField(_ label: LocalizedStringKey, text: Binding<String>, unit: String) -> some View {
        HStack {
            Text(label)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 90)
            Text(unit).foregroundStyle(Palette.muted)
        }
    }

    func switchUnit(to newUnit: PortionUnit) {
        guard newUnit != unit else { return }
        let currentGrams = grams
        guard let gpu = gramsPerUnit(newUnit, foodName: ingredient.name,
                                     categories: categories), gpu > 0 else { return }
        unit = newUnit
        qty = min(max(currentGrams / gpu, newUnit.range.lowerBound), newUnit.range.upperBound)
        qtyText = formatQty(qty)
    }

    func save() {
        var updated = ingredient
        if let per100 = ingredient.per100 {
            updated.grams = grams
            updated.macros = per100.scaled(grams / 100)
            updated.quantityText = portionDetail(qty: qty, unit: unit,
                                                 foodName: ingredient.name,
                                                 categories: categories)
        } else {
            // Calories saisies dans l'unité d'énergie affichée.
            let kcal = Units.energy == "kJ" ? number(kcalText) / 4.184 : number(kcalText)
            updated.macros = Macros(kcal: kcal, p: number(proteinText),
                                    l: number(fatText), g: number(carbText))
            let enteredGrams = number(gramsText)
            if enteredGrams > 0 {
                updated.grams = enteredGrams
                updated.quantityText = "\(formatQty(enteredGrams)) g"
            } else {
                updated.grams = nil
            }
        }
        onSave(updated)
        dismiss()
    }
}

/// Demande d'ouverture du sélecteur : ajout, ou remplacement d'un
/// ingrédient précis (quantité en grammes conservée).
private struct StructuredPickerRequest: Identifiable {
    var id = UUID()
    var replaceID: UUID?
    var initialGrams: Double?
    var title: String
}

/// Édition d'une copie modifiable de recette : portions,
/// ingrédients (quantité, remplacement, ajout, retrait), total
/// recalculé en direct, réinitialisation aux ingrédients
/// d'origine en conservant les portions. La recette de base n'est
/// jamais modifiée ; côté journal, « Enregistrer comme nouvelle
/// recette » crée une variante distincte, jamais un écrasement.
struct RecipeOccurrenceEditorView: View {
    let onSave: (RecipeOccurrence) -> Void
    var subtitle: String? = nil
    /// Store fourni côté journal pour créer la variante ; nil dans
    /// le planificateur, où le bouton est absent.
    var variantStore: Store? = nil

    @Environment(\.dismiss) var dismiss
    @State private var occurrence: RecipeOccurrence
    @State private var pickerRequest: StructuredPickerRequest?
    @State private var editingIngredient: RecipeIngredientSnapshot?
    @State private var variantSavedFor: RecipeOccurrence?
    @State private var variantMessage = ""
    @State private var showPaywall = false

    init(occurrence: RecipeOccurrence,
         subtitle: String? = nil,
         variantStore: Store? = nil,
         onSave: @escaping (RecipeOccurrence) -> Void) {
        self.onSave = onSave
        self.subtitle = subtitle
        self.variantStore = variantStore
        _occurrence = State(initialValue: occurrence)
    }

    var hasEstimated: Bool {
        occurrence.ingredients.contains { $0.isEstimated }
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(occurrence.title).font(.inter(.headline))
                        if let subtitle {
                            Text(subtitle).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        }
                        if occurrence.isModified {
                            Text("Copie modifiée, recette d'origine inchangée")
                                .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.primary)
                        }
                    }
                    Stepper(value: Binding(
                        get: { occurrence.portions },
                        set: { occurrence.setPortions($0) }),
                            in: 0.25...10, step: 0.25) {
                        Text(occurrence.portions == 1 ? "1 portion"
                             : "\(portionLabel(occurrence.portions)) portions")
                            .font(.inter(.body, .medium))
                    }
                    HStack(spacing: 10) {
                        ForEach([0.5, 1.0, 1.5, 2.0], id: \.self) { value in
                            Button(portionLabel(value)) { occurrence.setPortions(value) }
                                .buttonStyle(.bordered)
                                .tint(occurrence.portions == value ? Palette.primary : Palette.muted)
                        }
                        Spacer()
                    }
                }
                Section {
                    ForEach(occurrence.ingredients) { ingredient in
                        ingredientRow(ingredient)
                    }
                    .onDelete { offsets in
                        occurrence.ingredients.remove(atOffsets: offsets)
                    }
                    .onMove { offsets, destination in
                        occurrence.ingredients.move(fromOffsets: offsets, toOffset: destination)
                    }
                    Button {
                        pickerRequest = StructuredPickerRequest(
                            replaceID: nil, initialGrams: nil,
                            title: String(localized: "Ajouter un ingrédient"))
                    } label: {
                        Label("Ajouter un ingrédient", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("Ingrédients")
                } footer: {
                    if hasEstimated {
                        Text("Valeurs estimées : certains ingrédients viennent d'une recette en texte libre ou sans détail. Le total garde les valeurs de la recette, seuls vos changements sont recalculés.")
                    } else {
                        Text("Le total garde les valeurs de la recette tant que vous ne modifiez pas les ingrédients ; vos changements sont recalculés immédiatement.")
                    }
                }
                Section("Total") {
                    HStack {
                        Text("Pour \(portionLabel(occurrence.portions)) \(occurrence.portions > 1 ? String(localized: "portions") : String(localized: "portion"))")
                        Spacer()
                        Text(occurrence.totalMacros.lineDetailed)
                            .font(.inter(.body).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                    HStack {
                        Text("Par portion")
                        Spacer()
                        Text(occurrence.totalMacros.scaled(1 / max(occurrence.portions, 0.25)).lineDetailed)
                            .font(.inter(.body).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                    if hasEstimated {
                        Label("Valeurs estimées", systemImage: "info.circle")
                            .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.amber)
                    }
                }
                if !occurrence.steps.isEmpty {
                    Section("Préparation") {
                        ForEach(Array(occurrence.steps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 12) {
                                Text("\(index + 1)")
                                    .font(.inter(.footnote, .bold))
                                    .frame(width: 24, height: 24)
                                    .background(Palette.primary.opacity(0.2), in: Circle())
                                Text(step)
                            }
                        }
                    }
                }
                Section {
                    Button { occurrence.resetToOriginal() } label: {
                        Label("Réinitialiser", systemImage: "arrow.uturn.backward")
                    }
                    .disabled(!occurrence.isModified)
                    if variantStore != nil {
                        Button { saveAsNewRecipe() } label: {
                            Label("Enregistrer comme nouvelle recette", systemImage: "square.and.arrow.down")
                        }
                        .disabled(variantSavedFor == occurrence)
                    }
                    if !variantMessage.isEmpty {
                        Text(variantMessage)
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    }
                } footer: {
                    Text("Réinitialiser rend les ingrédients d'origine en conservant les portions choisies. La recette de base n'est jamais modifiée.")
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .keyboardDismissToolbar()
            .navigationTitle("Modifier pour ce repas").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        onSave(occurrence)
                        dismiss()
                    }.bold()
                    .disabled(occurrence.ingredients.isEmpty)
                }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .sheet(item: $pickerRequest) { request in
                StructuredIngredientPickerView(title: request.title,
                                               initialGrams: request.initialGrams) { snapshot in
                    if let replaceID = request.replaceID,
                       let index = occurrence.ingredients.firstIndex(where: { $0.id == replaceID }) {
                        occurrence.ingredients[index] = snapshot
                    } else {
                        occurrence.ingredients.append(snapshot)
                    }
                }
            }
            .sheet(item: $editingIngredient) { ingredient in
                StructuredIngredientQuantityEditorView(ingredient: ingredient) { updated in
                    if let index = occurrence.ingredients.firstIndex(where: { $0.id == updated.id }) {
                        occurrence.ingredients[index] = updated
                    }
                }
            }
            .sheet(isPresented: $showPaywall) { NavigationStack { PaywallView() } }
        }
    }

    func ingredientRow(_ ingredient: RecipeIngredientSnapshot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ingredient.name).font(.inter(.body, .medium))
                Text(quantityLine(ingredient))
                    .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                if let original = ingredient.originalLine,
                   original.localizedCaseInsensitiveCompare(ingredient.name) != .orderedSame {
                    Text(original).font(.inter(.caption)).foregroundStyle(Palette.muted)
                }
            }
            Spacer()
            Menu {
                Button { editingIngredient = ingredient } label: {
                    Label("Modifier la quantité", systemImage: "pencil")
                }
                Button {
                    pickerRequest = StructuredPickerRequest(
                        replaceID: ingredient.id, initialGrams: ingredient.grams,
                        title: String(localized: "Remplacer l'ingrédient"))
                } label: {
                    Label("Remplacer", systemImage: "arrow.left.arrow.right")
                }
                Button(role: .destructive) {
                    occurrence.ingredients.removeAll { $0.id == ingredient.id }
                } label: {
                    Label("Retirer", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(Palette.primary)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(String(format: String(localized: "Options pour %@"), ingredient.name))
        }
        .contentShape(Rectangle())
        .onTapGesture { editingIngredient = ingredient }
    }

    /// Quantité et macros de la ligne, grammes toujours visibles
    /// quand ils sont connus.
    func quantityLine(_ ingredient: RecipeIngredientSnapshot) -> String {
        var parts: [String] = []
        if !ingredient.quantityText.isEmpty { parts.append(ingredient.quantityText) }
        if let grams = ingredient.grams,
           !ingredient.quantityText.contains("\(Int(grams.rounded())) g") {
            parts.append("\(Int(grams.rounded())) g")
        }
        parts.append(ingredient.macros.line)
        if ingredient.isEstimated {
            parts.append(String(localized: "estimé"))
        }
        return parts.joined(separator: " · ")
    }

    /// Variante distincte dans Mes recettes : ingrédients texte
    /// reconstruits, valeurs par portion de la copie, étapes et
    /// catégorie reprises, titre suffixé. Jamais d'écrasement de la
    /// recette d'origine ; limite gratuite respectée comme pour
    /// toute nouvelle recette.
    func saveAsNewRecipe() {
        guard let store = variantStore else { return }
        if !PremiumAccess.canAddRecipe(currentCount: store.recipes.count) {
            showPaywall = true
            return
        }
        let servings = max(1, occurrence.baseServings)
        let scaleToWhole = Double(servings) / max(occurrence.portions, 0.25)
        let wholeIngredients = occurrence.ingredients.map { $0.scaled(by: scaleToWhole) }
        var variant = Recipe(
            title: String(format: String(localized: "%@ (variante)"), occurrence.title),
            servings: servings,
            ingredients: wholeIngredients.map(structuredIngredientLine),
            steps: occurrence.steps,
            m: occurrence.totalMacros.scaled(1 / max(occurrence.portions, 0.25)),
            category: occurrence.category)
        // Valeurs figées conservées quand chaque ingrédient les
        // connaît ; sinon la variante repart de ses lignes de texte.
        if wholeIngredients.allSatisfy({ $0.per100 != nil }) {
            variant.structuredIngredients = wholeIngredients
        }
        store.put(variant)
        variantSavedFor = occurrence
        variantMessage = String(format: String(localized: "Recette enregistrée : %@"), variant.title)
    }
}

/// Éditeur d'occurrence pour le planificateur : mêmes réglages que
/// la copie du journal, sans création de variante (le Store n'est
/// pas passé par ce contrat). « Enregistrer » rend l'occurrence
/// modifiée à l'appelant, « Annuler » ne change rien.
struct PlannedRecipeOccurrenceEditorView: View {
    let onSave: (RecipeOccurrence) -> Void
    private let occurrence: RecipeOccurrence

    init(occurrence: RecipeOccurrence, onSave: @escaping (RecipeOccurrence) -> Void) {
        self.occurrence = occurrence
        self.onSave = onSave
    }

    var body: some View {
        RecipeOccurrenceEditorView(occurrence: occurrence, onSave: onSave)
    }
}

/// Création manuelle de recette, page blanche : titre, portions,
/// photo et catégorie facultatives, ingrédients structurés via le
/// même sélecteur que la copie du journal (recherche, scan,
/// favoris, aliments personnalisés), étapes facultatives. Total et
/// valeurs par portion en direct ; changer les portions ne change
/// pas le total. À l'enregistrement, les valeurs des ingrédients
/// sont figées dans la recette et les lignes de texte reconstruites
/// pour l'affichage et les courses existants. Préremplissable
/// depuis un repas du journal ou un repas type.
struct ManualRecipeCreatorView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var title: String
    @State private var servings: Int
    @State private var category: String
    @State private var ingredients: [RecipeIngredientSnapshot]
    @State private var steps: [String]
    @State private var photo: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var pickerRequest: StructuredPickerRequest?
    @State private var editingIngredient: RecipeIngredientSnapshot?
    @State private var showPaywall = false

    static let categories = ["Petit déjeuner", "Plats", "Salades", "Snacks", "Desserts"]

    init(prefillTitle: String = "",
         prefillIngredients: [RecipeIngredientSnapshot] = [],
         prefillServings: Int = 2,
         prefillCategory: String? = nil,
         prefillSteps: [String] = []) {
        _title = State(initialValue: prefillTitle)
        _servings = State(initialValue: min(max(prefillServings, 1), 50))
        _category = State(initialValue: prefillCategory ?? "")
        _ingredients = State(initialValue: prefillIngredients)
        _steps = State(initialValue: prefillSteps)
    }

    var totalMacros: Macros {
        ingredients.reduce(Macros()) { $0 + $1.macros }
    }

    var perPortionMacros: Macros {
        totalMacros.scaled(1 / Double(max(1, servings)))
    }

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            && !ingredients.isEmpty
            && totalMacros.kcal > 0
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Recette") {
                    TextField("Titre de la recette", text: $title)
                    Stepper(value: $servings, in: 1...50) {
                        Text(String(localized: "Portions : \(servings)"))
                    }
                    Picker("Catégorie (facultatif)", selection: $category) {
                        Text("Sans catégorie").tag("")
                        ForEach(Self.categories, id: \.self) { name in
                            Text(LocalizedStringKey(name)).tag(name)
                        }
                    }
                }
                Section("Photo (facultatif)") {
                    if let imageData {
                        RecipeImage(data: imageData)
                            .frame(maxWidth: .infinity).frame(height: 180).clipped()
                            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                        Button("Retirer la photo", role: .destructive) { self.imageData = nil }
                    }
                    PhotosPicker(selection: $photo, matching: .images) {
                        Label(imageData == nil ? "Ajouter une photo" : "Changer la photo",
                              systemImage: "photo")
                    }
                }
                Section {
                    ForEach(ingredients) { ingredient in
                        ingredientRow(ingredient)
                    }
                    .onDelete { offsets in ingredients.remove(atOffsets: offsets) }
                    .onMove { offsets, destination in
                        ingredients.move(fromOffsets: offsets, toOffset: destination)
                    }
                    Button {
                        pickerRequest = StructuredPickerRequest(
                            replaceID: nil, initialGrams: nil,
                            title: String(localized: "Ajouter un aliment"))
                    } label: {
                        Label("Ajouter un aliment", systemImage: "plus.circle.fill")
                    }
                } header: {
                    Text("Ingrédients")
                } footer: {
                    Text("Quantités pour la recette entière. Touchez un ingrédient pour modifier sa quantité, glissez pour réordonner.")
                }
                Section("Valeurs") {
                    HStack {
                        Text("Total de la recette")
                        Spacer()
                        Text(totalMacros.lineDetailed)
                            .font(.inter(.body).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                    HStack {
                        Text("Par portion")
                        Spacer()
                        Text(perPortionMacros.lineDetailed)
                            .font(.inter(.body).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                    if ingredients.contains(where: { $0.isEstimated }) {
                        Label("Valeurs estimées", systemImage: "info.circle")
                            .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.amber)
                    }
                }
                Section {
                    ForEach(steps.indices, id: \.self) { index in
                        TextField("Étape \(index + 1)", text: $steps[index], axis: .vertical)
                    }
                    .onDelete { offsets in steps.remove(atOffsets: offsets) }
                    .onMove { offsets, destination in
                        steps.move(fromOffsets: offsets, toOffset: destination)
                    }
                    Button { steps.append("") } label: {
                        Label("Ajouter une étape", systemImage: "plus")
                    }
                } header: {
                    Text("Préparation (facultatif)")
                }
                if !canSave {
                    Section {
                        Text("Donnez un titre et ajoutez au moins un aliment pour enregistrer la recette.")
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .keyboardDismissToolbar()
            .navigationTitle("Créer manuellement").navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") { save() }.bold().disabled(!canSave)
                }
                ToolbarItem(placement: .topBarTrailing) { EditButton() }
            }
            .sheet(item: $pickerRequest) { request in
                StructuredIngredientPickerView(title: request.title,
                                               initialGrams: request.initialGrams) { snapshot in
                    if let replaceID = request.replaceID,
                       let index = ingredients.firstIndex(where: { $0.id == replaceID }) {
                        ingredients[index] = snapshot
                    } else {
                        ingredients.append(snapshot)
                    }
                }
            }
            .sheet(item: $editingIngredient) { ingredient in
                StructuredIngredientQuantityEditorView(ingredient: ingredient) { updated in
                    if let index = ingredients.firstIndex(where: { $0.id == updated.id }) {
                        ingredients[index] = updated
                    }
                }
            }
            .sheet(isPresented: $showPaywall) { NavigationStack { PaywallView() } }
            .onChange(of: photo) { _, item in
                Task {
                    if let data = try? await item?.loadTransferable(type: Data.self),
                       let image = UIImage(data: data) {
                        imageData = image.resized(900).jpegData(compressionQuality: 0.8)
                    }
                }
            }
        }
    }

    func ingredientRow(_ ingredient: RecipeIngredientSnapshot) -> some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(ingredient.name).font(.inter(.body, .medium))
                Text(quantityLine(ingredient))
                    .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
            }
            Spacer()
            Menu {
                Button { editingIngredient = ingredient } label: {
                    Label("Modifier la quantité", systemImage: "pencil")
                }
                Button {
                    pickerRequest = StructuredPickerRequest(
                        replaceID: ingredient.id, initialGrams: ingredient.grams,
                        title: String(localized: "Remplacer l'ingrédient"))
                } label: {
                    Label("Remplacer", systemImage: "arrow.left.arrow.right")
                }
                Button(role: .destructive) {
                    ingredients.removeAll { $0.id == ingredient.id }
                } label: {
                    Label("Retirer", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .foregroundStyle(Palette.primary)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .accessibilityLabel(String(format: String(localized: "Options pour %@"), ingredient.name))
        }
        .contentShape(Rectangle())
        .onTapGesture { editingIngredient = ingredient }
    }

    func quantityLine(_ ingredient: RecipeIngredientSnapshot) -> String {
        var parts: [String] = []
        if !ingredient.quantityText.isEmpty { parts.append(ingredient.quantityText) }
        if let grams = ingredient.grams,
           !ingredient.quantityText.contains("\(Int(grams.rounded())) g") {
            parts.append("\(Int(grams.rounded())) g")
        }
        parts.append(ingredient.macros.line)
        if ingredient.isEstimated {
            parts.append(String(localized: "estimé"))
        }
        return parts.joined(separator: " · ")
    }

    func save() {
        guard canSave else { return }
        // Même limite gratuite que les autres parcours de création.
        if !PremiumAccess.canAddRecipe(currentCount: store.recipes.count) {
            showPaywall = true
            return
        }
        var recipe = Recipe(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            servings: servings,
            ingredients: ingredients.map(structuredIngredientLine),
            steps: steps.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
                .filter { !$0.isEmpty },
            m: perPortionMacros,
            category: category.isEmpty ? nil : category)
        recipe.structuredIngredients = ingredients
        if let imageData {
            recipe.imageFile = Store.saveRecipeImage(imageData, for: recipe.id)
        }
        store.put(recipe)
        dismiss()
    }
}

