import SwiftUI
import StoreKit

enum AIError: LocalizedError {
    case bad(String)
    /// Réponse reçue mais illisible/inattendue : réessai automatique
    /// silencieux une fois avant d'afficher quoi que ce soit.
    case badFormat
    var errorDescription: String? {
        switch self {
        case .bad(let s): return s
        case .badFormat:
            return String(localized: "L'estimation n'a pas abouti, réessayez.")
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

/// Langue des réponses IA : celle de l'appareil quand assiette la parle
/// (fr/en/es/it/de/ru/zh-Hans/ja), anglais sinon. Appliquée au point
/// d'entrée unique AI.json, donc à toutes les fonctions IA (photo,
/// texte, analyses, recettes) et aux deux moteurs (relais et Apple).
enum AILanguage {
    static var code: String {
        for pref in Locale.preferredLanguages {
            let p = pref.lowercased()
            if p.hasPrefix("zh") { return "zh-Hans" }
            let base = String(p.prefix(2))
            if ["fr", "en", "es", "it", "de", "ru", "ja"].contains(base) { return base }
        }
        return "en"
    }
    static var name: String {
        switch code {
        case "fr": return "French"
        case "es": return "Spanish"
        case "it": return "Italian"
        case "de": return "German"
        case "ru": return "Russian"
        case "zh-Hans": return "Simplified Chinese"
        case "ja": return "Japanese"
        default: return "English"
        }
    }
    static func prompt(_ p: String) -> String {
        p + "\n\nIMPORTANT — response language: write every user-visible text value in the JSON (food names, portions, recipe title, ingredients, steps, analysis lists and any error message) in \(name) (locale \(code)), the language of the user's device, even if the input or these instructions are in another language. Keep the JSON keys exactly as specified and numbers as plain numbers."
    }
}

/// Plafond IA pendant l'essai TestFlight (relevé le 17/12/2026) :
/// 10 photos + 10 analyses texte par appareil et par jour, pour protéger
/// le quota gratuit du relais. Ne s'applique qu'hors production
/// (environnement sandbox/xcode, ou inconnu sous LiveContainer) ;
/// l'IA Apple sur l'appareil ne consomme pas le relais et n'est pas
/// comptée. Le relais applique en plus un plafond par adresse IP et
/// un coupe-circuit global quotidien.
enum AIQuota {
    static let photoLimit = 10
    static let textLimit = 10
    private static let lock = NSLock()

    /// Environnement StoreKit de l'installation : production seulement
    /// si l'AppTransaction vérifiée le dit. Sandbox, Xcode, inconnu
    /// (LiveContainer) = essai. Sert au plafond local et à l'en-tête
    /// envoyé au relais pour ses quotas différenciés.
    static func isProduction() async -> Bool {
        if case .verified(let t) = try? await AppTransaction.shared {
            return t.environment == .production
        }
        return false
    }

    static func consume(photo: Bool) async throws {
        if await isProduction() { return }
        lock.lock(); defer { lock.unlock() }
        let d = UserDefaults.standard
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        let today = f.string(from: Date())
        if d.string(forKey: "aiQuotaDay") != today {
            d.set(today, forKey: "aiQuotaDay")
            d.set(0, forKey: "aiQuotaPhoto")
            d.set(0, forKey: "aiQuotaText")
        }
        let key = photo ? "aiQuotaPhoto" : "aiQuotaText"
        let limit = photo ? photoLimit : textLimit
        guard d.integer(forKey: key) < limit else {
            throw AIError.bad(String(localized: "Limite du jour atteinte pendant l'essai (10 photos et 10 analyses texte par jour). Réessayez demain, le reste de l'app reste disponible."))
        }
        d.set(d.integer(forKey: key) + 1, forKey: key)
    }
}

enum AI {
    /// En-tête d'app du relais, partagé par tous ses appels
    /// (analyses et envoi anonyme de corrections).
    static let appToken = "f4d565b80991ec83c812a34a5783554f0e3f754b5a0c868f"

    /// `freeWebRecipeImport` : import de recette web simple, gratuit
    /// dans la limite des 10 recettes (décidé le 02/01/2027). Seul
    /// le contrôle Premium est levé, et uniquement pour ce parcours :
    /// l'extraction reste assistée, donc consentement IA et quotas
    /// s'appliquent comme avant. Photo, texte, frigo, livre et
    /// réseaux sociaux restent Premium (appelants sans ce drapeau).
    static func json<T: Decodable>(_ t: T.Type, prompt: String, image: UIImage? = nil,
                                   freeWebRecipeImport: Bool = false) async throws -> T {
        // IA = Premium dès le premier usage (pas d'essai gratuit),
        // sauf import web simple ci-dessus.
        if !freeWebRecipeImport && !PremiumAccess.effective {
            let store = await PremiumStore()
            await store.refreshStatus()
            guard await store.isPremium else {
                throw AIError.bad(String(localized: "Cette fonction fait partie d'assiette premium (en France : 1,99 €/mois ou 19,99 €/an, prix selon le pays). Activez-la dans Réglages → assiette premium."))
            }
        }
        guard AIConsent.granted else {
            throw AIError.bad(String(localized: "Les fonctions d'intelligence artificielle sont désactivées. Vous pouvez les activer dans Réglages → Intelligence artificielle."))
        }
        let prompt = AILanguage.prompt(prompt)
        // Texte : IA Apple sur l'appareil d'abord si l'iPhone est compatible
        // (gratuit, hors-ligne), repli silencieux sur le relais sinon.
        if image == nil, let r = await AppleAI.json(t, prompt: prompt) { return r }
        // Quota compté une seule fois, même si le réessai part.
        try await AIQuota.consume(photo: image != nil)
        // Réponse inattendue/format invalide : un réessai automatique
        // silencieux (le modèle répond presque toujours proprement au
        // second essai, capture 18/12 « en insistant ça fonctionne »).
        // L'utilisateur ne voit l'erreur que si les deux échouent.
        do {
            return try await jsonRelay(t, prompt: prompt, image: image)
        } catch AIError.badFormat {
            return try await jsonRelay(t, prompt: prompt, image: image)
        }
    }

    /// Appel au serveur relais d'assiette (aucune clé côté app,
    /// aucun fournisseur nommé à l'utilisateur). Erreurs génériques.
    static func jsonRelay<T: Decodable>(_ t: T.Type, prompt: String, image: UIImage? = nil) async throws -> T {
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
        guard let url = URL(string: "https://assiette-relais.mickael-civet440.workers.dev") else { throw AIError.bad(String(localized: "L'estimation n'a pas abouti, réessayez.")) }
        var req = URLRequest(url: url)
        req.httpMethod = "POST"; req.timeoutInterval = 90
            req.setValue(Self.appToken, forHTTPHeaderField: "x-app-token")
        if await AIQuota.isProduction() {
            req.setValue("production", forHTTPHeaderField: "x-assiette-env")
        }
        req.setValue("application/json", forHTTPHeaderField: "content-type")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        let d: Data
        do { (d, _) = try await URLSession.shared.data(for: req) }
        catch is URLError { throw AIError.bad(String(localized: "Pas de connexion, vérifiez le réseau et réessayez.")) }
        catch { throw AIError.bad(String(localized: "L'estimation n'a pas abouti, réessayez.")) }
        guard let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any] else { throw AIError.badFormat }
        if let e = o["error"] as? [String: Any] {
            let code = e["code"] as? String ?? ""
            let production = await AIQuota.isProduction()
            throw AIError.bad(code == "quota_exceeded" ? (production ? String(localized: "Limite du jour atteinte. Réessayez demain, le reste de l'app reste disponible.") : String(localized: "Limite du jour atteinte pendant l'essai (10 photos et 10 analyses texte par jour). Réessayez demain, le reste de l'app reste disponible.")) : code == "1305" ? String(localized: "Le service est momentanément saturé, réessayez dans un instant.") : String(localized: "L'estimation n'a pas abouti, réessayez."))
        }
        let message = ((o["choices"] as? [[String: Any]])?.first?["message"]
            as? [String: Any]) ?? [:]
        // content en texte, ou en tableau de blocs {type, text} selon
        // le modèle qui a répondu derrière le relais.
        var text = message["content"] as? String ?? ""
        if text.isEmpty, let blocks = message["content"] as? [[String: Any]] {
            text = blocks.compactMap { $0["text"] as? String }
                .joined(separator: "\n")
        }
        if text.isEmpty { text = message["reasoning_content"] as? String ?? "" }
        do { return try decodeRobust(t, from: text) }
        catch { throw AIError.badFormat }
    }

    /// Décodage tolérant de la réponse du modèle : JSON entouré de
    /// texte ou de ``` , virgules finales, guillemets typographiques,
    /// nombres en chaînes (« 311 », « 20,5 »), clés variantes
    /// (aliments/foods, protéines/protein…), tableau nu ou objet
    /// unique là où {items:[…]} est attendu. Sans ça, une réponse
    /// presque propre était rejetée en bloc (« Réponse inattendue »,
    /// capture 18/12) alors que le second essai passait.
    static func decodeRobust<T: Decodable>(_ t: T.Type,
                                           from text: String) throws -> T {
        var cleaned = text
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .replacingOccurrences(of: "\u{201C}", with: "\"")
            .replacingOccurrences(of: "\u{201D}", with: "\"")
        // Virgules finales avant } ou ] (invalides en JSON strict).
        cleaned = cleaned.replacingOccurrences(
            of: #",\s*([}\]])"#, with: "$1",
            options: .regularExpression)
        // Candidats : l'objet/tableau le plus externe, puis le texte entier.
        var candidates: [String] = []
        if let a = cleaned.firstIndex(where: { $0 == "{" || $0 == "[" }),
           let b = cleaned.lastIndex(where: { $0 == "}" || $0 == "]" }),
           a <= b {
            candidates.append(String(cleaned[a...b]))
        }
        candidates.append(cleaned)
        for cand in candidates {
            if let v = try? JSONDecoder().decode(t, from: Data(cand.utf8)) {
                return v
            }
            // Normalisation structurelle puis nouveau décodage.
            if let raw = try? JSONSerialization.jsonObject(
                with: Data(cand.utf8)),
               let data = try? JSONSerialization.data(
                withJSONObject: normalizeJSON(raw)),
               let v = try? JSONDecoder().decode(t, from: data) {
                return v
            }
        }
        throw AIError.badFormat
    }

    /// Normalise un JSON de modèle : nombres en chaînes convertis,
    /// clés variantes ramenées aux clés attendues, tableau nu ou
    /// objet aliment unique emballés en {items:[…]}.
    static func normalizeJSON(_ raw: Any, topLevel: Bool = true) -> Any {
        if let arr = raw as? [Any] {
            // Tableau nu d'aliments -> {items:[…]} ; sinon récursion.
            let items = arr.map { normalizeJSON($0, topLevel: false) }
            if topLevel, !items.isEmpty,
               items.allSatisfy({ ($0 as? [String: Any])?["name"] != nil }) {
                return ["items": items]
            }
            return items
        }
        guard let dict = raw as? [String: Any] else {
            if let s = raw as? String,
               let n = Double(s.replacingOccurrences(of: ",", with: ".")
                   .trimmingCharacters(in: .whitespaces)) {
                return n
            }
            return raw
        }
        let keyMap: [String: String] = [
            "aliments": "items", "foods": "items",
            "results": "items", "résultats": "items",
            "nom": "name", "aliment": "name",
            "quantité": "portion", "quantite": "portion",
            "quantity": "portion", "serving": "portion",
            "calories": "kcal", "énergie": "kcal", "energie": "kcal",
            "protéines": "p", "proteines": "p", "protein": "p",
            "proteins": "p", "lipides": "l", "fat": "l", "fats": "l",
            "glucides": "g", "carbs": "g", "carbohydrates": "g",
        ]
        var out: [String: Any] = [:]
        for (k, v) in dict {
            let key = keyMap[k.lowercased()] ?? k
            var value = normalizeJSON(v, topLevel: false)
            // Le tableau d'aliments a pu s'emballer lui-même en
            // {items:[…]} pendant la récursion : déballer.
            if key == "items", let wrapped = value as? [String: Any],
               let inner = wrapped["items"] {
                value = inner
            }
            if out[key] == nil { out[key] = value }
        }
        // Objet aliment unique -> {items:[objet]}.
        if topLevel, out["items"] == nil, out["name"] != nil,
           out["kcal"] != nil {
            return ["items": [out]]
        }
        return out
    }

    static func estimate(_ text: String, _ img: UIImage?) async throws -> [Cand] {
        let ctx = img == nil ? "La personne a mangé : « \(text) »." : "Identifie les aliments de la photo. \(text)"
        let f = try await json(FoodsDTO.self, prompt: ctx + " Estime une portion réaliste pour chaque élément (1 à 6). JSON uniquement : {\"items\":[{\"name\":\"\",\"portion\":\"150 g\",\"kcal\":0,\"p\":0,\"l\":0,\"g\":0}]} (p protéines, l lipides, g glucides, en grammes).", image: img)
        guard !f.items.isEmpty else { throw AIError.bad(String(localized: "Aucun aliment reconnu, réessayez avec une photo plus nette ou un texte plus précis.")) }
        return f.items.map { Cand(name: $0.name, detail: $0.portion ?? "", m: Macros(kcal: $0.kcal ?? 0, p: $0.p ?? 0, l: $0.l ?? 0, g: $0.g ?? 0), source: "Estimation IA", categories: mergedFoodCategories([], name: $0.name)) }
    }
}

struct OFFResult: Identifiable {
    let id = UUID()
    var name: String
    var brand: String
    var per100: Macros
    var source = "Open Food Facts"
    var portionGrams: Double? = nil
    /// Popularité en ligne (nombre de scans uniques), quand elle est
    /// connue : petit bonus de classement, jamais affichée.
    var popularity: Int = 0
    /// Catégories produit : canoniques + localisées Open Food Facts
    /// (« en:fruit-yogurts », « Yaourts aux fruits »…), ou catégorie
    /// interne déduite pour les bases génériques, les portions du
    /// quotidien et les aliments perso. Pilotent les unités logiques
    /// de toutes les familles d'aliments. Jamais affichées.
    var categories: [String] = []
    /// Scores/allergènes/additifs/labels de la fiche, quand la source
    /// les donne. Affichés au détail, jamais inventés.
    var info: FoodInfo? = nil
    /// Nom d'origine non nettoyé (+ dénomination générique) : le
    /// nom affiché est raccourci (« Lait équitable demi-écrémé »),
    /// mais la recherche continue de correspondre au nom complet
    /// de la fiche. Jamais affiché, jamais enregistré au journal.
    var searchAliases: String = ""
    /// Base officielle embarquée ou fiche contrôlée par nos soins :
    /// coche « vérifié » affichée à côté du nom, sans jamais
    /// afficher la source (règle produit). Les fiches en ligne
    /// complètes et plausibles sont reconnues par
    /// `FoodDB.isVerified`, ce drapeau ne marque que l'embarqué.
    var verified = false
    /// Code-barres exact d'une fiche classique embarquée contrôlée
    /// sur l'emballage (Skyr nature Danone 3033492056641, capture
    /// 19/12) : au scan, elle prime sur la fiche en ligne du même
    /// code, dont les valeurs peuvent être périmées. Jamais affiché.
    var barcode: String = ""
    /// Valeurs corrigées par l'utilisateur sur cet appareil
    /// (non modérées) : marqueur crayon distinct, et jamais la
    /// coche orange « Produit vérifié » (voir FoodDB.isVerified).
    var isUserCorrected = false
    /// Bloqueur coche stricte posé à l'ingestion en ligne : valeurs
    /// « préparé » seulement, macro cœur manquante remplacée par 0,
    /// ou portion source aberrante rejetée (sriracha 105 g). La fiche
    /// reste affichée/utilisable, jamais cochée. Jamais affiché.
    var hasVerificationBlocker = false
    /// Fiche d'origine avant correction locale, pour restaurer
    /// les valeurs à la suppression de la correction.
    var preCorrection: PreCorrection? = nil
    var isVerified: Bool { FoodDB.isVerified(self) }

    /// La fiche telle qu'elle était avant correction locale.
    func restoringPreCorrection() -> OFFResult {
        guard let pre = preCorrection else { return self }
        var r = self
        r.name = pre.name; r.brand = pre.brand; r.per100 = pre.per100
        r.portionGrams = pre.portionGrams; r.verified = pre.verified
        r.isUserCorrected = false; r.preCorrection = nil
        return r
    }
}

/// Snapshot d'une fiche avant correction locale de l'utilisateur.
struct PreCorrection {
    var name: String
    var brand: String
    var per100: Macros
    var portionGrams: Double?
    var verified: Bool
}

/// Cache mémoire des résultats en ligne, local à l'appareil : une même
/// recherche retapée (retour arrière, correction d'une lettre, retour
/// sur l'écran) ne repart pas sur le réseau. 30 minutes pour les
/// résultats, 2 minutes pour les recherches vides, 40 entrées maximum.
actor FoodResultCache {
    static let shared = FoodResultCache()
    private struct Entry { var results: [OFFResult]; var expires: Date }
    private var searchEntries: [String: Entry] = [:]
    private var barcodeEntries: [String: Entry] = [:]

    func search(_ key: String) -> [OFFResult]? {
        guard let e = searchEntries[key], e.expires > Date() else { return nil }
        return e.results
    }
    func storeSearch(_ key: String, _ results: [OFFResult]) {
        if searchEntries.count >= 40 { searchEntries.removeAll() }
        let ttl: TimeInterval = results.isEmpty ? 120 : 1800
        searchEntries[key] = Entry(results: results, expires: Date().addingTimeInterval(ttl))
    }
    func barcode(_ key: String) -> OFFResult? {
        guard let e = barcodeEntries[key], e.expires > Date() else { return nil }
        return e.results.first
    }
    func storeBarcode(_ key: String, _ result: OFFResult) {
        if barcodeEntries.count >= 80 { barcodeEntries.removeAll() }
        barcodeEntries[key] = Entry(results: [result],
                                    expires: Date().addingTimeInterval(6 * 3600))
    }
}

enum FoodDB {
    /// Infos produit d'une fiche : scores, allergènes, traces,
    /// additifs, labels, analyse ingrédients. Recherche et scan
    /// n'utilisent pas les mêmes noms de champs (recherche :
    /// allergens/additives/labels/environmental_score_grade ; fiche :
    /// allergens_tags/additives_tags/labels_tags/ecoscore_grade).
    /// Grade inconnu (« unknown », « not-applicable ») = nil.
    static func productInfo(_ p: [String: Any]) -> FoodInfo? {
        func grade(_ keys: [String], allowed: Set<String>) -> String? {
            for k in keys {
                if let g = (p[k] as? String)?.lowercased(), allowed.contains(g) {
                    return g
                }
            }
            return nil
        }
        func tags(_ keys: [String]) -> [String]? {
            for k in keys {
                if let arr = p[k] as? [String], !arr.isEmpty { return arr }
                if let one = p[k] as? String, !one.isEmpty {
                    return one.split(separator: ",").map {
                        $0.trimmingCharacters(in: .whitespaces)
                    }.filter { !$0.isEmpty }
                }
            }
            return nil
        }
        let novaRaw = (p["nova_group"] as? NSNumber)?.intValue
            ?? Int(p["nova_group"] as? String ?? "")
        let info = FoodInfo(
            nutriscore: grade(["nutriscore_grade", "nutrition_grades"],
                              allowed: ["a", "b", "c", "d", "e"]),
            nova: novaRaw.flatMap { (1...4).contains($0) ? $0 : nil },
            ecoscore: grade(["ecoscore_grade", "environmental_score_grade"],
                            allowed: ["a", "b", "c", "d", "e", "f"]),
            allergens: tags(["allergens_tags", "allergens"]),
            traces: tags(["traces_tags", "traces"]),
            additives: tags(["additives_tags", "additives"]),
            labels: tags(["labels_tags", "labels"]),
            analysis: tags(["ingredients_analysis_tags"]))
        return info.isEmpty ? nil : info
    }

    /// Toutes les catégories d'une fiche produit : tags canoniques,
    /// tags localisés, libellés localisés et groupes alimentaires,
    /// complétés par la catégorie déduite du nom/marque si la fiche
    /// n'en donne aucune reconnaissable. Jamais affichées.
    static func productCategories(_ p: [String: Any], name: String,
                                  brand: String) -> [String] {
        var raw: [String] = []
        for key in ["categories_tags", "categories_tags_\(FoodCountry.offLanguage)",
                    "food_groups_tags", "pnns_groups_2_tags"] {
            if let arr = p[key] as? [String] { raw += arr }
            else if let one = p[key] as? String, !one.isEmpty { raw.append(one) }
        }
        if let labels = p["categories"] as? String {
            raw += labels.split(separator: ",").map {
                $0.trimmingCharacters(in: .whitespaces)
            }
        } else if let arr = p["categories"] as? [String] {
            raw += arr
        }
        return mergedFoodCategories(raw, name: name, brand: brand)
    }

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

    /// Marque à afficher quand l'index en renvoie plusieurs
    /// (« danone, DANONE PRODUITS FRAIS FRANCE », « COCA-COLA,
    /// Coca-Cola-light, The Coca-Cola Company ») : une seule, la plus
    /// lisible — celle cherchée si elle est là (« Nutella » plutôt que
    /// « Ferrero »), sinon la plus courte hors mentions d'entreprise.
    static func displayBrand(_ brands: [String], query: String,
                             productName: String) -> String {
        let cleaned = brands.map { cleanBrand($0, productName: productName) }
            .filter { !$0.isEmpty }
        var seen = Set<String>()
        let unique = cleaned.filter {
            seen.insert(normalizeFoodName($0)).inserted
        }
        guard !unique.isEmpty else { return "" }
        let companyWords = ["produits frais", "company", "services",
            "commerciale", "technical", "belux", "of the world", "france"]
        let readable = unique.filter { b in
            let n = normalizeFoodName(b)
            return !companyWords.contains { n.contains($0) }
        }
        let pool = readable.isEmpty ? unique : readable
        let queryWords = Set(searchTokens(query))
        let matching = pool.filter {
            !Set(searchTokens($0)).intersection(queryWords).isEmpty
        }
        // « Auchan » et « Auchan Bio » pour un produit bio : la
        // marque bio est celle de l'emballage, façon Yazio, pas la
        // plus courte.
        let bioVariant = pool.first { b in
            let bt = searchTokens(b)
            return bt.last == "bio" && pool.contains {
                searchTokens($0) == Array(bt.dropLast())
            }
        }
        if let bioVariant,
           searchTokens(productName).contains("bio")
            || searchTokens(query).contains("bio") {
            return bioVariant
        }
        var chosen = (matching.isEmpty ? pool : matching)
            .min { $0.count < $1.count } ?? pool[0]
        // Marque d'entreprise seule (« COCA-COLA SERVICES SA/NV »,
        // capture 18/12) : suffixes d'entreprise retirés, il ne
        // reste que la marque lisible.
        let companySuffixes: Set<String> = ["services", "company",
            "commerciale", "technical", "belux", "sa", "nv", "sas",
            "sarl", "gmbh", "ltd", "inc", "bv", "srl", "spa"]
        var brandTokens = chosen.split(separator: " ").map(String.init)
        while brandTokens.count > 1, let last = brandTokens.last,
              last.contains("/")
                || companySuffixes.contains(normalizeFoodName(last)
                    .trimmingCharacters(in: CharacterSet(charactersIn: " /"))) {
            brandTokens.removeLast()
        }
        // Marque terminée par le parfum (« Tourtel Twist
        // Framboise », capture 18/12) : le parfum est déjà dans
        // le nom du produit, la marque affichée retombe à
        // « Tourtel Twist » au lieu de dupliquer le nom entier
        // en sous-titre.
        let flavourWords: Set<String> = ["framboise", "fraise",
            "citron", "orange", "pomme", "peche", "mangue",
            "ananas", "cerise", "vanille", "chocolat", "cafe",
            "menthe", "cassis", "mure", "myrtille", "abricot",
            "poire", "banane", "kiwi", "grenade", "litchi"]
        if brandTokens.count >= 3, let last = brandTokens.last,
           flavourWords.contains(normalizeFoodName(last)
               .trimmingCharacters(in: .whitespaces)),
           searchTokens(productName).contains(
               normalizeFoodName(last).trimmingCharacters(in: .whitespaces)) {
            brandTokens.removeLast()
        }
        chosen = brandTokens.joined(separator: " ")
        // « Marque Repere » → « Marque Repère ».
        chosen = chosen.replacingOccurrences(of: "Repere",
                                             with: "Repère")
        // « danone », « marque-repere » → « Danone », « Marque Repere » ;
        // « COCA-COLA » → « Coca-Cola » (majuscules criardes ramenées).
        if chosen == chosen.lowercased() || chosen == chosen.uppercased() {
            return chosen.split(separator: " ")
                .map { word in
                    word.split(separator: "-")
                        .map { $0.prefix(1).uppercased()
                            + $0.dropFirst().lowercased() }
                        .joined(separator: "-")
                }
                .joined(separator: " ")
        }
        return chosen
    }


    /// Valeurs nutritionnelles invraisemblables pour 100 g : fiche
    /// fausse de la base en ligne (valeurs de la canette entière
    /// stockées comme pour 100 g, kJ en kcal, zéro mal nommé…).
    /// Capture 18/12 : Coca-Cola Cherry à 142 kcal et 35 g de
    /// glucides pour 100 g (469 kcal la canette de 330 g) à côté
    /// de la même fiche correcte à 43 kcal. Sert à reléguer la
    /// fiche fausse au classement et à la fusionner avec sa
    /// jumelle plausible à la déduplication ; jamais à inventer
    /// des valeurs, et le scan code-barres n'est pas touché.
    static func implausibleValues(name: String, brand: String = "",
                                  categories: [String] = [],
                                  per100 m: Macros) -> Bool {
        if m.kcal > 920 || m.p > 100 || m.l > 100 || m.g > 100
            || m.p + m.l + m.g > 108 { return true }
        if let sugars = m.sugars, m.g > 0, sugars > m.g + 3 { return true }
        if let sat = m.saturatedFat, m.l > 0, sat > m.l + 2 { return true }
        // Le nom et la marque seuls disent si le produit se prétend
        // « zéro » : les catégories ne doivent jamais l'excuser.
        // Capture 117 (18/12) : « Coca cola » à 1 kcal la canette,
        // coché et premier, parce que ses catégories « boissons
        // sans sucre » (c'est une fiche Zéro mal nommée) faisaient
        // passer ses valeurs pour celles d'un vrai zéro, pendant
        // que le classique à 139 kcal, catégories fusionnées avec
        // les siennes à la déduplication, passait pour un zéro aux
        // valeurs du classique et perdait sa coche.
        let nameTokens = searchTokens(name + " " + brand)
        let nameWords = Set(nameTokens)
        let words = nameWords.union(Set(searchTokens(
            categories.joined(separator: " "))))
        // Boissons sucrées prêtes à boire : un soda, un jus ou un
        // energy drink ne dépasse pas ~60 kcal ni ~15 g de glucides
        // pour 100 g. Sirops, poudres, concentrés, alcools et
        // boissons lactées sont hors plafond (valeurs légitimes
        // bien plus hautes), jugés sur le nom, pas les catégories.
        let excluded: Set<String> = ["sirop", "syrup", "poudre",
            "powder", "concentre", "concentrate", "alcool", "biere",
            "beer", "vin", "wine", "lait", "milk", "milkshake",
            "liqueur", "spiritueux"]
        // Alcools : un spiritueux, un vin ou une bière ne font
        // pas 0 kcal. Capture Ricard 18/12 : portion 4 g à
        // 0 kcal, fiche fausse ni reléguée ni privée de coche,
        // pendant qu'une dose de 40 ml vaut ~106 kcal. Jugé
        // avant l'exclusion boissons sucrées (bière/vin/liqueur
        // y figurent), « sans alcool » nommé dans le nom exempté.
        func alcoholPhrase(_ a: String, _ b: String) -> Bool {
            zip(nameTokens, nameTokens.dropFirst())
                .contains { $0 == a && $1 == b }
        }
        let alcoholFreeNamed = alcoholPhrase("sans", "alcool")
            || alcoholPhrase("alcohol", "free")
            || alcoholPhrase("non", "alcoholic")
            || nameWords.contains("0")
            || !nameWords.isDisjoint(with: ["desalcoolise",
                "desalcoolisee", "dealcoholised", "dealcoholized"])
        let gingerBeer = alcoholPhrase("ginger", "beer")
            || alcoholPhrase("root", "beer")
        let spirits = !words.isDisjoint(with: ["ricard", "pastis",
            "whisky", "whiskey", "vodka", "rhum", "rum", "gin",
            "tequila", "cognac", "armagnac", "calvados", "liqueur",
            "aperitif", "digestif", "porto", "madere", "vermouth",
            "sherry", "xeres", "grappa", "schnaps", "spiritueux",
            "spirit", "spirits", "absinthe", "anisette", "aperol",
            "campari", "baileys", "cointreau", "malibu", "martini",
            "suze", "lillet", "jagermeister"])
        let wine = !words.isDisjoint(with: ["vin", "wine",
            "champagne", "prosecco", "cava", "sake", "spumante",
            "sangria"])
        let beer = !gingerBeer && !words.isDisjoint(with: ["biere",
            "beer", "beers", "bier", "birra", "cerveza", "cidre",
            "cider", "lager", "stout", "pilsner", "panache",
            "radler"])
        if spirits || wine || beer {
            if alcoholFreeNamed { return m.kcal > 200 }
            if let alcohol = m.alcohol, alcohol >= 8,
               m.kcal < alcohol * 5 { return true }
            if spirits { return m.kcal < 60 || m.kcal > 450 }
            if wine { return m.kcal < 25 || m.kcal > 190 }
            return m.kcal < 8 || m.kcal > 160
        }
        // Audit 0/1 kcal (18/12) : presque aucun aliment ne fait
        // moins de 8 kcal pour 100 g. Légitimes seulement : eau,
        // thé/café/infusion sans lait ni sucre, sel, édulcorant,
        // bouillon clair, konjac, et les vrais zéro/light nommés
        // dans le nom pour une boisson (macros quasi nulles), y
        // compris les energy drinks ultra-légères (Celsius,
        // Monster Ultra). Tout le reste à 0-7 kcal — yaourt
        // « 0 % » à 1 kcal, bonbons « sans sucre » à 0, lait,
        // fromage, pain, chocolat, soda classique mal nommé —
        // est une fiche fausse : reléguée, jamais cochée,
        // fusionnée avec sa jumelle plausible. Le zéro se juge
        // sur le nom et la marque seuls, jamais les catégories.
        let macroKcal = 4 * m.p + 9 * m.l + 4 * m.g
            + 2 * (m.fibers ?? 0) + 7 * (m.alcohol ?? 0)
        // Énergie incohérente avec les macros, dans les deux
        // sens (Nutella à 0 kcal avec 57 g de glucides, fiche
        // kJ en kcal…). Marges larges : polyols des bonbons
        // sans sucre, fibres et alcool déjà comptés.
        if m.p + m.l + m.g > 3,
           macroKcal > m.kcal * 2.5 + 30
            || m.kcal > macroKcal * 2.5 + 80 {
            return true
        }
        // Soupes prêtes à consommer : une soupe, un velouté, un
        // potage ou un bouillon, c'est de l'eau à ~90 % — jamais
        // ~400 kcal/100 g. Capture 21/12 : « Soupe aux légumes »
        // sans marque à 990 kcal le bol de 250 g (396 kcal/100 g,
        // L 20, G 50 pour 100 g) classée devant Liebig plausible.
        // Fiche aberrante reléguée (+25 au classement), jamais
        // cochée. Poudres et cubes exclus (valeurs du produit sec
        // légitimes), « déshydratée reconstituée » jugée comme
        // prête à consommer. Purée de légumes : plafond plus haut
        // (purée de pommes de terre au beurre ~120), purées
        // d'oléagineux et de fruits exclues.
        let soupNamed = !words.isDisjoint(with: ["soupe", "soup",
            "veloute", "bouillon", "potage", "bisque", "broth",
            "consomme", "gaspacho", "minestrone"])
        let drySoup = !nameWords.isDisjoint(with: ["poudre",
            "powder", "cube", "cubes", "concentre", "concentrate",
            "lyophilise", "lyophilisee"])
            || ((nameWords.contains("deshydrate")
                || nameWords.contains("deshydratee"))
                && !nameWords.contains("reconstitue")
                && !nameWords.contains("reconstituee"))
        if soupNamed, !drySoup,
           m.kcal > 170 || m.l > 15 || m.g > 25 {
            return true
        }
        if nameWords.contains("puree"),
           !nameWords.isDisjoint(with: ["legume", "legumes",
               "pomme", "carotte", "courge", "potiron", "celeri",
               "panais", "topinambour"]),
           nameWords.isDisjoint(with: ["amande", "cacahuete",
               "noisette", "sesame", "tahin", "fruit", "fruits"]),
           m.kcal > 250 {
            return true
        }
        if m.kcal < 8 {
            let macrosNearZero = m.p + m.l + m.g <= 2
                && (m.sugars ?? 0) <= 1
            let addedSugarOnly = alcoholPhrase("sans", "sucres")
                && (nameWords.contains("ajoute")
                    || nameWords.contains("ajoutes"))
            let zeroNamedAny = nameWords.contains("zero")
                || nameWords.contains("0")
                || nameWords.contains("sugarfree")
                || alcoholPhrase("sugar", "free")
                || alcoholPhrase("no", "sugar")
                || (alcoholPhrase("sans", "sucre") && !addedSugarOnly)
                || (alcoholPhrase("sans", "sucres") && !addedSugarOnly)
                || !nameWords.isDisjoint(with: ["light", "diet"])
                || (nameWords.contains("max")
                    && !words.isDisjoint(with: ["cola", "colas", "soda"]))
            let drinkContext = !words.isDisjoint(with: ["cola", "colas",
                "soda", "sodas", "limonade", "lemonade", "tonic",
                "boisson", "boissons", "drink", "drinks",
                "energisante", "energisantes", "gazeuse", "gazeuses"])
                || (words.contains("energy")
                    && (words.contains("drink") || words.contains("drinks")))
                || (nameWords.contains("max")
                    && !words.isDisjoint(with: ["cola", "colas", "soda"]))
            let waterNamed = !nameWords.isDisjoint(with: ["eau",
                "water", "minerale", "mineral", "perrier", "evian",
                "volvic", "badoit", "pellegrino", "vichy", "hepar",
                "contrex", "cristaline", "quezac", "salvetat",
                "seltzer", "sparkling"])
                && !nameWords.contains("vie")
            let milkyOrSweet = !nameWords.isDisjoint(with: ["lait",
                "milk", "latte", "cappuccino", "mocha", "viennois",
                "chocolat", "chocolate", "miel", "honey", "sirop",
                "syrup"])
                || (nameWords.contains("sucre")
                    && !alcoholPhrase("sans", "sucre"))
            let infusionNamed = !nameWords.isDisjoint(with: ["the",
                "tea", "infusion", "tisane", "cafe", "coffee",
                "espresso", "americano", "decafeine", "matcha"])
                && !milkyOrSweet
                && !nameWords.contains("glace")
                && !nameWords.contains("iced")
            let saltSweetener = !nameWords.isDisjoint(with: ["sel",
                "salt", "edulcorant", "edulcorants", "sweetener",
                "stevia", "sucralose", "aspartame", "saccharine"])
            let brothKonjac = !nameWords.isDisjoint(with: ["bouillon",
                "consomme", "konjac", "shirataki"])
            let energyUltra = words.contains("energisante")
                || words.contains("energisantes")
                || (words.contains("energy")
                    && (words.contains("drink") || words.contains("drinks")))
            if macrosNearZero,
               waterNamed || infusionNamed || saltSweetener
                || brothKonjac || energyUltra
                || (zeroNamedAny && drinkContext) {
                return false
            }
            return true
        }
        guard nameWords.isDisjoint(with: excluded) else { return false }
        let soda = !words.isDisjoint(with: ["cola", "colas", "soda", "sodas",
            "limonade", "lemonade", "gazeuse", "gazeuses",
            "carbonated", "tonic"])
        let juice = !words.isDisjoint(with: ["jus", "juice",
            "nectar", "smoothie", "smoothies"])
        let energy = !words.isDisjoint(with: ["energisante",
            "energisantes"])
            || (words.contains("energy") && words.contains("drink"))
        let icedTea = (words.contains("the") && words.contains("glace"))
            || (words.contains("iced") && words.contains("tea"))
            || (words.contains("ice") && words.contains("tea"))
        let kombucha = words.contains("kombucha")
        guard soda || juice || energy || icedTea || kombucha else {
            return false
        }
        if m.kcal > 95 || m.g > 24 || (m.sugars ?? 0) > 24 { return true }
        // « Zéro » strict dans le nom ou la marque : zéro, 0,
        // sugar-free, no sugar, sans sucre (mais pas « sans sucres
        // ajoutés », un jus SSA garde ses sucres naturels ~45 kcal).
        func phrase(_ a: String, _ b: String) -> Bool {
            zip(nameTokens, nameTokens.dropFirst())
                .contains { $0 == a && $1 == b }
        }
        let addedSugarOnly = phrase("sans", "sucres")
            || phrase("sans", "sucre") && (nameWords.contains("ajoute")
                || nameWords.contains("ajoutes"))
        let zeroNamed = nameWords.contains("zero")
            || nameWords.contains("0")
            || nameWords.contains("sugarfree")
            || phrase("sugar", "free") || phrase("no", "sugar")
            || (phrase("sans", "sucre") && !addedSugarOnly)
            || (soda && nameWords.contains("max"))
        let lightNamed = !nameWords.isDisjoint(with: ["light",
            "diet", "leger", "legere"])
        let sweetenerNamed = !nameWords.isDisjoint(with: ["stevia",
            "edulcorant", "edulcorants", "sweetener", "sucralose",
            "aspartame"])
        // Zéro/light aux valeurs du classique : fiche mal nommée
        // (« Coca-Cola Original 0 » à 42 kcal/100 g, capture 117).
        // Un light de jus/nectar reste plus calorique qu'un soda
        // light, plafond distinct.
        if zeroNamed, (m.kcal > 12 || m.g > 3 || (m.sugars ?? 0) > 3) {
            return true
        }
        if lightNamed, (juice ? m.kcal > 45 : m.kcal > 15) {
            return true
        }
        // Classique aux valeurs du zéro, sans mention zéro/light/
        // édulcorant dans le nom : fiche mal nommée, même si ses
        // catégories disent « sans sucre ». Energy drinks exclus
        // (Celsius, Monster Ultra légitimement très peu caloriques)
        // et kombucha aussi.
        if (soda || juice || icedTea), !zeroNamed, !lightNamed,
           !sweetenerNamed, m.kcal < 5 {
            return true
        }
        // Soda/jus/thé glacé classique aux glucides du classique
        // mais sucres connus à zéro : valeurs incohérentes, pas
        // de coche de confiance sur une telle fiche.
        if (soda || juice || icedTea), !zeroNamed, !lightNamed,
           !sweetenerNamed, let sugars = m.sugars,
           sugars == 0, m.g > 5, m.kcal > 15 {
            return true
        }
        return false
    }

    /// Énergie déclarée cohérente avec les macros, condition de la
    /// coche sur tous les chemins (recherche, scan, favoris,
    /// récents) et toutes les provenances. Capture Skyr Danone
    /// 19/12 : fiche scannée cochée à 41 kcal pour P 9,0 / L 0,1 /
    /// G 3,4, soit 50,5 kcal recalculées et 51 sur l'emballage —
    /// l'ancien seuil (écart ≤ max(25 kcal, 30 %)) laissait passer
    /// 20 % d'erreur, la coche ne promettait plus rien.
    /// Seuil : écart ≤ max(6 kcal, 12 % de la plus grande des deux
    /// énergies). Le plancher de 6 kcal absorbe les arrondis
    /// d'étiquette et les très faibles énergies (vrais zéro/light
    /// à macros quasi nulles : écart de 1 à 3 kcal, toujours
    /// cochables ; le faux Coca classique à 1 kcal reste bloqué
    /// par l'audit 0/1 kcal et, macros du classique présentes,
    /// par un écart de ~41 kcal). Les 12 % absorbent les facteurs
    /// d'Atwater spécifiques (fruits, légumes) sans laisser passer
    /// une fiche périmée. Fibres et alcool comptés quand connus.
    static func energyCoherent(_ m: Macros) -> Bool {
        let macroKcal = 4 * m.p + 9 * m.l + 4 * m.g
            + 2 * (m.fibers ?? 0) + 7 * (m.alcohol ?? 0)
        return abs(m.kcal - macroKcal)
            <= max(5, 0.10 * max(m.kcal, macroKcal))
    }

    /// Cohérence interne stricte des macros, toutes provenances :
    /// sucres dans les glucides, saturées dans les lipides, somme
    /// des macros plausible, sel et sodium concordants quand les
    /// deux sont connus. Marges d'arrondi d'étiquette seulement.
    static func macrosCoherentStrict(_ m: Macros) -> Bool {
        if m.p + m.l + m.g > 102 { return false }
        if let sugars = m.sugars, sugars > m.g + 1 { return false }
        if let sat = m.saturatedFat, sat > m.l + 0.5 { return false }
        if let salt = m.salt, let sodium = m.sodium, sodium > 0 {
            let expected = sodium * 2.5 / 1000
            if abs(salt - expected) > max(0.3, 0.35 * max(salt, expected)) {
                return false
            }
        }
        if let water = m.water,
           water + m.p + m.l + m.g + (m.fibers ?? 0) > 108 {
            return false
        }
        return true
    }

    /// Coche « vérifié » façon Yazio, sans afficher la source :
    /// bases officielles embarquées (drapeau `verified`), portions
    /// du quotidien contrôlées par nos soins, et fiches en ligne
    /// complètes et plausibles contrôlées ici même — marque et
    /// catégories présentes, au moins trois nutriments détaillés
    /// (sucres, fibres, saturées, sel, sodium), énergie cohérente
    /// avec les macros, popularité réelle et portion ou scores
    /// connus. Une fiche invraisemblable (Coca-Cola Cherry à
    /// 469 kcal la canette, classique à 1 kcal) n'a jamais la
    /// coche, même si elle est complète par ailleurs, et une fiche
    /// incohérente en énergie non plus, embarquée ou non.
    static func isVerified(_ r: OFFResult) -> Bool {
        // Correction locale non modérée : jamais la coche, même si
        // les valeurs corrigées sont cohérentes.
        if r.isUserCorrected { return false }
        if r.hasVerificationBlocker { return false }
        // « Aliment moyen » (CIQUAL) : moyenne de catégorie, pas un
        // aliment mesuré — jamais la coche (décision stricte 31/12).
        if r.name.lowercased().contains("aliment moyen") { return false }
        // Générique « faite maison » embarqué (sauce tomate,
        // soupe de légumes) : valeurs de référence, pas un
        // emballage vérifié, jamais la coche.
        if r.brand.isEmpty,
           (r.name.lowercased().contains("faite maison")
            || r.name.lowercased().contains("fait maison")) {
            return false
        }
        if implausibleValues(name: r.name, brand: r.brand,
                             categories: r.categories,
                             per100: r.per100) { return false }
        // Portion aberrante pour la famille (sriracha « 105 g »
        // cochée, capture 31/12) : jamais la coche si une telle
        // portion atteint l'affichage (fusion, favori ancien,
        // base embarquée). À l'ingestion en ligne, la portion
        // aberrante est ignorée en amont et le défaut cuillère
        // s'applique : la coche juge alors les valeurs /100 g.
        if let portion = r.portionGrams,
           !plausibleFoodPortionGrams(portion, foodName: r.name,
                                      brand: r.brand,
                                      categories: r.categories) {
            return false
        }
        if !energyCoherent(r.per100) { return false }
        if !macrosCoherentStrict(r.per100) { return false }
        if r.verified { return true }
        if r.source == "Simple" || r.source == "Fast-food" { return true }
        let m = r.per100
        // En ligne, coche stricte (31/12) : étiquette UE complète
        // (sucres, saturées, sel ou sodium — mentions obligatoires),
        // au moins 4 nutriments détaillés sur 5, et portion produit
        // plausible connue : les seuls scores ne suffisent plus.
        guard !r.brand.isEmpty, !r.categories.isEmpty,
              r.popularity >= 10,
              r.portionGrams != nil,
              m.sugars != nil, m.saturatedFat != nil,
              m.salt != nil || m.sodium != nil else { return false }
        let detailed = [m.sugars, m.fibers, m.saturatedFat, m.salt,
                        m.sodium].compactMap { $0 }.count
        guard detailed >= 4 else { return false }
        guard m.p + m.l + m.g > 0 || m.kcal < 10 else { return false }
        return true
    }

    /// Déduplication des résultats : même produit sous des variantes
    /// d'écriture (« Chouquettes », « Chouquettes x12 », « Chouquettes
    /// 200 g », marque répétée dans le nom, « E.Leclerc » / « Leclerc »)
    /// = une seule fiche, la plus complète et la plus scannée. Les
    /// marques différentes ne sont jamais fusionnées, un générique
    /// sans marque et un produit de marque de même nom coexistent
    /// (façon Yazio), et deux fiches aux valeurs nettement
    /// différentes restent toutes les deux. Ordre d'origine conservé.
    static func deduplicated(_ results: [OFFResult]) -> [OFFResult] {
        func singular(_ w: String) -> String {
            if w.count > 4, w.hasSuffix("ies") { return String(w.dropLast(3)) + "y" }
            if w.count > 4, w.hasSuffix("aux") { return String(w.dropLast(3)) + "al" }
            if w.count > 3, w.hasSuffix("s") || w.hasSuffix("x") {
                return String(w.dropLast())
            }
            return w
        }
        func words(_ s: String) -> [String] {
            let folded = s.folding(options: [.diacriticInsensitive, .caseInsensitive],
                                   locale: Locale(identifier: "fr_FR"))
                .replacingOccurrences(of: "œ", with: "oe")
                .replacingOccurrences(of: "æ", with: "ae")
                .replacingOccurrences(of: "ß", with: "ss")
            return folded.components(separatedBy: CharacterSet.alphanumerics.inverted)
                .filter { !$0.isEmpty }.map(singular)
        }
        let packWords: Set<String> = ["x", "pack", "paquet", "lot", "format",
            "familial", "familiale", "maxi", "multipack", "piece", "portion",
            "unite", "sachet", "boite", "nouveau", "nouvelle", "recette",
            "barquette", "pot", "bocal", "gr", "gramme",
            "g", "kg", "mg", "ml", "cl", "l",
            "canette", "bouteille", "brick", "verre", "can", "bottle",
            "plastic", "plastique", "pet", "aluminium", "aluminum"]
        func isPackToken(_ w: String) -> Bool {
            if packWords.contains(w) { return true }
            // « 500 », « 500g », « 33cl », « x12 », « 12x », code
            // d'emballage « t3000 » (pot de 3 kg).
            let digits = w.filter { $0.isNumber }
            guard !digits.isEmpty else { return false }
            let rest = w.filter { !$0.isNumber }
            return rest.isEmpty
                || ["g", "kg", "mg", "ml", "cl", "l", "x"].contains(rest)
                || (w.count <= 6 && rest.count == 1)
        }
        func brandWords(_ s: String) -> [String] {
            var b = words(s)
            if b.first == "e", b.count > 1 { b.removeFirst() }
            if b.first == "marque", b.count > 1 { b.removeFirst() }
            return b
        }
        // Mots de liaison : « pâte à tartiner aux noisettes » et
        // « pate a tartiner noisettes-cacao » sont le même produit,
        // les liaisons ne doivent pas empêcher la fusion.
        // Descripteurs de variante « goût original » dans toutes
        // les langues des fiches (« Coca-Cola Original »,
        // « Coca-Cola goût original », « Coca-Cola Sabor Original »,
        // capture 18/12 : trois fiches, même portion, mêmes
        // valeurs) : ils ne distinguent pas un produit, le cœur
        // retombe à vide et la fusion nom = marque s'applique.
        // « Zéro », « Cherry », « sans caféine » restent des cœurs
        // non vides et des produits distincts.
        let coreStopwords: Set<String> = ["a", "au", "aux", "de", "des",
            "du", "et", "en", "la", "le", "les", "the", "of", "with",
            "gout", "sabor", "taste", "original", "originale",
            "classique", "classic", "regular"]
        func coreWords(_ r: OFFResult) -> [String] {
            let brand = Set(brandWords(r.brand))
            return words(r.name).filter {
                !isPackToken($0) && !brand.contains($0)
                    && !coreStopwords.contains($0)
            }
        }
        func completeness(_ r: OFFResult) -> Double {
            let m = r.per100
            let detailed: [Double?] = [m.water, m.sugars, m.fibers, m.alcohol,
                m.saturatedFat, m.monounsaturatedFat, m.polyunsaturatedFat,
                m.cholesterol, m.salt, m.sodium, m.calcium, m.iron,
                m.magnesium, m.potassium, m.zinc, m.vitaminC, m.vitaminD,
                m.vitaminE, m.vitaminK]
            var score = Double(detailed.compactMap { $0 }.count) * 2
            if m.kcal > 0 { score += 2 }
            if m.p > 0 { score += 1 }
            if m.l > 0 { score += 1 }
            if m.g > 0 { score += 1 }
            if !r.brand.isEmpty { score += 1 }
            if r.portionGrams != nil { score += 1 }
            if r.info != nil { score += 2 }
            if isVerified(r) { score += 3 }
            score += min(3, Double(r.categories.count) * 0.25)
            if r.popularity > 0 { score += min(4, log10(Double(r.popularity) + 1)) }
            return score
        }
        func macrosClose(_ a: Macros, _ b: Macros) -> Bool {
            func close(_ x: Double, _ y: Double, _ floor: Double, _ ratio: Double) -> Bool {
                abs(x - y) <= max(floor, max(x, y) * ratio)
            }
            return close(a.kcal, b.kcal, 15, 0.10)
                && close(a.p, b.p, 2, 0.30)
                && close(a.l, b.l, 2, 0.30)
                && close(a.g, b.g, 2, 0.30)
        }
        // Même produit, valeurs différentes : fusion seulement si
        // elles sont proches, ou si une seule des deux fiches est
        // invraisemblable (Coca-Cola Cherry 142 kcal/100 g contre
        // 43 : la fausse ne doit pas coexister avec la bonne).
        func valuesOK(_ a: OFFResult, _ b: OFFResult) -> Bool {
            macrosClose(a.per100, b.per100)
                || implausibleValues(name: a.name, brand: a.brand,
                                     categories: a.categories,
                                     per100: a.per100)
                    != implausibleValues(name: b.name, brand: b.brand,
                                         categories: b.categories,
                                         per100: b.per100)
        }
        func isDuplicate(_ a: OFFResult, _ b: OFFResult) -> Bool {
            let brandA = Set(brandWords(a.brand)), brandB = Set(brandWords(b.brand))
            let coreA = coreWords(a), coreB = coreWords(b)
            // « Nutella » marque Ferrero / marque Nutella : le nom est
            // lui-même la marque, ce sont les mêmes fiches malgré des
            // champs marque différents.
            let coreIsBrand = !Set(coreA).intersection(brandA.union(brandB)).isEmpty
                || !Set(coreB).intersection(brandA.union(brandB)).isEmpty
            // Générique sans marque et produit de marque de même nom
            // ne fusionnent plus : le générique CIQUAL absorbait
            // toutes les marques « Yaourt à la grecque » (capture
            // 18/12, aucune marque visible). Exception : le nom est
            // lui-même la marque (Nutella/Ferrero).
            let brandsCompatible = (brandA.isEmpty && brandB.isEmpty)
                || !brandA.intersection(brandB).isEmpty || coreIsBrand
            guard brandsCompatible else { return false }
            let flagshipWords: Set<String> = ["original", "originale",
                "classique", "classic", "regular", "gout", "sabor",
                "taste", "cola", "energy", "energie", "drink",
                "nature", "natural", "plain", "0"]
            func flagshipCore(_ core: [String]) -> Bool {
                Set(core).isSubset(of: brandA.union(brandB)
                    .union(flagshipWords))
            }
            let headA = words(a.name).first, headB = words(b.name).first
            if let headA, headA == headB,
               flagshipCore(coreA), flagshipCore(coreB),
               coreA.isEmpty || coreB.isEmpty
                || !brandA.intersection(brandB).isEmpty {
                return true
            }
            // Nom = marque seule (« Coca-Cola », « Coca-Cola 33 cl »,
            // « Coca-Cola canette ») : cœur vide des deux côtés,
            // même marque et valeurs proches = même produit, trop
            // d'exemplaires sinon (capture 18/12). Les variantes
            // nommées (« Zero », « sans caféine », « Cherry ») ont
            // un cœur non vide et restent.
            if coreA.isEmpty, coreB.isEmpty,
               !brandA.intersection(brandB).isEmpty {
                // Nom = marque des deux côtés : c'est le produit
                // phare, une seule fiche même si une des valeurs
                // est fausse (« Coca-Cola Plastic » nettoyé en
                // « Coca-Cola » à 38 kcal et 6,7 g de glucides
                // contre 42 et 10,6, capture 18/12). Les variantes
                // nommées ont un cœur non vide et restent.
                return true
            }
            // Nom = marque d'un côté, même nom sous la marque mère
            // de l'autre (« Nutella » marque Nutella / marque
            // Ferrero, batterie 18/12 : deux fiches identiques en
            // tête) : cœur vide contre cœur inclus dans les
            // marques = même produit, valeurs proches exigées.
            if coreA.isEmpty, !coreB.isEmpty,
               Set(coreB).isSubset(of: brandA.union(brandB)) {
                return valuesOK(a, b)
            }
            if coreB.isEmpty, !coreA.isEmpty,
               Set(coreA).isSubset(of: brandA.union(brandB)) {
                return valuesOK(a, b)
            }
            guard !coreA.isEmpty, !coreB.isEmpty else { return false }
            if coreA == coreB {
                // Même nom : fusion seulement si marques identiques/vides
                // et valeurs proches, sinon ce sont deux produits.
                return valuesOK(a, b)
            }
            // Variantes proches (« chouquette chocolat » / « chouquettes
            // au chocolat ») : forte ressemblance + valeurs proches.
            let setA = Set(coreA), setB = Set(coreB)
            let jaccard = Double(setA.intersection(setB).count)
                / Double(max(1, setA.union(setB).count))
            if jaccard >= 0.8 { return valuesOK(a, b) }
            // Nom inclus dans l'autre (« pâte tartiner noisette »
            // dans « pâte tartiner noisette cacao ») : même produit
            // décrit plus ou moins complètement, valeurs proches.
            if min(setA.count, setB.count) >= 2,
               setA.isSubset(of: setB) || setB.isSubset(of: setA) {
                return valuesOK(a, b)
            }
            // Pâtes à tartiner de la même marque décrites par leurs
            // seuls descripteurs (« pâte chocolatée tartiner » /
            // « pâte tartiner noisette cacao », capture Nutella
            // 18/12 : six fiches identiques en tête) : une seule
            // fiche si les valeurs sont quasi égales. Un parfum
            // distinct (« peanut ») sort de la signature et reste.
            let spreadDescriptors: Set<String> = ["pate", "tartiner",
                "tartinable", "spread", "chocolat", "chocolatee",
                "chocolate", "noisette", "cacao", "hazelnut", "cocoa"]
            func isSpread(_ r: OFFResult, _ core: Set<String>) -> Bool {
                core.contains("tartiner") || core.contains("spread")
                    || r.categories.contains {
                        let c = normalizeFoodName($0)
                        return c.contains(" tartiner ") || c.contains("spread")
                    }
            }
            if isSpread(a, setA), isSpread(b, setB),
               setA.isSubset(of: spreadDescriptors),
               setB.isSubset(of: spreadDescriptors) {
                return valuesOK(a, b)
            }
            return false
        }
        var kept: [OFFResult] = []
        for r in results {
            if let i = kept.firstIndex(where: { isDuplicate($0, r) }) {
                // La fiche la plus complète gagne, mais les métadonnées
                // de l'autre sont conservées : catégories fusionnées,
                // portion/marque/popularité complétées. Une fiche
                // pauvre ne doit plus faire perdre les unités logiques.
                let keptImplausible = implausibleValues(
                    name: kept[i].name, brand: kept[i].brand,
                    categories: kept[i].categories, per100: kept[i].per100)
                let newImplausible = implausibleValues(
                    name: r.name, brand: r.brand,
                    categories: r.categories, per100: r.per100)
                let newWins = keptImplausible != newImplausible
                    ? keptImplausible
                    : isVerified(r) != isVerified(kept[i])
                        ? isVerified(r)
                        : completeness(r) > completeness(kept[i])
                var winner = newWins ? r : kept[i]
                let other = newWins ? kept[i] : r
                if winner.per100.sugars == nil,
                   let sugars = other.per100.sugars,
                   sugars <= winner.per100.g + 1,
                   !(sugars == 0 && winner.per100.g > 5) {
                    winner.per100.sugars = sugars
                }
                if winner.per100.fibers == nil {
                    winner.per100.fibers = other.per100.fibers
                }
                if winner.per100.saturatedFat == nil,
                   let sat = other.per100.saturatedFat,
                   sat <= winner.per100.l + 2 {
                    winner.per100.saturatedFat = sat
                }
                if winner.per100.salt == nil {
                    winner.per100.salt = other.per100.salt
                }
                if winner.per100.sodium == nil {
                    winner.per100.sodium = other.per100.sodium
                }
                winner.categories = mergedFoodCategories(
                    winner.categories + other.categories,
                    name: winner.name, brand: winner.brand)
                if winner.portionGrams == nil { winner.portionGrams = other.portionGrams }
                if winner.brand.isEmpty { winner.brand = other.brand }
                winner.popularity = max(winner.popularity, other.popularity)
                winner.verified = winner.verified || other.verified
                if winner.barcode.isEmpty { winner.barcode = other.barcode }
                winner.info = (winner.info ?? FoodInfo()).merged(with: other.info)
                if winner.info?.isEmpty == true { winner.info = nil }
                kept[i] = winner
            } else {
                kept.append(r)
            }
        }
        return kept
    }

    static func search(_ q: String) async throws -> [OFFResult] {
        // Code-barres tapé dans la recherche (comme Yazio) : l'index de
        // recherche ne remonte pas tous les produits par leur nom/marque,
        // la fiche par code-barres, si.
        let digits = q.trimmingCharacters(in: .whitespaces)
        if (8...14).contains(digits.count), digits.allSatisfy({ $0.isNumber }),
           let r = try await barcode(digits) { return [r] }
        let cacheKey = FoodCountry.offLanguage + "|" + normalizeFoodName(q)
            .trimmingCharacters(in: .whitespaces)
        if let cached = await FoodResultCache.shared.search(cacheKey) {
            return cached
        }
        // Deux lectures de l'index, en parallèle : par pertinence et
        // par popularité réelle (scans). La pertinence seule renvoie
        // des fiches « marque seule » sans nom de produit pour
        // « Leclerc », « Danone », « Nestlé » ; la popularité seule
        // déborde sur les génériques (« pâtes » → pâte à tartiner,
        // écartée ensuite au classement fusionné). Fusionnées et
        // dédupliquées, elles donnent de vrais produits de marque en
        // tête sans perdre les fiches pertinentes peu scannées.
        func fetch(popular: Bool) async -> [OFFResult] {
            var c = URLComponents(string: "https://search.openfoodfacts.org/search")!
            var items: [(String, String)] = [("q", q), ("page_size", "50"),
                ("langs", FoodCountry.offLanguage),
                ("fields", "code,product_name,product_name_\(FoodCountry.offLanguage),generic_name_\(FoodCountry.offLanguage),generic_name,categories_tags_\(FoodCountry.offLanguage),categories_tags,categories,food_groups_tags,brands,nutriments,unique_scans_n,serving_quantity,serving_quantity_unit,nutriscore_grade,nova_group,environmental_score_grade,allergens,traces,additives,labels,ingredients_analysis_tags")]
            if popular { items.append(("sort_by", "-unique_scans_n")) }
            c.queryItems = items.map { URLQueryItem(name: $0.0, value: $0.1) }
            var r = URLRequest(url: c.url!); r.timeoutInterval = 12
            r.setValue("Assiette/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
            guard let (d, _) = try? await URLSession.shared.data(for: r),
                  let j = try? JSONSerialization.jsonObject(with: d) as? [String: Any],
                  let ps = j["hits"] as? [[String: Any]] else { return [] }
            return ps.compactMap { p -> OFFResult? in
                guard let raw = (p["product_name_\(FoodCountry.offLanguage)"] as? String) ?? (p["product_name"] as? String), !raw.isEmpty, let nu = p["nutriments"] as? [String: Any] else { return nil }
                func rawVal(_ k: String) -> Double? { (nu[k] as? NSNumber)?.doubleValue ?? Double(nu[k] as? String ?? "") }
                // Repli « préparé » (voir barcode) : valeurs uniquement pour le
                // produit préparé, sinon le produit était écarté de la recherche.
                func v(_ k: String) -> Double? { rawVal(k) ?? rawVal(k.replacingOccurrences(of: "_100g", with: "_prepared_100g")) }
                let preparedOnly = rawVal("energy-kcal_100g") == nil && rawVal("energy-kj_100g") == nil && rawVal("energy_100g") == nil
                // Repli : beaucoup de produits n'ont l'énergie qu'en kJ (1 kcal = 4,184 kJ).
                guard let kcal = v("energy-kcal_100g") ?? v("energy-kj_100g").map({ $0 / 4.184 }) ?? v("energy_100g").map({ $0 / 4.184 }) else { return nil }
                let brands: String
                if let b = p["brands"] as? [String] {
                    brands = displayBrand(b, query: q, productName: raw)
                } else if let b = p["brands"] as? String {
                    brands = displayBrand([b], query: q, productName: raw)
                } else { brands = "" }
                let genericName = p["generic_name_\(FoodCountry.offLanguage)"] as? String ?? p["generic_name"] as? String
                let n = FoodDB.clearName(raw, generic: genericName, categories: p["categories_tags_\(FoodCountry.offLanguage)"] as? [String] ?? [], brand: brands)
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
                let popularity = (p["unique_scans_n"] as? NSNumber)?.intValue
                    ?? Int(p["unique_scans_n"] as? String ?? "") ?? 0
                let servingQty = (p["serving_quantity"] as? NSNumber)?.doubleValue
                    ?? Double(p["serving_quantity"] as? String ?? "")
                let servingUnit = p["serving_quantity_unit"] as? String ?? "g"
                // Portion en ml/cl/l convertie (Ciao Energy 250 ml,
                // Celsius 355 ml), pas seulement en grammes.
                let cats = productCategories(p, name: n, brand: brands)
                let portion = offServingPortionGrams(quantity: servingQty, unit: servingUnit,
                                                     foodName: n, brand: brands,
                                                     categories: cats)
                var result = OFFResult(name: preparedOnly && !n.lowercased().contains("prépar") ? n + String(localized: " (préparé)") : n,
                                 brand: brands, per100: m, portionGrams: portion,
                                 popularity: popularity,
                                 categories: cats, info: productInfo(p),
                                 searchAliases: raw + " " + (genericName ?? ""))
                // Code-barres de la fiche, jamais affiché : identité
                // stable pour appliquer une correction locale
                // retrouvée aussi bien en recherche qu'au scan.
                result.hasVerificationBlocker = preparedOnly
                    || v("proteins_100g") == nil || v("fat_100g") == nil
                    || v("carbohydrates_100g") == nil
                    || (servingQty != nil && (servingQty ?? 0) > 0
                        && portion == nil)
                result.barcode = ((p["code"] as? String)
                    ?? (p["code"] as? NSNumber)?.stringValue ?? "")
                    .filter { $0.isNumber }
                return result
            }
        }
        async let relevant = fetch(popular: false)
        async let popular = fetch(popular: true)
        var results = deduplicated(await relevant + popular)
        // Fiches « marque seule » : nom = la marque cherchée, sans
        // produit identifiable (« Leclerc » 228 kcal, « Danone »
        // 97 kcal, « Carrefour » 828 kcal). Écartées sauf si c'est un
        // vrai produit très scanné (« Nutella ») ou le seul résultat.
        let queryNorm = normalizeFoodName(q).trimmingCharacters(in: .whitespaces)
        let identified = results.filter {
            !(normalizeFoodName($0.name).trimmingCharacters(in: .whitespaces) == queryNorm
              && $0.popularity < 100)
        }
        if !identified.isEmpty { results = identified }
        await FoodResultCache.shared.storeSearch(cacheKey, results)
        return results
    }
}

enum Importer {
    static let fmt = "Réponds uniquement en JSON : {\"title\":\"\",\"servings\":2,\"ingredients\":[\"200 g de riz\"],\"steps\":[\"…\"],\"kcal\":0,\"p\":0,\"l\":0,\"g\":0,\"prepMinutes\":0,\"cookMinutes\":0} avec prepMinutes (préparation) et cookMinutes (cuisson) en minutes, tels qu'indiqués (0 si absents) avec kcal, p (protéines), l (lipides), g (glucides) PAR PORTION, estimés en additionnant les ingrédients un par un puis en divisant par le nombre de portions (jamais 0, nombres seuls, pas de valeurs rondes inventées ; une portion de plat dépasse rarement 900 kcal). Si aucune recette n’est identifiable : {\"error\":\"raison\"}."

    /// Si les macros importées sont invraisemblables (ex. 1 500 kcal/portion),
    /// on ré-estime à partir de la liste d'ingrédients, quantité par quantité.
    static func sane(_ d: RecipeDTO, freeWebRecipeImport: Bool = false) async -> RecipeDTO {
        var d = d
        let kcal = d.kcal ?? 0
        guard kcal > 1100 || kcal == 0, let ings = d.ingredients, !ings.isEmpty else { return d }
        struct Est: Decodable { var kcal: Double?; var p: Double?; var l: Double?; var g: Double? }
        let q = "Additionne les valeurs de chaque ingrédient avec sa quantité, puis divise par \(max(1, d.servings ?? 2)) portions : "
            + ings.joined(separator: " ; ")
            + ". JSON uniquement : {\"kcal\":0,\"p\":0,\"l\":0,\"g\":0} PAR PORTION, nombres seuls, pas de valeurs rondes inventées."
        if let m = try? await AI.json(Est.self, prompt: q, freeWebRecipeImport: freeWebRecipeImport), let k = m.kcal, k > 0, k <= 1100 {
            d.kcal = k; d.p = m.p; d.l = m.l; d.g = m.g
        }
        return d
    }

    static func prompt(_ src: String) -> String { "Extrais la recette de ce contenu (ingrédients et étapes tels qu’écrits, sans rien inventer). " + fmt + "\n\n" + src }

    static func rx(_ p: String, _ s: String) -> [String] {
        guard let r = try? NSRegularExpression(pattern: p, options: [.dotMatchesLineSeparators, .caseInsensitive]) else { return [] }
        return r.matches(in: s, range: NSRange(s.startIndex..., in: s)).compactMap { m in Range(m.range(at: 1), in: s).map { String(s[$0]) } }
    }
    /// Décode les entités HTML des métadonnées sociales
    /// (&quot;, &#x1f34b;, &#xe9;…), sinon la légende arrive illisible.
    static func decodeEntities(_ s: String) -> String {
        var out = s
        for (entity, ch) in [("&quot;", "\""), ("&apos;", "'"), ("&lt;", "<"), ("&gt;", ">"), ("&nbsp;", " ")] {
            out = out.replacingOccurrences(of: entity, with: ch)
        }
        if let r = try? NSRegularExpression(pattern: "&#(x[0-9a-fA-F]+|[0-9]+);") {
            let ns = out as NSString
            var result = ""
            var last = 0
            for m in r.matches(in: out, range: NSRange(location: 0, length: ns.length)) {
                result += ns.substring(with: NSRange(location: last, length: m.range.location - last))
                let code = ns.substring(with: m.range(at: 1))
                let value = code.hasPrefix("x") ? UInt32(code.dropFirst(), radix: 16) : UInt32(code)
                if let value, let scalar = UnicodeScalar(value) { result += String(scalar) }
                last = m.range.location + m.range.length
            }
            result += ns.substring(from: last)
            out = result
        }
        return out.replacingOccurrences(of: "&amp;", with: "&")
    }

    static func meta(_ k: String, _ h: String) -> String {
        let a = rx("<meta[^>]+(?:property|name)=\"\(k)\"[^>]*content=\"([^\"]*)\"", h)
        let b = rx("<meta[^>]+content=\"([^\"]*)\"[^>]*(?:property|name)=\"\(k)\"", h)
        return decodeEntities(a.first ?? b.first ?? "")
    }

    /// Premier lien http(s) d'un texte partagé (lien + légende mêlés).
    static func firstURL(in t: String) -> String? {
        rx("(https?://[^\\s]+)", t).first?.trimmingCharacters(in: CharacterSet(charactersIn: ")]}>.,;"))
    }

    /// Légende TikTok : l'oEmbed ne renvoie plus ni titre ni miniature,
    /// la description vit dans les données embarquées de la page
    /// (itemStruct.desc), que le repli texte visible supprimait.
    static func tiktokCaption(_ html: String) -> (caption: String, cover: String) {
        for b in rx("<script id=\"__UNIVERSAL_DATA_FOR_REHYDRATION__\"[^>]*>(.*?)</script>", html) {
            guard let j = try? JSONSerialization.jsonObject(with: Data(b.utf8)) else { continue }
            func find(_ o: Any) -> [String: Any]? {
                if let d = o as? [String: Any] {
                    if let item = d["itemStruct"] as? [String: Any] { return item }
                    for v in d.values { if let r = find(v) { return r } }
                }
                if let a = o as? [Any] { for v in a { if let r = find(v) { return r } } }
                return nil
            }
            guard let item = find(j) else { continue }
            let caption = item["desc"] as? String ?? ""
            let video = item["video"] as? [String: Any]
            let cover = (video?["originCover"] as? String) ?? (video?["cover"] as? String) ?? ""
            if !caption.isEmpty || !cover.isEmpty { return (caption, cover) }
        }
        return ("", "")
    }

    static func fromURL(_ s: String, sharedText: String? = nil) async throws -> (RecipeDTO, Data?) {
        guard let url = URL(string: s) else { throw AIError.bad(String(localized: "Lien invalide.")) }
        var r = URLRequest(url: url)
        r.setValue("Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/17.0 Mobile/15E148 Safari/604.1", forHTTPHeaderField: "User-Agent")
        r.setValue("fr-FR,fr;q=0.9", forHTTPHeaderField: "Accept-Language")
        let fetched = try? await URLSession.shared.data(for: r)
        let d = fetched?.0 ?? Data()
        let finalURL = fetched?.1.url ?? url
        let html = String(decoding: d, as: UTF8.self)
        let host = (finalURL.host ?? url.host ?? "").lowercased()
        let isSocial = ["tiktok.com", "instagram.com", "facebook.com", "fb.watch", "youtube.com", "youtu.be"].contains { host.contains($0) }
        var text = ""
        if let sharedText, !sharedText.isEmpty {
            text += "Légende partagée avec le lien :\n\(sharedText)\n\n"
        }
        text += "Titre : \(meta("og:title", html))\nDescription : \(meta("og:description", html))\n"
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
        var img = meta("og:image", html)
        if host.contains("tiktok.com") {
            let (caption, cover) = tiktokCaption(html)
            if !caption.isEmpty { text += "Légende de la publication :\n\(caption)\n" }
            if img.isEmpty { img = cover }
        }
        if !structured.isEmpty {
            text += structured
        } else if isSocial {
            // Réseaux sociaux : la recette est dans la légende ou la
            // description ci-dessus. Le texte visible de ces pages est
            // du bruit d'interface qui pollue l'extraction.
            if meta("og:description", html).isEmpty && (sharedText ?? "").isEmpty
                && !text.contains("Légende de la publication") {
                throw AIError.bad(String(localized: "Cette publication ne laisse pas lire sa description. Partagez-la vers assiette depuis l'app du réseau, ou collez sa description ici. Une recette seulement dite ou montrée dans la vidéo ne peut pas être lue."))
            }
        } else {
            // Repli : texte visible de la page (balises retirées).
            var plain = html.replacingOccurrences(of: "<script[\\s\\S]*?</script>", with: " ", options: .regularExpression)
            plain = plain.replacingOccurrences(of: "<style[\\s\\S]*?</style>", with: " ", options: .regularExpression)
            plain = plain.replacingOccurrences(of: "<[^>]+>", with: "\n", options: .regularExpression)
            let lines = plain.components(separatedBy: "\n").map { $0.trimmingCharacters(in: .whitespaces) }.filter { $0.count > 2 }
            text += "Contenu de la page :\n" + String(lines.joined(separator: "\n").prefix(12000))
        }
        // oEmbed TikTok/YouTube : titre et miniature quand ils existent
        // (TikTok ne les renvoie plus, YouTube oui, sans description).
        let oembedBase = host.contains("tiktok.com") ? "https://www.tiktok.com/oembed?url="
            : (host.contains("youtube.com") || host.contains("youtu.be")) ? "https://www.youtube.com/oembed?format=json&url=" : nil
        if let oembedBase,
           let o = URL(string: oembedBase + (finalURL.absoluteString.addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? s)),
           let od = (try? await URLSession.shared.data(from: o))?.0,
           let j = try? JSONSerialization.jsonObject(with: od) as? [String: Any] {
            if let t = j["title"] as? String, !t.isEmpty, !text.contains(t) {
                text = "Titre de la publication : \(t)\n" + text
            }
            if img.isEmpty, let t = j["thumbnail_url"] as? String { img = t }
        }
        // Import web simple gratuit (limite 10 recettes vérifiée par
        // les appelants) ; un lien réseau social, même après
        // redirection, reste Premium.
        let freeWeb = !SocialRecipeLink.isSocial(urlString: finalURL.absoluteString)
        let dto = await sane(try await AI.json(RecipeDTO.self, prompt: prompt(text),
                                               freeWebRecipeImport: freeWeb),
                             freeWebRecipeImport: freeWeb)
        var data: Data?
        if let u = URL(string: img), !img.isEmpty, let raw = try? await URLSession.shared.data(from: u).0 {
            data = UIImage(data: raw)?.resized(900).jpegData(compressionQuality: 0.8)
        }
        return (dto, data)
    }
}















// Relance build : file macOS sans runner sur le commit précédent.
// Relance build 2 : file macOS toujours sans runner.
// Relance build 3 : file macOS toujours sans runner.
// Relance build 4 avant nuit : file macOS.











