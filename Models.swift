import SwiftUI

enum Meal: String, Codable, CaseIterable, Identifiable {
    case breakfast, lunch, snack, dinner
    var id: String { rawValue }
    var title: String {
        switch self {
        case .breakfast: return "Petit-déjeuner"
        case .lunch: return "Déjeuner"
        case .snack: return "Collation"
        case .dinner: return "Dîner"
        }
    }
    var icon: String {
        switch self {
        case .breakfast: return "sunrise.fill"
        case .lunch: return "sun.max.fill"
        case .snack: return "leaf.fill"
        case .dinner: return "moon.stars.fill"
        }
    }
    var color: Color {
        switch self {
        case .breakfast: return .orange
        case .lunch: return .yellow
        case .snack: return .green
        case .dinner: return .indigo
        }
    }
}

struct Macros: Codable, Hashable {
    var kcal = 0.0, p = 0.0, l = 0.0, g = 0.0
    static func + (a: Macros, b: Macros) -> Macros { Macros(kcal: a.kcal + b.kcal, p: a.p + b.p, l: a.l + b.l, g: a.g + b.g) }
    func scaled(_ f: Double) -> Macros { Macros(kcal: kcal * f, p: p * f, l: l * f, g: g * f) }
    var line: String { "\(Int(kcal.rounded())) kcal · P \(Int(p.rounded())) · L \(Int(l.rounded())) · G \(Int(g.rounded()))" }
}

struct Entry: Codable, Identifiable {
    var id = UUID()
    var date: Date
    var meal: Meal
    var name: String
    var detail: String
    var m: Macros
    var source: String
}

struct Recipe: Codable, Identifiable {
    var id = UUID()
    var title: String
    var servings: Int
    var ingredients: [String]
    var steps: [String]
    var m: Macros
    var image: Data?
    /// Nom du fichier image dans Documents/recipe-images (remplace le Data embarqué dans le JSON).
    var imageFile: String?
    var url: String?

    /// Données de l'image : lue depuis le fichier si présent, sinon depuis l'ancien champ embarqué.
    var imageData: Data? {
        if let f = imageFile {
            let url = Store.recipeImagesDir.appending(path: f)
            if let d = try? Data(contentsOf: url) { return d }
        }
        return image
    }
    var cooked = 0
    var lastCooked: Date?
    var created = Date()
}

struct Cand: Identifiable {
    let id = UUID()
    var name: String
    var detail: String
    var m: Macros
    var source: String
}

/// Aliment créé par l'utilisateur (valeurs pour 100 g).
struct CustomFood: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var per100: Macros
}

/// Aliment mis en favori. `m` correspond à la quantité décrite par `detail`
/// (« 100 g » pour un aliment de base, ou la portion d'une entrée récente).
struct FavFood: Codable, Identifiable, Hashable {
    var id = UUID()
    var name: String
    var detail: String
    var m: Macros
    var source: String
}

@Observable final class Store {
    var entries: [Entry] = []
    var recipes: [Recipe] = []
    var goal = Macros(kcal: 2200, p: 140, l: 70, g: 250)
    var customFoods: [CustomFood] = []
    var favorites: [FavFood] = []

    /// Les nouveaux champs sont lus avec `decodeIfPresent` : un `assiette.json`
    /// écrit par une ancienne version (sans `customFoods` ni `favorites`) se
    /// charge quand même, avec des listes vides. Aucune donnée existante perdue.
    private struct Snap: Codable {
        var entries: [Entry]
        var recipes: [Recipe]
        var goal: Macros
        var customFoods: [CustomFood]
        var favorites: [FavFood]

        enum CodingKeys: String, CodingKey { case entries, recipes, goal, customFoods, favorites }

        init(entries: [Entry], recipes: [Recipe], goal: Macros, customFoods: [CustomFood] = [], favorites: [FavFood] = []) {
            self.entries = entries; self.recipes = recipes; self.goal = goal
            self.customFoods = customFoods; self.favorites = favorites
        }

        init(from decoder: Decoder) throws {
            let c = try decoder.container(keyedBy: CodingKeys.self)
            entries = try c.decode([Entry].self, forKey: .entries)
            recipes = try c.decode([Recipe].self, forKey: .recipes)
            goal = try c.decode(Macros.self, forKey: .goal)
            customFoods = try c.decodeIfPresent([CustomFood].self, forKey: .customFoods) ?? []
            favorites = try c.decodeIfPresent([FavFood].self, forKey: .favorites) ?? []
        }
    }
    private static let url = URL.documentsDirectory.appending(path: "assiette.json")
    static let recipeImagesDir = URL.documentsDirectory.appending(path: "recipe-images")

    init() {
        Keychain.migrateFromUserDefaultsIfNeeded()
        Ciqual.load()
        if let d = try? Data(contentsOf: Self.url), let s = try? JSONDecoder().decode(Snap.self, from: d) {
            entries = s.entries; recipes = s.recipes; goal = s.goal
            customFoods = s.customFoods; favorites = s.favorites
        }
        migrateRecipeImages()
    }

    /// Écrit une image de recette dans Documents/recipe-images/<id>.jpg, renvoie le nom de fichier.
    static func saveRecipeImage(_ data: Data, for id: UUID) -> String? {
        let name = "\(id.uuidString).jpg"
        try? FileManager.default.createDirectory(at: recipeImagesDir, withIntermediateDirectories: true)
        let url = recipeImagesDir.appending(path: name)
        guard (try? data.write(to: url, options: .atomic)) != nil else { return nil }
        return name
    }

    /// Migration, une seule fois : les images encore embarquées dans le JSON sont
    /// écrites en fichiers, puis le champ image est vidé et le journal sauvegardé.
    private func migrateRecipeImages() {
        var changed = false
        for i in recipes.indices {
            guard recipes[i].imageFile == nil, let d = recipes[i].image else { continue }
            if let name = Self.saveRecipeImage(d, for: recipes[i].id) {
                recipes[i].imageFile = name
                recipes[i].image = nil
                changed = true
            }
        }
        if changed { save() }
    }
    func save() {
        if let d = try? JSONEncoder().encode(Snap(entries: entries, recipes: recipes, goal: goal, customFoods: customFoods, favorites: favorites)) {
            try? d.write(to: Self.url, options: .atomic)
        }
    }

    // MARK: - Aliments personnalisés

    func addCustomFood(_ f: CustomFood) {
        customFoods.append(f)
        customFoods.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        save()
    }
    func removeCustomFood(_ id: UUID) { customFoods.removeAll { $0.id == id }; save() }

    // MARK: - Favoris

    func isFavorite(name: String, source: String) -> Bool {
        favorites.contains { $0.name == name && $0.source == source }
    }
    func toggleFavorite(_ f: FavFood) {
        if let i = favorites.firstIndex(where: { $0.name == f.name && $0.source == f.source }) {
            favorites.remove(at: i)
        } else {
            favorites.append(f)
        }
        save()
    }
    func removeFavorite(_ id: UUID) { favorites.removeAll { $0.id == id }; save() }
    func list(_ day: Date, _ meal: Meal) -> [Entry] {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) && $0.meal == meal }
    }
    func total(_ day: Date, _ meal: Meal? = nil) -> Macros {
        entries.filter { Calendar.current.isDate($0.date, inSameDayAs: day) && (meal == nil || $0.meal == meal) }
            .reduce(Macros()) { $0 + $1.m }
    }
    func add(_ e: Entry) {
        entries.append(e); save()
        // Apple Santé (si activé) : le repas est aussi écrit dans Santé.
        if UserDefaults.standard.bool(forKey: "healthSyncEnabled") {
            Task { await HealthKitManager.shared.save(e) }
        }
    }
    func remove(_ ids: [UUID]) { entries.removeAll { ids.contains($0.id) }; save() }
    func put(_ r: Recipe) {
        if let i = recipes.firstIndex(where: { $0.id == r.id }) { recipes[i] = r } else { recipes.insert(r, at: 0) }
        save()
    }
    func drop(_ id: UUID) { recipes.removeAll { $0.id == id }; save() }
}

func frDate(_ d: Date, _ f: String) -> String {
    let x = DateFormatter(); x.locale = Locale(identifier: "fr_FR"); x.dateFormat = f
    let s = x.string(from: d)
    return s.prefix(1).uppercased() + s.dropFirst()
}

extension UIImage {
    func resized(_ m: CGFloat) -> UIImage {
        let k = min(1, m / max(size.width, size.height))
        let s = CGSize(width: size.width * k, height: size.height * k)
        let f = UIGraphicsImageRendererFormat(); f.scale = 1
        return UIGraphicsImageRenderer(size: s, format: f).image { _ in draw(in: CGRect(origin: .zero, size: s)) }
    }
}

extension View {
    func card(_ r: CGFloat = 22) -> some View {
        background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: r, style: .continuous))
    }
}
