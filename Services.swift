import SwiftUI

enum AIError: LocalizedError {
    case noKey, bad(String)
    var errorDescription: String? {
        switch self {
        case .noKey: return "Ajoutez votre clé Gemini gratuite dans Réglages."
        case .bad(let s): return s
        }
    }
}

struct FoodDTO: Decodable { var name: String; var portion: String?; var kcal: Double?; var p: Double?; var l: Double?; var g: Double? }
struct FoodsDTO: Decodable { var items: [FoodDTO] }
struct RecipeDTO: Decodable {
    var title: String?; var servings: Int?; var ingredients: [String]?; var steps: [String]?
    var kcal: Double?; var p: Double?; var l: Double?; var g: Double?; var error: String?
    var prepMinutes: Int?; var cookMinutes: Int?
}

enum AI {
    static func json<T: Decodable>(_ t: T.Type, prompt: String, image: UIImage? = nil) async throws -> T {
        // IA = Premium dès le premier usage (pas d'essai gratuit).
        if !DevPremium.effective {
            let store = await PremiumStore()
            await store.refreshStatus()
            guard await store.isPremium else {
                throw AIError.bad("Cette fonction fait partie d'assiette premium (1,99 €/mois ou 19,99 €/an). Activez-la dans Réglages → assiette premium.")
            }
        }
        guard AIConsent.granted else {
            throw AIError.bad("Les fonctions d'intelligence artificielle sont désactivées. Vous pouvez les activer dans Réglages → Intelligence artificielle.")
        }
        let ud = UserDefaults.standard
        // Texte : IA Apple sur l'appareil d'abord si l'iPhone est compatible
        // (gratuit, hors-ligne), repli silencieux sur le relais sinon.
        if image == nil, let r = await AppleAI.json(t, prompt: prompt) { return r }
        return try await jsonGLM(t, prompt: prompt, image: image)
        guard let key = Keychain.get()?.trimmingCharacters(in: .whitespacesAndNewlines), !key.isEmpty else { throw AIError.noKey }
        let stored = ud.string(forKey: "geminiModel").flatMap { $0.isEmpty ? nil : $0 } ?? "gemini-3.5-flash-lite"
        // Repli automatique si le modèle stocké n'existe plus chez Google.
        var models = [stored]
        for f in ["gemini-3.5-flash-lite", "gemini-2.5-flash-lite"] where !models.contains(f) { models.append(f) }
        var lastError: Error = AIError.bad("L'IA n'a pas répondu, réessayez.")
        for model in models {
            do {
                let r: T = try await call(t, model: model, key: key, prompt: prompt, image: image)
                if model != stored { ud.set(model, forKey: "geminiModel") }
                return r
            } catch let e as AIError {
                lastError = e
                if case .bad(let m) = e, !m.contains("Clé Gemini") && !m.contains("Quota") && !m.contains("connexion") { continue }
                throw e
            }
        }
        throw lastError
    }

    /// Fournisseur alternatif GLM-4.6V-Flash (Z.ai), vision gratuite,
    /// API compatible OpenAI. Clé dans le trousseau, compte « glm ».
    static func jsonGLM<T: Decodable>(_ t: T.Type, prompt: String, image: UIImage? = nil) async throws -> T {
        let relais = true
        let key = Keychain.get(account: "glm")?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if !relais && key.isEmpty {
            throw AIError.bad("Clé GLM non définie. Ajoutez-la dans Réglages → Intelligence artificielle.")
        }
        var content: [[String: Any]] = [["type": "text", "text": prompt]]
        if let d = image?.resized(1280).jpegData(compressionQuality: 0.8) {
            content.append(["type": "image_url",
                            "image_url": ["url": "data:image/jpeg;base64," + d.base64EncodedString()]])
        }
        let body: [String: Any] = [
            "model": "glm-4.6v-flash",
            "messages": [["role": "user", "content": content]],
            "response_format": ["type": "json_object"],
            "temperature": 0.2,
        ]
        guard let url = URL(string: relais ? "https://assiette-relais.mickael-civet440.workers.dev" : "https://api.z.ai/api/paas/v4/chat/completions") else { throw AIError.bad("Adresse GLM invalide.") }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"; req.timeoutInterval = 90
        if relais {
            req.setValue("f4d565b80991ec83c812a34a5783554f0e3f754b5a0c868f", forHTTPHeaderField: "x-app-token")
        } else {
            req.setValue("Bearer " + key, forHTTPHeaderField: "Authorization")
        }
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let d: Data
        do { (d, _) = try await URLSession.shared.data(for: req) }
        catch is URLError { throw AIError.bad("Pas de connexion, vérifiez le réseau et réessayez.") }
        catch { throw AIError.bad("L'IA n'a pas répondu, réessayez.") }
        guard let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { throw AIError.bad("Réponse invalide.") }
        if let e = o["error"] as? [String: Any] {
            let code = e["code"] as? String ?? ""
            if code.contains("401") || code.contains("403") { throw AIError.bad("Clé GLM invalide. Vérifiez-la dans Réglages.") }
            throw AIError.bad(code == "1305" ? "L'IA est momentanément saturée, réessayez dans un instant." : "L'IA n'a pas répondu, réessayez. (\(code))")
        }
        let text = ((o["choices"] as? [[String: Any]])?.first?["message"] as? [String: Any])?["content"] as? String ?? ""
        guard let a = text.firstIndex(of: "{"), let b = text.lastIndex(of: "}") else { throw AIError.bad("Réponse illisible, réessayez.") }
        do { return try JSONDecoder().decode(T.self, from: Data(text[a...b].utf8)) }
        catch { throw AIError.bad("Réponse inattendue de l'IA, réessayez.") }
    }

    private static func call<T: Decodable>(_ t: T.Type, model: String, key: String, prompt: String, image: UIImage?) async throws -> T {
        var parts: [[String: Any]] = [["text": prompt]]
        if let d = image?.resized(1280).jpegData(compressionQuality: 0.8) {
            parts.append(["inline_data": ["mime_type": "image/jpeg", "data": d.base64EncodedString()]])
        }
        let body: [String: Any] = ["contents": [["parts": parts]], "generationConfig": ["response_mime_type": "application/json"]]
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/\(model):generateContent") else { throw AIError.bad("Nom de modèle Gemini invalide dans Réglages.") }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"; req.timeoutInterval = 90
        req.setValue(key, forHTTPHeaderField: "x-goog-api-key"); req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let d: Data
        do { (d, _) = try await URLSession.shared.data(for: req) }
        catch is URLError { throw AIError.bad("Pas de connexion, vérifiez le réseau et réessayez.") }
        catch { throw AIError.bad("L'IA n'a pas répondu, réessayez.") }
        guard let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { throw AIError.bad("Réponse invalide.") }
        if let e = o["error"] as? [String: Any] { throw AIError.bad(friendlyAPIError(e)) }
        let c = (o["candidates"] as? [[String: Any]])?.first?["content"] as? [String: Any]
        let text = ((c?["parts"] as? [[String: Any]])?.compactMap { $0["text"] as? String } ?? []).joined()
        guard let a = text.firstIndex(of: "{"), let b = text.lastIndex(of: "}") else { throw AIError.bad("Réponse illisible, réessayez.") }
        do { return try JSONDecoder().decode(T.self, from: Data(text[a...b].utf8)) }
        catch { throw AIError.bad("Réponse inattendue de l’IA, réessayez.") }
    }

    /// Traduit une erreur de l'API Gemini en message français convivial.
    /// Le texte brut de l'API (en anglais) n'est jamais montré à l'utilisateur.
    static func friendlyAPIError(_ e: [String: Any]) -> String {
        let msg = (e["message"] as? String ?? "")
        let status = (e["status"] as? String ?? "")
        let code = (e["code"] as? Int) ?? 0
        let hay = (msg + " " + status + " \(code)").lowercased()
        if hay.contains("api key not valid") || hay.contains("api_key_invalid") || hay.contains("unauthenticated") {
            return "Clé Gemini invalide. Vérifiez-la dans Réglages."
        }
        if hay.contains("quota") || hay.contains("rate limit") || hay.contains("resource_exhausted") || hay.contains("429") {
            return "Quota Gemini atteint, réessayez plus tard."
        }
        if hay.contains("no longer available") || hay.contains("not found") || hay.contains("model") {
            return "Le modèle d'IA a changé. Mettez à jour l'app ou choisissez un autre modèle dans Réglages. (\(code) \(status))"
        }
        return "L'IA n'a pas répondu, réessayez. (\(code) \(status))"
    }

    static func estimate(_ text: String, _ img: UIImage?) async throws -> [Cand] {
        let ctx = img == nil ? "La personne a mangé : « \(text) »." : "Identifie les aliments de la photo. \(text)"
        let f = try await json(FoodsDTO.self, prompt: ctx + " Estime une portion réaliste pour chaque élément (1 à 6). JSON uniquement : {\"items\":[{\"name\":\"\",\"portion\":\"150 g\",\"kcal\":0,\"p\":0,\"l\":0,\"g\":0}]} (p protéines, l lipides, g glucides, en grammes). En français.", image: img)
        return f.items.map { Cand(name: $0.name, detail: $0.portion ?? "", m: Macros(kcal: $0.kcal ?? 0, p: $0.p ?? 0, l: $0.l ?? 0, g: $0.g ?? 0), source: "Estimation IA") }
    }
}

struct OFFResult: Identifiable { let id = UUID(); var name: String; var brand: String; var per100: Macros; var source = "Open Food Facts"; var portionGrams: Double? = nil }

enum FoodDB {
    /// Nettoie une marque Open Food Facts : retire le préfixe de langue
    /// (« xx: », « fr: »…) renvoyé par l'API de recherche, et la marque
    /// elle-même si elle ne fait que répéter le nom du produit.
    static func cleanBrand(_ brand: String, productName: String) -> String {
        var b = brand.trimmingCharacters(in: .whitespaces)
        if b.count > 3, b[b.index(b.startIndex, offsetBy: 2)] == ":",
           b.prefix(2).allSatisfy({ $0.isLetter && $0.isLowercase }) {
            b = String(b.dropFirst(3)).trimmingCharacters(in: .whitespaces)
        }
        return b.caseInsensitiveCompare(productName) == .orderedSame ? "" : b
    }


    /// Déduplication des résultats : même nom + même marque normalisés
    /// (accents, casse, ponctuation, pluriels simples ; « E.Leclerc » et
    /// « Leclerc » confondus) = une seule fiche, la plus complète
    /// (nutriments détaillés connus, macros, portion). Les marques
    /// différentes ne sont jamais fusionnées. Ordre d'origine conservé.
    static func deduplicated(_ results: [OFFResult]) -> [OFFResult] {
        func norm(_ s: String) -> String {
            let folded = s.folding(options: [.diacriticInsensitive, .caseInsensitive],
                                   locale: Locale(identifier: "fr_FR"))
                .replacingOccurrences(of: "œ", with: "oe")
                .replacingOccurrences(of: "æ", with: "ae")
            let words = folded.components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { !$0.isEmpty }
                .map { w -> String in
                    (w.count > 3 && w.hasSuffix("s")) ? String(w.dropLast()) : w
                }
            return words.joined(separator: " ")
        }
        func brandKey(_ s: String) -> String {
            var b = norm(s).replacingOccurrences(of: " ", with: "")
            if b.hasPrefix("e") && b.count > 4 { b = String(b.dropFirst()) }
            return b
        }
        func completeness(_ r: OFFResult) -> Int {
            let m = r.per100
            let detailed: [Double?] = [m.water, m.sugars, m.fibers, m.alcohol,
                m.saturatedFat, m.monounsaturatedFat, m.polyunsaturatedFat,
                m.cholesterol, m.salt, m.sodium, m.calcium, m.iron,
                m.magnesium, m.potassium, m.zinc, m.vitaminC, m.vitaminD,
                m.vitaminE, m.vitaminK]
            var score = detailed.compactMap { $0 }.count * 2
            if m.kcal > 0 { score += 2 }
            if m.p > 0 { score += 1 }
            if m.l > 0 { score += 1 }
            if m.g > 0 { score += 1 }
            if !r.brand.isEmpty { score += 1 }
            if r.portionGrams != nil { score += 1 }
            return score
        }
        var order: [String] = []
        var best: [String: OFFResult] = [:]
        for r in results {
            let key = norm(r.name) + "|" + brandKey(r.brand)
            if let existing = best[key] {
                if completeness(r) > completeness(existing) { best[key] = r }
            } else {
                order.append(key)
                best[key] = r
            }
        }
        return order.compactMap { best[$0] }
    }

    static func search(_ q: String) async throws -> [OFFResult] {
        // Code-barres tapé dans la recherche (comme Yazio) : l'index de
        // recherche ne remonte pas tous les produits par leur nom/marque,
        // la fiche par code-barres, si.
        let digits = q.trimmingCharacters(in: .whitespaces)
        if (8...14).contains(digits.count), digits.allSatisfy({ $0.isNumber }),
           let r = try await barcode(digits) { return [r] }
        var c = URLComponents(string: "https://search.openfoodfacts.org/search")!
        c.queryItems = [("q", q), ("page_size", "50"), ("fields", "product_name,product_name_\(FoodCountry.offLanguage),generic_name_\(FoodCountry.offLanguage),categories_tags_\(FoodCountry.offLanguage),brands,nutriments")].map { URLQueryItem(name: $0.0, value: $0.1) }
        var r = URLRequest(url: c.url!); r.setValue("Assiette/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let (d, _) = try await URLSession.shared.data(for: r)
        guard let j = try JSONSerialization.jsonObject(with: d) as? [String: Any], let ps = j["hits"] as? [[String: Any]] else { return [] }
        return deduplicated(ps.compactMap { p -> OFFResult? in
            guard let raw = (p["product_name_\(FoodCountry.offLanguage)"] as? String) ?? (p["product_name"] as? String), !raw.isEmpty, let nu = p["nutriments"] as? [String: Any] else { return nil }
            let n = FoodDB.clearName(raw, generic: p["generic_name_\(FoodCountry.offLanguage)"] as? String, categories: p["categories_tags_\(FoodCountry.offLanguage)"] as? [String] ?? [])
            func rawVal(_ k: String) -> Double? { (nu[k] as? NSNumber)?.doubleValue ?? Double(nu[k] as? String ?? "") }
            // Repli « préparé » (voir barcode) : valeurs uniquement pour le
            // produit préparé, sinon le produit était écarté de la recherche.
            func v(_ k: String) -> Double? { rawVal(k) ?? rawVal(k.replacingOccurrences(of: "_100g", with: "_prepared_100g")) }
            let preparedOnly = rawVal("energy-kcal_100g") == nil && rawVal("energy-kj_100g") == nil && rawVal("energy_100g") == nil
            // Repli : beaucoup de produits n'ont l'énergie qu'en kJ (1 kcal = 4,184 kJ).
            guard let kcal = v("energy-kcal_100g") ?? v("energy-kj_100g").map({ $0 / 4.184 }) ?? v("energy_100g").map({ $0 / 4.184 }) else { return nil }
            let brands: String
            if let b = p["brands"] as? [String] { brands = b.map { cleanBrand($0, productName: n) }.filter { !$0.isEmpty }.joined(separator: ", ") }
            else if let b = p["brands"] as? String { brands = cleanBrand(b, productName: n) }
            else { brands = "" }
            // Cohérence énergie/macros : Open Food Facts contient des fiches
            // fausses (kJ saisis en kcal, valeurs par portion…). Si les trois
            // macros sont connues et que l'énergie déclarée s'écarte très loin
            // de 4P + 9L + 4G (+ fibres et alcool), la fiche est écartée.
            if let p100 = v("proteins_100g"), let l100 = v("fat_100g"), let g100 = v("carbohydrates_100g") {
                let macroKcal = 4 * p100 + 9 * l100 + 4 * g100 + 2 * (v("fiber_100g") ?? 0) + 7 * (v("alcohol_100g") ?? 0)
                if kcal > 60, kcal > macroKcal * 1.6 + 30 || kcal < macroKcal * 0.5 { return nil }
            }
            var m = Macros(kcal: kcal, p: v("proteins_100g") ?? 0, l: v("fat_100g") ?? 0, g: v("carbohydrates_100g") ?? 0)
            // Nutriments détaillés (pour 100 g) : OFF les donne en grammes.
            // Champ absent ou non numérique → nil (inconnu), jamais un faux zéro.
            // L'eau n'est pas fournie par OFF : elle reste nil.
            m.fibers = v("fiber_100g")
            m.sugars = v("sugars_100g")
            m.saturatedFat = v("saturated-fat_100g")
            m.monounsaturatedFat = v("monounsaturated-fat_100g")
            m.polyunsaturatedFat = v("polyunsaturated-fat_100g")
            m.alcohol = v("alcohol_100g")
            m.salt = v("salt_100g")
            // Grammes → milligrammes.
            m.cholesterol = v("cholesterol_100g").map { $0 * 1000 }
            m.sodium = v("sodium_100g").map { $0 * 1000 }
            m.calcium = v("calcium_100g").map { $0 * 1000 }
            m.iron = v("iron_100g").map { $0 * 1000 }
            m.magnesium = v("magnesium_100g").map { $0 * 1000 }
            m.potassium = v("potassium_100g").map { $0 * 1000 }
            m.zinc = v("zinc_100g").map { $0 * 1000 }
            m.vitaminC = v("vitamin-c_100g").map { $0 * 1000 }
            m.vitaminE = v("vitamin-e_100g").map { $0 * 1000 }
            // Grammes → microgrammes.
            m.vitaminD = v("vitamin-d_100g").map { $0 * 1_000_000 }
            m.vitaminK = v("vitamin-k_100g").map { $0 * 1_000_000 }
            return OFFResult(name: preparedOnly && !n.lowercased().contains("prépar") ? n + " (préparé)" : n, brand: brands, per100: m)
        })
    }
}

enum Importer {
    static let fmt = "Réponds uniquement en JSON : {\"title\":\"\",\"servings\":2,\"ingredients\":[\"200 g de riz\"],\"steps\":[\"…\"],\"kcal\":0,\"p\":0,\"l\":0,\"g\":0,\"prepMinutes\":0,\"cookMinutes\":0} avec prepMinutes (préparation) et cookMinutes (cuisson) en minutes, tels qu'indiqués (0 si absents) avec kcal, p (protéines), l (lipides), g (glucides) PAR PORTION, estimés en additionnant les ingrédients un par un puis en divisant par le nombre de portions (jamais 0, nombres seuls, pas de valeurs rondes inventées ; une portion de plat dépasse rarement 900 kcal). Si aucune recette n’est identifiable : {\"error\":\"raison\"}. En français."

    /// Si les macros importées sont invraisemblables (ex. 1 500 kcal/portion),
    /// on ré-estime à partir de la liste d'ingrédients, quantité par quantité.
    static func sane(_ d: RecipeDTO) async -> RecipeDTO {
        var d = d
        let kcal = d.kcal ?? 0
        guard kcal > 1100 || kcal == 0, let ings = d.ingredients, !ings.isEmpty else { return d }
        struct Est: Decodable { var kcal: Double?; var p: Double?; var l: Double?; var g: Double? }
        let q = "Additionne les valeurs de chaque ingrédient avec sa quantité, puis divise par \(max(1, d.servings ?? 2)) portions : "
            + ings.joined(separator: " ; ")
            + ". JSON uniquement : {\"kcal\":0,\"p\":0,\"l\":0,\"g\":0} PAR PORTION, nombres seuls, pas de valeurs rondes inventées."
        if let m = try? await AI.json(Est.self, prompt: q), let k = m.kcal, k > 0, k <= 1100 {
            d.kcal = k; d.p = m.p; d.l = m.l; d.g = m.g
        }
        return d
    }

    static func prompt(_ src: String) -> String { "Extrais la recette de ce contenu (ingrédients et étapes tels qu’écrits, sans rien inventer). " + fmt + "\n\n" + src }

    static func rx(_ p: String, _ s: String) -> [String] {
        guard let r = try? NSRegularExpression(pattern: p, options: [.dotMatchesLineSeparators, .caseInsensitive]) else { return [] }
        return r.matches(in: s, range: NSRange(s.startIndex..., in: s)).compactMap { m in Range(m.range(at: 1), in: s).map { String(s[$0]) } }
    }
    static func meta(_ k: String, _ h: String) -> String {
        let a = rx("<meta[^>]+(?:property|name)=\"\(k)\"[^>]*content=\"([^\"]*)\"", h)
        let b = rx("<meta[^>]+content=\"([^\"]*)\"[^>]*(?:property|name)=\"\(k)\"", h)
        return (a.first ?? b.first ?? "").replacingOccurrences(of: "&amp;", with: "&").replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&#39;", with: "'").replacingOccurrences(of: "&#039;", with: "'").replacingOccurrences(of: "&#x27;", with: "'")
    }

    static func fromURL(_ s: String) async throws -> (RecipeDTO, Data?) {
        guard let url = URL(string: s) else { throw AIError.bad("Lien invalide.") }
        var r = URLRequest(url: url)
        r.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        r.setValue("fr-FR,fr;q=0.9", forHTTPHeaderField: "Accept-Language")
        let d = (try? await URLSession.shared.data(for: r))?.0 ?? Data()
        let html = String(decoding: d, as: UTF8.self)
        var text = "Titre : \(meta("og:title", html))\nDescription : \(meta("og:description", html))\n"
        // Extraction structurée du JSON-LD Recipe (ingrédients/étapes complets,
        // sans troncature : Marmiton met les ingrédients loin dans le bloc).
        var structured = ""
        for b in rx("<script[^>]*application/ld\\+json[^>]*>(.*?)</script>", html) {
            guard let j = try? JSONSerialization.jsonObject(with: Data(b.utf8)) else { continue }
            func findRecipe(_ o: Any) -> [String: Any]? {
                if let d = o as? [String: Any] {
                    if d["recipeIngredient"] != nil || d["recipeInstructions"] != nil { return d }
                    for v in d.values { if let r = findRecipe(v) { return r } }
                }
                if let a = o as? [Any] { for v in a { if let r = findRecipe(v) { return r } } }
                return nil
            }
            guard let r = findRecipe(j) else { continue }
            if let n = r["name"] as? String { structured += "Nom : \(n)\n" }
            if let y = r["recipeYield"] { structured += "Portions : \(y)\n" }
            if let ings = r["recipeIngredient"] as? [String], !ings.isEmpty {
                structured += "Ingrédients :\n" + ings.map { "- " + $0 }.joined(separator: "\n") + "\n"
            }
            func stepsText(_ o: Any) -> [String] {
                if let t = o as? String { return [t] }
                if let d = o as? [String: Any] {
                    if let t = d["text"] as? String { return [t] }
                    if let items = d["itemListElement"] { return stepsText(items) }
                }
                if let a = o as? [Any] { return a.flatMap { stepsText($0) } }
                return []
            }
            let steps = stepsText(r["recipeInstructions"] ?? [])
            if !steps.isEmpty { structured += "Étapes :\n" + steps.enumerated().map { "\($0.offset + 1). \($0.element)" }.joined(separator: "\n") + "\n" }
            if let nut = r["nutrition"] as? [String: Any] { structured += "Nutrition publiée : \(nut)\n" }
            for (k, label) in [("prepTime", "Temps de préparation"), ("cookTime", "Temps de cuisson"), ("totalTime", "Temps total")] {
                if let v = r[k] as? String { structured += "\(label) : \(v) (format ISO 8601, convertir en minutes)\n" }
            }
            if !structured.isEmpty { break }
        }
        if !structured.isEmpty {
            text += structured
        } else {
            // Repli : texte visible de la page (balises retirées).
            var plain = html.replacingOccurrences(of: "<script[\\s\\S]*?</script>", with: " ", options: .regularExpression)
            plain = plain.replacingOccurrences(of: "<style[\\s\\S]*?</style>", with: " ", options: .regularExpression)
            plain = plain.replacingOccurrences(of: "<[^>]+>", with: "\n", options: .regularExpression)
            let lines = plain.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { $0.count > 2 }
            text += "Contenu de la page :\n" + String(lines.joined(separator: "\n").prefix(12000))
        }
        var img = meta("og:image", html)
        if url.host?.contains("tiktok.com") == true,
           let o = URL(string: "https://www.tiktok.com/oembed?url=" + (s.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? s)),
           let od = (try? await URLSession.shared.data(from: o))?.0,
           let j = try? JSONSerialization.jsonObject(with: od) as? [String: Any] {
            text = "Légende de la publication : \(j["title"] as? String ?? "")\n" + text
            if let t = j["thumbnail_url"] as? String { img = t }
        }
        let dto = await sane(try await AI.json(RecipeDTO.self, prompt: prompt(text)))
        var data: Data?
        if let u = URL(string: img), !img.isEmpty, let raw = try? await URLSession.shared.data(from: u).0 {
            data = UIImage(data: raw)?.resized(900).jpegData(compressionQuality: 0.8)
        }
        return (dto, data)
    }
}












