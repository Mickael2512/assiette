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
            for i in 1...20 {
                let ing = (m["strIngredient\(i)"] as? String ?? "").trimmingCharacters(in: .whitespaces)
                let mea = (m["strMeasure\(i)"] as? String ?? "").trimmingCharacters(in: .whitespaces)
                if !ing.isEmpty { ings.append(mea.isEmpty ? ing : "\(mea) \(ing)") }
            }
            meal.parsedIngredients = ings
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
                    if loading {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
                    } else if meals.isEmpty {
                        ContentUnavailableView("Aucune recette trouvée", systemImage: "magnifyingglass",
                            description: Text("La recherche se fait en anglais : essayez « chicken », « pasta », « cake »…"))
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
            .searchable(text: $q, prompt: "Rechercher (en anglais) : chicken, pasta…")
            .onSubmit(of: .search) { Task { await runSearch() } }
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .task(id: category) { if q.isEmpty { await loadCategory() } }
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
            Text(meal.strMeal).font(.system(.subheadline, design: .rounded).weight(.semibold))
                .lineLimit(2).multilineTextAlignment(.leading).padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .shadow(color: .black.opacity(0.06), radius: 8, y: 3)
    }

    func loadCategory() async {
        loading = true
        meals = await MealDB.byCategory(category)
        loading = false
    }
    func runSearch() async {
        guard !q.trimmingCharacters(in: .whitespaces).isEmpty else { await loadCategory(); return }
        loading = true
        meals = await MealDB.search(q)
        loading = false
    }
}

struct DiscoverDetail: View {
    let meal: MealDBMeal
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var full: MealDBMeal?
    @State private var importing = false
    @State private var message: String?

    var shown: MealDBMeal { full ?? meal }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AsyncImage(url: URL(string: shown.strMealThumb ?? "")) { phase in
                        if let img = phase.image { img.resizable().scaledToFill() }
                        else { Color(.secondarySystemGroupedBackground) }
                    }.frame(maxWidth: .infinity).frame(height: 240).clipped()
                    VStack(alignment: .leading, spacing: 12) {
                        Text(shown.strMeal).font(.title2.bold())
                        if let area = shown.strArea, let cat = shown.strCategory {
                            Text("\(cat) · \(area)").font(.subheadline).foregroundStyle(.secondary)
                        }
                        if shown.ingredients.isEmpty {
                            ProgressView()
                        } else {
                            Text("Ingrédients").font(.headline)
                            ForEach(shown.ingredients, id: \.self) { Text("• \($0)") }
                            Text("Préparation").font(.headline).padding(.top, 4)
                            Text(shown.strInstructions ?? "").font(.body)
                        }
                        Button { Task { await importRecipe() } } label: {
                            HStack {
                                if importing { ProgressView() }
                                Label("Traduire et ajouter à mes recettes", systemImage: "plus.circle.fill")
                            }.frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent).controlSize(.large)
                        .disabled(importing || shown.ingredients.isEmpty)
                        Text("Recette et photo : TheMealDB. La traduction et les macros sont estimées par l'IA.")
                            .font(.caption).foregroundStyle(.secondary)
                    }.padding(.horizontal)
                }.padding(.bottom)
            }
            .navigationTitle("Recette").navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            .task { if full == nil { full = await MealDB.lookup(meal.idMeal) } }
            .alert("Découverte", isPresented: Binding(get: { message != nil }, set: { if !$0 { message = nil } })) {
                Button("OK") { if message?.hasPrefix("Recette ajoutée") == true { dismiss() } }
            } message: { Text(message ?? "") }
        }
    }

    func importRecipe() async {
        importing = true
        defer { importing = false }
        let src = """
        Titre : \(shown.strMeal)
        Ingrédients :
        \(shown.ingredients.joined(separator: "\n"))
        Préparation :
        \(shown.strInstructions ?? "")
        """
        let prompt = "Traduis cette recette en français, convertis toutes les quantités en unités métriques (g, ml, c. à café, c. à soupe), sans rien inventer. " + Importer.fmt + "\n\n" + src
        do {
            let dto = try await AI.json(RecipeDTO.self, prompt: prompt)
            guard dto.error == nil, let title = dto.title, !(dto.ingredients ?? []).isEmpty else {
                message = dto.error ?? "Traduction impossible, réessayez."
                return
            }
            var imgData: Data?
            if let u = URL(string: shown.strMealThumb ?? ""),
               let raw = try? await URLSession.shared.data(from: u).0 {
                imgData = UIImage(data: raw)?.resized(900).jpegData(compressionQuality: 0.8)
            }
            let r = Recipe(title: title, servings: max(1, dto.servings ?? 2),
                           ingredients: dto.ingredients ?? [], steps: dto.steps ?? [],
                           m: Macros(kcal: dto.kcal ?? 0, p: dto.p ?? 0, l: dto.l ?? 0, g: dto.g ?? 0),
                           image: imgData, url: shown.strSource,
                           category: MealDB.frCategory(shown.strCategory))
            store.put(r)
            message = "Recette ajoutée à vos recettes : \(title)"
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? "Traduction impossible, réessayez."
        }
    }
}
