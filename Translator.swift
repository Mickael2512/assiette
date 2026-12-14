import Foundation

/// Traduction EN -> FR sans crédits IA, via MyMemory (gratuit, sans clé),
/// avec cache persistant : chaque texte n'est traduit qu'une seule fois.
enum Translator {
    private static let file = URL.documentsDirectory.appending(path: "translations-v2.json")
    private static var cache: [String: String] = {
        (try? Data(contentsOf: file)).flatMap { try? JSONDecoder().decode([String: String].self, from: $0) } ?? [:]
    }()
    private static func save() {
        if let d = try? JSONEncoder().encode(cache) { try? d.write(to: file) }
    }
    static func cached(_ s: String) -> String? { cache[s] }

    static func translate(_ s: String, from: String = "en", to: String = "fr") async -> String {
        let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { return s }
        if let c = cache[t] { return c }
        // MyMemory limite chaque requête (~500 caractères) : découpage en phrases.
        var chunks: [String] = []
        var cur = ""
        for part in t.split(separator: "\n", omittingEmptySubsequences: false) {
            let line = String(part)
            if cur.count + line.count > 1400, !cur.isEmpty { chunks.append(cur); cur = "" }
            cur += (cur.isEmpty ? "" : "\n") + line
            while cur.count > 1500 {
                let cut = cur.index(cur.startIndex, offsetBy: 1500)
                chunks.append(String(cur[..<cut])); cur = String(cur[cut...])
            }
        }
        if !cur.isEmpty { chunks.append(cur) }
        var out: [String] = []
        for chunk in chunks {
            out.append(await translateChunk(chunk, from: from, to: to) ?? chunk)
        }
        let result = out.joined(separator: "\n")
        if result != t { cache[t] = result; save() }
        return result
    }

    private static func translateChunk(_ s: String, from: String, to: String) async -> String? {
        if let g = await googleChunk(s, from: from, to: to) { return g }
        var comps = URLComponents(string: "https://api.mymemory.translated.net/get")!
        comps.queryItems = [URLQueryItem(name: "q", value: s),
                            URLQueryItem(name: "langpair", value: "\(from)|\(to)")]
        guard let url = comps.url,
              let data = try? await URLSession.shared.data(from: url).0,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let rd = obj["responseData"] as? [String: Any],
              let text = rd["translatedText"] as? String,
              !text.uppercased().contains("MYMEMORY WARNING"),
              !text.uppercased().contains("INVALID") else { return nil }
        return text
    }

    /// Google Traduction via son endpoint public : qualité nettement
    /// supérieure à MyMemory, gratuit, sans clé.
    private static func googleChunk(_ s: String, from: String, to: String) async -> String? {
        var comps = URLComponents(string: "https://translate.googleapis.com/translate_a/single")!
        comps.queryItems = [URLQueryItem(name: "client", value: "gtx"),
                            URLQueryItem(name: "sl", value: from),
                            URLQueryItem(name: "tl", value: to),
                            URLQueryItem(name: "dt", value: "t"),
                            URLQueryItem(name: "q", value: s)]
        guard let url = comps.url,
              let data = try? await URLSession.shared.data(from: url).0,
              let arr = try? JSONSerialization.jsonObject(with: data) as? [Any],
              let segments = arr.first as? [[Any]] else { return nil }
        let text = segments.compactMap { $0.first as? String }.joined()
        return text.isEmpty ? nil : text
    }

    /// Traduit une liste en appels groupés (séparateur « ||| ») : beaucoup
    /// plus rapide qu'un appel par texte. Cache respecté.
    static func translateList(_ items: [String]) async -> [String: String] {
        var out: [String: String] = [:]
        var missing: [String] = []
        for item in items {
            if let c = cache[item] { out[item] = c } else { missing.append(item) }
        }
        var i = 0
        while i < missing.count {
            var batch: [String] = []
            var size = 0
            while i < missing.count, size + missing[i].count < 1200 {
                batch.append(missing[i]); size += missing[i].count + 5; i += 1
            }
            let joined = batch.joined(separator: "\n|||\n")
            let translated = await translate(joined)
            let parts = translated.components(separatedBy: "|||").map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            if parts.count == batch.count {
                for (orig, fr) in zip(batch, parts) {
                    out[orig] = fr; cache[orig] = fr
                }
                save()
            } else {
                for orig in batch { out[orig] = await translate(orig) }
            }
        }
        return out
    }
}

/// Estimation locale des macros d'une recette TheMealDB : quantités converties
/// en grammes, ingrédients anglais reliés à la base CIQUAL embarquée.
/// Aucun appel IA, aucun réseau. Estimation indicative par portion.
enum MacroEstimator {
    /// Ingrédient anglais -> recherche CIQUAL française.
    static let map: [(en: String, fr: String)] = [
        ("chicken breast", "poulet, filet"), ("chicken", "poulet"), ("beef", "bœuf"),
        ("ground beef", "bœuf haché"), ("minced beef", "bœuf haché"), ("pork", "porc"),
        ("lamb", "agneau"), ("salmon", "saumon"), ("tuna", "thon"), ("cod", "cabillaud"),
        ("shrimp", "crevette"), ("prawn", "crevette"), ("egg", "œuf"), ("milk", "lait entier"),
        ("butter", "beurre"), ("olive oil", "huile d'olive"), ("oil", "huile"),
        ("flour", "farine de blé"), ("sugar", "sucre"), ("rice", "riz blanc, cuit"),
        ("pasta", "pâtes, cuites"), ("spaghetti", "pâtes, cuites"), ("noodle", "pâtes, cuites"),
        ("potato", "pomme de terre"), ("onion", "oignon"), ("garlic", "ail"),
        ("tomato", "tomate"), ("carrot", "carotte"), ("pepper", "poivron"),
        ("cheese", "fromage"), ("parmesan", "parmesan"), ("mozzarella", "mozzarella"),
        ("cream", "crème fraîche"), ("yogurt", "yaourt"), ("yoghurt", "yaourt"),
        ("lemon", "citron"), ("lime", "citron vert"), ("apple", "pomme"),
        ("banana", "banane"), ("chocolate", "chocolat noir"), ("cocoa", "cacao"),
        ("honey", "miel"), ("bread", "pain"), ("bacon", "bacon"), ("ham", "jambon"),
        ("sausage", "saucisse"), ("mushroom", "champignon"), ("spinach", "épinard"),
        ("broccoli", "brocoli"), ("cauliflower", "chou-fleur"), ("courgette", "courgette"),
        ("zucchini", "courgette"), ("aubergine", "aubergine"), ("eggplant", "aubergine"),
        ("cucumber", "concombre"), ("lettuce", "laitue"), ("avocado", "avocat"),
        ("beans", "haricot"), ("lentil", "lentille"), ("chickpea", "pois chiche"),
        ("peas", "petit pois"), ("corn", "maïs"), ("celery", "céleri"), ("leek", "poireau"),
        ("ginger", "gingembre"), ("chilli", "piment"), ("chili", "piment"),
        ("soy sauce", "sauce soja"), ("vinegar", "vinaigre"), ("mustard", "moutarde"),
        ("mayonnaise", "mayonnaise"), ("ketchup", "ketchup"), ("coconut milk", "lait de coco"),
        ("almond", "amande"), ("walnut", "noix"), ("peanut", "cacahuète"),
        ("oats", "flocon d'avoine"), ("quinoa", "quinoa"), ("couscous", "couscous"),
        ("tortilla", "tortilla"), ("pastry", "pâte feuilletée"), ("biscuit", "biscuit"),
        ("strawberr", "fraise"), ("blueberr", "myrtille"), ("raspberr", "framboise"),
        ("orange", "orange"), ("pear", "poire"), ("peach", "pêche"), ("mango", "mangue"),
        ("pineapple", "ananas"), ("raisin", "raisin sec"), ("wine", "vin"),
        ("stock", "bouillon"), ("broth", "bouillon"), ("water", "eau"),
        ("salt", "sel"), ("cinnamon", "cannelle"), ("vanilla", "vanille"),
        ("curry", "curry"), ("paprika", "paprika"), ("cumin", "cumin"),
        ("basil", "basilic"), ("parsley", "persil"), ("coriander", "coriandre"),
        ("mint", "menthe"), ("thyme", "thym"), ("rosemary", "romarin"),
    ]

    /// Grammes estimés depuis une mesure anglaise (« 2 tbsp », « 400g », « 1 cup »…).
    static func grams(measure: String, ingredient: String) -> Double {
        let m = measure.lowercased()
        var qty = 1.0
        let numStr = m.prefix { $0.isNumber || $0 == "." || $0 == "/" || $0 == " " }
            .trimmingCharacters(in: .whitespaces)
        if numStr.contains("/") {
            let parts = numStr.split(separator: " ")
            qty = parts.reduce(0) { acc, p in
                if p.contains("/") {
                    let f = p.split(separator: "/")
                    return acc + ((Double(f.first ?? "0") ?? 0) / max(1, Double(f.last ?? "1") ?? 1))
                }
                return acc + (Double(p) ?? 0)
            }
            if qty == 0 { qty = 1 }
        } else if let v = Double(numStr), v > 0 { qty = v }
        if m.contains("kg") { return qty * 1000 }
        if m.contains("lb") { return qty * 453 }
        if m.contains("oz") { return qty * 28.35 }
        if m.contains("cup") {
            let ing = ingredient.lowercased()
            if ing.contains("flour") { return qty * 120 }
            if ing.contains("sugar") { return qty * 200 }
            if ing.contains("rice") || ing.contains("oats") { return qty * 180 }
            if ing.contains("cheese") { return qty * 110 }
            if ing.contains("milk") || ing.contains("water") || ing.contains("cream") { return qty * 240 }
            return qty * 150
        }
        if m.contains("tbsp") || m.contains("tablespoon") { return qty * 15 }
        if m.contains("tsp") || m.contains("teaspoon") { return qty * 5 }
        if m.contains("ml") { return qty }
        if m.hasSuffix("l") || m.contains("litre") || m.contains("liter") { return qty * 1000 }
        if m.contains("g") && !m.contains("clove") { return qty }
        if m.contains("clove") { return qty * 5 }
        if m.contains("slice") { return qty * 30 }
        if m.contains("can") || m.contains("tin") { return qty * 240 }
        if m.contains("pinch") || m.contains("dash") { return 1 }
        // Pièce entière : poids moyen selon l'ingrédient.
        let ing = ingredient.lowercased()
        if ing.contains("egg") { return qty * 55 }
        if ing.contains("onion") || ing.contains("potato") || ing.contains("apple") { return qty * 150 }
        if ing.contains("lemon") || ing.contains("lime") { return qty * 60 }
        if ing.contains("carrot") { return qty * 80 }
        if ing.contains("tomato") { return qty * 120 }
        if ing.contains("chicken") { return qty * 150 }
        return qty * 100
    }

    /// Poids total estimé (g) des ingrédients reconnus.
    static func totalGrams(pairs: [(measure: String, ingredient: String)]) -> Double {
        pairs.reduce(0) { $0 + grams(measure: $1.measure, ingredient: $1.ingredient) }
    }
    /// Nombre de portions estimé : ~450 g de préparation par personne.
    static func estimatedServings(pairs: [(measure: String, ingredient: String)]) -> Int {
        min(8, max(1, Int((totalGrams(pairs: pairs) / 450).rounded())))
    }

    /// Macros totales estimées de la recette (à diviser par les portions).
    static func total(pairs: [(measure: String, ingredient: String)]) -> Macros {
        if Ciqual.rows.isEmpty { Ciqual.load() }
        var t = Macros(kcal: 0, p: 0, l: 0, g: 0)
        for pair in pairs {
            let ing = pair.ingredient.lowercased()
            guard let hit = map.filter({ ing.contains($0.en) }).max(by: { $0.en.count < $1.en.count }) else { continue }
            let results = Ciqual.search(hit.fr).filter { $0.per100.kcal > 0 }
            guard let food = results.first(where: { $0.name.lowercased().hasPrefix(hit.fr.lowercased()) }) ?? results.first else { continue }
            let g = grams(measure: pair.measure, ingredient: pair.ingredient)
            t.kcal += food.per100.kcal * g / 100
            t.p += food.per100.p * g / 100
            t.l += food.per100.l * g / 100
            t.g += food.per100.g * g / 100
        }
        return t
    }
}
