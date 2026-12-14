import SwiftUI

/// Découverte de recettes via TheMealDB (API officielle, clé de test « 1 »).
/// Recettes et photos : TheMealDB — https://www.themealdb.com
/// À l'import, la recette est traduite en français et convertie en unités
/// métriques par l'IA, avec estimation des macros par portion.
struct MealDBMeal: Decodable, Identifiable {
    let idMeal: String
    let strMeal: String
    let strMealThumb: String?
    let strCategory: String?
    let strArea: String?
    let strInstructions: String?
    let strSource: String?
    var id: String { idMeal }
    var ingredients: [String] {
        // Les champs strIngredient1...20 / strMeasure1...20 sont lus via le
        // dictionnaire brut dans MealDB.fetch ; ici on expose la liste parsée.
        parsedIngredients
    }
    var parsedIngredients: [String] = []
    var pairs: [(measure: String, ingredient: String)] = []
    enum CodingKeys: String, CodingKey {
        case idMeal, strMeal, strMealThumb, strCategory, strArea, strInstructions, strSource
    }
}

enum MealDB {
    static let base = "https://www.themealdb.com/api/json/v1/1"
    /// Catégories TheMealDB (EN) avec libellé français.
    static let categories: [(en: String, fr: String)] = [
        ("Beef", "Bœuf"), ("Chicken", "Poulet"), ("Seafood", "Poissons"),
        ("Vegetarian", "Végétarien"), ("Vegan", "Vegan"), ("Pasta", "Pâtes"),
        ("Breakfast", "Petit déjeuner"), ("Dessert", "Desserts"),
        ("Lamb", "Agneau"), ("Pork", "Porc"), ("Side", "Accompagnements"),
        ("Starter", "Entrées"), ("Soup", "Soupes"), ("Salad", "Salades"),
    ]
    static func frCategory(_ en: String?) -> String {
        switch en {
        case "Breakfast": return "Petit déjeuner"
        case "Dessert": return "Desserts"
        case "Salad": return "Salades"
        case "Starter", "Side": return "Snacks"
        default: return "Plats"
        }
    }
    static func fetch(_ path: String) async -> [MealDBMeal] {
        guard let url = URL(string: base + path),
              let data = try? await URLSession.shared.data(from: url).0,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let meals = obj["meals"] as? [[String: Any]] else { return [] }
        return meals.compactMap { m in
            guard let id = m["idMeal"] as? String, let name = m["strMeal"] as? String else { return nil }
            var meal = MealDBMeal(idMeal: id, strMeal: name,
                                  strMealThumb: m["strMealThumb"] as? String,
                                  strCategory: m["strCategory"] as? String,
                                  strArea: m["strArea"] as? String,
                                  strInstructions: m["strInstructions"] as? String,
                                  strSource: m["strSource"] as? String)
            var ings: [String] = []
            var pairs: [(measure: String, ingredient: String)] = []
            for i in 1...20 {
                let ing = (m["strIngredient\(i)"] as? String ?? "").trimmingCharacters(in: .whitespaces)
                let mea = (m["strMeasure\(i)"] as? String ?? "").trimmingCharacters(in: .whitespaces)
                if !ing.isEmpty { ings.append(mea.isEmpty ? ing : "\(mea) \(ing)"); pairs.append((mea, ing)) }
            }
            meal.parsedIngredients = ings
            meal.pairs = pairs
            return meal
        }
    }
    static func search(_ q: String) async -> [MealDBMeal] {
        let enc = q.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? q
        return await fetch("/search.php?s=\(enc)")
    }
    static func byCategory(_ en: String) async -> [MealDBMeal] {
        await fetch("/filter.php?c=\(en)")
    }
    static func lookup(_ id: String) async -> MealDBMeal? {
        await fetch("/lookup.php?i=\(id)").first
    }
}

struct DiscoverView: View {
    @Environment(\.dismiss) var dismiss
    @State private var q = ""
    @State private var category = "Chicken"
    @State private var meals: [MealDBMeal] = []
    @State private var loading = false
    @State private var selected: MealDBMeal?
    @State private var titlesFR: [String: String] = [:]
    @State private var area = ""
    static let areas: [(en: String, fr: String)] = [
        ("", "Toutes cuisines"), ("French", "Française"), ("Italian", "Italienne"),
        ("Mexican", "Mexicaine"), ("Indian", "Indienne"), ("Japanese", "Japonaise"),
        ("Chinese", "Chinoise"), ("American", "Américaine"), ("Thai", "Thaïlandaise"),
        ("Spanish", "Espagnole"), ("Greek", "Grecque"), ("Moroccan", "Marocaine"),
    ]
    let cols = [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 14) {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(MealDB.categories, id: \.en) { c in
                                Button(c.fr) { category = c.en; q = "" }
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(category == c.en && q.isEmpty ? Color.green : Color(.secondarySystemGroupedBackground), in: Capsule())
                                    .foregroundStyle(category == c.en && q.isEmpty ? .white : .primary)
                            }
                        }.padding(.horizontal)
                    }
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(Self.areas, id: \.en) { a in
                                Button(a.fr) { area = a.en; q = "" }
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(area == a.en && q.isEmpty ? Color.orange : Color(.secondarySystemGroupedBackground), in: Capsule())
                                    .foregroundStyle(area == a.en && q.isEmpty ? .white : .primary)
                            }
                            Button { meals.shuffle() } label: {
                                Label("Mélanger", systemImage: "shuffle")
                                    .font(.subheadline.weight(.medium))
                                    .padding(.horizontal, 14).padding(.vertical, 7)
                                    .background(Color(.secondarySystemGroupedBackground), in: Capsule())
                            }
                        }.padding(.horizontal)
                    }
                    if loading {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
                    } else if meals.isEmpty {
                        ContentUnavailableView("Aucune recette trouvée", systemImage: "magnifyingglass",
                            description: Text("Essayez « poulet », « pâtes », « gâteau »…"))
                            .padding(.top, 30)
                    } else {
                        LazyVGrid(columns: cols, spacing: 14) {
                            ForEach(meals) { meal in
                                Button { selected = meal } label: { discoverCard(meal) }
                                    .buttonStyle(.plain)
                            }
                        }.padding(.horizontal)
                    }
                    Text("Recettes et photos : TheMealDB (themealdb.com). À l'ajout, la recette est traduite en français avec macros estimées.")
                        .font(.caption).foregroundStyle(.secondary).padding(.horizontal)
                }.padding(.vertical)
            }
            .navigationTitle("Découverte")
            .searchable(text: $q, prompt: "Rechercher : poulet, pâtes, gâteau…")
            .onSubmit(of: .search) { Task { await runSearch() } }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .task(id: category + area) { if q.isEmpty { await loadCategory() } }
            .sheet(item: $selected) { meal in DiscoverDetail(meal: meal) }
        }
    }

    func discoverCard(_ meal: MealDBMeal) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            AsyncImage(url: URL(string: meal.strMealThumb ?? "")) { phase in
                if let img = phase.image { img.resizable().scaledToFill() }
                else { LinearGradient(colors: [.green.opacity(0.35), .mint.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing)
                    .overlay { Image(systemName: "fork.knife").foregroundStyle(.white.opacity(0.85)) } }
            }.frame(maxWidth: .infinity).frame(height: 120).clipped()
            Text(titlesFR[meal.strMeal] ?? meal.strMeal).font(.system(.subheadline, design: .rounded).weight(.semibold))
                .lineLimit(2).multilineTextAlignment(.leading).padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
    }

    func loadCategory() async {
        loading = true
        meals = area.isEmpty ? await MealDB.byCategory(category)
                             : await MealDB.fetch("/filter.php?a=\(area)")
        loading = false
        titlesFR.merge(await Translator.translateList(meals.map(\.strMeal))) { _, new in new }
    }
    func runSearch() async {
        guard !q.trimmingCharacters(in: .whitespaces).isEmpty else { await loadCategory(); return }
        loading = true
        let en = await Translator.translate(q, from: "fr", to: "en")
        meals = await MealDB.search(en)
        if meals.isEmpty { meals = await MealDB.search(q) }
        loading = false
        titlesFR.merge(await Translator.translateList(meals.map(\.strMeal))) { _, new in new }
    }
}

struct DiscoverDetail: View {
    let meal: MealDBMeal
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var full: MealDBMeal?
    @State private var titleFR = ""
    @State private var ingredientsFR: [String] = []
    @State private var stepsFR: [String] = []
    @State private var servings = 4
    @State private var importing = false
    @State private var message: String?

    var shown: MealDBMeal { full ?? meal }
    var macrosTotal: Macros { MacroEstimator.total(pairs: shown.pairs) }
    var perServing: Macros {
        let t = macrosTotal, n = Double(max(1, servings))
        return Macros(kcal: t.kcal / n, p: t.p / n, l: t.l / n, g: t.g / n)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AsyncImage(url: URL(string: shown.strMealThumb ?? "")) { phase in
                        if let img = phase.image { img.resizable().scaledToFill() }
                        else { Color(.secondarySystemGroupedBackground) }
                    }.frame(maxWidth: .infinity).frame(height: 240).clipped()
                    VStack(alignment: .leading, spacing: 12) {
                        Text(titleFR.isEmpty ? shown.strMeal : titleFR).font(.title2.bold())
                        if ingredientsFR.isEmpty {
                            HStack { ProgressView(); Text("Traduction en français…").foregroundStyle(.secondary) }
                        } else {
                            // Macros estimées localement (CIQUAL), sans IA.
                            VStack(alignment: .leading, spacing: 8) {
                                Stepper("Pour \(servings) personne\(servings > 1 ? "s" : "")", value: $servings, in: 1...12)
                                HStack(spacing: 16) {
                                    macroCol("Calories", "\(Int(perServing.kcal)) kcal")
                                    macroCol("Protéines", "\(Int(perServing.p)) g")
                                    macroCol("Lipides", "\(Int(perServing.l)) g")
                                    macroCol("Glucides", "\(Int(perServing.g)) g")
                                }
                                Text("Macros estimées par portion, calculées depuis les ingrédients (base CIQUAL).")
                                    .font(.caption).foregroundStyle(.secondary)
                            }
                            .padding(14)
                            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                            Text("Ingrédients").font(.headline)
                            ForEach(ingredientsFR, id: \.self) { Text("• \($0)") }
                            Text("Préparation").font(.headline).padding(.top, 4)
                            ForEach(Array(stepsFR.enumerated()), id: \.offset) { i, s in
                                Text("\(i + 1). \(s)")
                            }
                        }
                        Button { Task { await importRecipe() } } label: {
                            HStack {
                                if importing { ProgressView() }
                                Label("Ajouter à mes recettes", systemImage: "plus.circle.fill")
                            }.frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                        .disabled(importing || ingredientsFR.isEmpty)
                        Text("Recette et photo : TheMealDB. Traduction automatique, macros estimées.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(.horizontal)
                }.padding(.bottom)
            }
            .navigationTitle("Recette").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .task { await loadAndTranslate() }
            .alert("Découverte", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { if message?.hasPrefix("Recette ajoutée") == true { dismiss() } }
            } message: { Text(message ?? "") }
        }
    }

    func macroCol(_ label: String, _ value: String) -> some View {
        VStack(spacing: 2) {
            Text(value).font(.headline.monospacedDigit())
            Text(label).font(.caption).foregroundStyle(.secondary)
        }.frame(maxWidth: .infinity)
    }

    func loadAndTranslate() async {
        if full == nil { full = await MealDB.lookup(meal.idMeal) }
        servings = MacroEstimator.estimatedServings(pairs: shown.pairs)
        titleFR = await Translator.translate(shown.strMeal)
        ingredientsFR = await Translator.translateList(shown.ingredients).values.isEmpty
            ? shown.ingredients
            : shown.ingredients.map { Translator.cached($0) ?? $0 }
        let instr = shown.strInstructions ?? ""
        let translated = await Translator.translate(instr)
        stepsFR = translated.split(separator: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        if stepsFR.isEmpty { stepsFR = [translated] }
    }

    func importRecipe() async {
        importing = true
        defer { importing = false }
        var imgData: Data?
        if let u = URL(string: shown.strMealThumb ?? ""),
           let raw = try? await URLSession.shared.data(from: u).0 {
            imgData = UIImage(data: raw)?.resized(900).jpegData(compressionQuality: 0.8)
        }
        let r = Recipe(title: titleFR.isEmpty ? shown.strMeal : titleFR,
                       servings: servings,
                       ingredients: ingredientsFR, steps: stepsFR,
                       m: perServing, image: imgData, url: shown.strSource,
                       category: MealDB.frCategory(shown.strCategory))
        store.put(r)
        message = "Recette ajoutée à vos recettes : \(r.title)"
    }
}
