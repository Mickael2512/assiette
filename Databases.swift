import SwiftUI
import VisionKit


/// Pays de la base alimentaire : réglage manuel ou automatique (langue appareil).
enum FoodCountry: String, CaseIterable {
    case auto, fr, us, de, it, jp, es
    var title: String {
        switch self {
        case .auto: return String(localized: "Automatique")
        case .fr: return String(localized: "France")
        case .us: return String(localized: "États-Unis")
        case .de: return String(localized: "Allemagne")
        case .it: return String(localized: "Italie")
        case .jp: return String(localized: "Japon")
        case .es: return String(localized: "Espagne")
        }
    }
    private static var saved: String {
        UserDefaults.standard.string(forKey: "foodCountry") ?? "auto"
    }
    private static var preferredLanguage: String {
        String(Locale.preferredLanguages.first?.prefix(2) ?? "fr")
    }
    /// Base embarquée effective : fr, en, de, it, ja ou es.
    /// Automatique suit d'abord le pays de l'iPhone (région iOS),
    /// puis la langue. Russe et chinois n'ont pas de base embarquée :
    /// repli anglais (base internationale), plus jamais français.
    static var effective: String {
        switch saved {
        case "fr": return "fr"
        case "us": return "en"
        case "de": return "de"
        case "it": return "it"
        case "jp": return "ja"
        case "es": return "es"
        default:
            switch Locale.current.region?.identifier ?? "" {
            case "FR", "MC", "LU": return "fr"
            case "US", "GB", "IE", "AU", "NZ": return "en"
            case "DE", "AT": return "de"
            case "IT": return "it"
            case "JP": return "ja"
            case "ES", "MX", "AR", "CL", "CO", "PE", "VE", "EC", "GT",
                 "CU", "BO", "DO", "HN", "PY", "SV", "NI", "CR", "PA",
                 "UY", "PR": return "es"
            case "BE", "CH", "CA":
                return ["fr", "en", "de", "it"].contains(preferredLanguage)
                    ? preferredLanguage : "en"
            default:
                return ["fr", "en", "de", "it", "ja", "es"].contains(preferredLanguage)
                    ? preferredLanguage : "en"
            }
        }
    }
    /// Langue Open Food Facts : celle de l'utilisateur quand elle est
    /// parlée par l'app (russe et chinois compris), sinon celle de la
    /// base choisie manuellement.
    static var offLanguage: String {
        if saved != "auto" { return effective }
        return ["fr", "en", "de", "it", "ja", "es", "ru", "zh"].contains(preferredLanguage)
            ? preferredLanguage : effective
    }
}

extension FoodDB {
    /// Recherche d'un produit par code-barres dans Open Food Facts.
    /// Nom clair façon Yazio : catégorie en tête si absente (« Compote
    /// pomme pêche »), abréviations développées (SSA = sans sucres ajoutés).
    /// Mots collés connus pour séparer les noms en majuscules sans
    /// espaces (« ECREMEORIGINE » → « écrémé origine », ensuite
    /// l'origine marketing est retirée).
    private static let gluedWords = ["producteurs", "responsable",
        "solidaires", "solidaire", "tartiner", "noisettes", "chocolat",
        "fromage", "compote", "biscuits", "yaourt", "poulet", "jambon",
        "origine", "filiere", "france", "ecreme", "entier", "nature",
        "demi", "lait", "bio"]
    /// Slogans et mentions marketing retirés du nom affiché : ils ne
    /// décrivent pas l'aliment (« origine France », « filière
    /// responsable », « pour soutenir nos producteurs »…). Les
    /// descripteurs utiles (bio, demi-écrémé, équitable, parfum,
    /// variante) sont conservés.
    private static let marketingPhrases: [[String]] = [
        ["pour", "soutenir", "nos", "producteurs"],
        ["soutenir", "nos", "producteurs"],
        ["origine", "france"], ["filiere", "responsable"],
        ["produit", "en", "france"], ["fabrique", "en", "france"],
        ["elabore", "en", "france"], ["commerce", "equitable"],
        ["nouvelle", "recette"], ["recette", "amelioree"],
        ["format", "familial"], ["maxi", "format"],
        ["solidaires"], ["solidaire"], ["nouveau"], ["nouvelle"],
        // Matériau d'emballage dans le nom (« Coca-Cola Plastic »,
        // capture 18/12) : ne décrit pas l'aliment.
        ["plastic"], ["plastique"], ["aluminium"], ["aluminum"],
    ]
    /// Accents restaurés pour les mots courants écrits sans accent
    /// dans les fiches en majuscules (« DEMI ECREME »).
    private static let accentRestore: [String: String] = [
        "ecreme": "écrémé", "allege": "allégé", "proteine": "protéine",
        "proteines": "protéines", "cereale": "céréale",
        "cereales": "céréales", "legume": "légume", "legumes": "légumes",
        "prepares": "préparés", "prepare": "préparé", "sucree": "sucrée",
        "salee": "salée", "fume": "fumé", "fumee": "fumée",
        "grille": "grillé", "grillee": "grillée", "poele": "poêlé",
        "poelee": "poêlée", "rape": "râpé", "rapee": "râpée",
        "hache": "haché", "hachee": "hachée", "seche": "séché",
        "sechee": "séchée", "aromatise": "aromatisé",
        "aromatisee": "aromatisée", "pasteurise": "pasteurisé",
        "pasteurisee": "pasteurisée", "sterilise": "stérilisé",
        "sterilisee": "stérilisée", "homogeneise": "homogénéisé",
        "homogeneisee": "homogénéisée", "equitable": "équitable", "degre": "degré",
        "repere": "repère", "delicate": "délicate",
    ]

    /// Nettoie un nom de produit pour l'affichage : mots collés
    /// séparés, marque dupliquée en préfixe retirée, slogans et
    /// quantités d'emballage retirés, majuscules criardes ramenées
    /// en casse normale, accents courants restaurés. Aucun mot
    /// inventé : on ne fait que retirer et réécrire la casse.
    static func cleanedProductName(_ raw: String, brand: String = "") -> String {
        // Quantités d'emballage d'abord (« 50 cL », « 4x125g »),
        // avant de séparer les mots collés qui les casseraient.
        var work = raw
        for pattern in [#"\b\d+\s*x\s*\d+\s*(?:cl|ml|kg|mg|g|l)\b"#,
                        #"\d+(?:[.,]\d+)?\s*(?:cl|ml|kg|mg|g|l)\b"#] {
            work = work.replacingOccurrences(
                of: pattern, with: " ",
                options: [.regularExpression, .caseInsensitive])
        }
        // Séparer les mots collés : minuscule→majuscule (« BioLAIT »),
        // majuscules→mot capitalisé (« PRODUCTEURSFilière »),
        // lettre↔chiffre (« responsable50 »).
        var spaced = ""
        let chars = Array(work)
        for (idx, ch) in chars.enumerated() {
            if idx > 0 {
                let p = chars[idx - 1]
                let next: Character? = idx + 1 < chars.count
                    ? chars[idx + 1] : nil
                if (p.isLowercase && ch.isUppercase)
                    || (p.isUppercase && ch.isUppercase
                        && next?.isLowercase == true)
                    || (p.isLetter && ch.isNumber)
                    || (p.isNumber && ch.isLetter) {
                    spaced.append(" ")
                }
            }
            spaced.append(ch)
        }
        // Jetons : ponctuation séparatrice, tiret et apostrophe
        // internes conservés (« demi-écrémé », « l'ancienne »),
        // fraction « 1/2 » et pourcentage « 0 % » conservés.
        var tokens: [String] = []
        for part in spaced.split(whereSeparator: { $0.isWhitespace }) {
            var t = String(part).trimmingCharacters(
                in: CharacterSet(charactersIn: ",;:()[]{}«»\"“”"))
            if t.hasSuffix(".") && !t.dropLast().contains(".") {
                t = String(t.dropLast())
            }
            if !t.isEmpty { tokens.append(t) }
        }
        // Longs mots en majuscules collés : segmentation par mots
        // connus, seulement si elle couvre tout le jeton.
        func segment(_ token: String) -> [String] {
            let folded = normalizeFoodName(token)
                .trimmingCharacters(in: .whitespaces)
            guard token.count > 8, folded.count == token.count,
                  token == token.uppercased() else { return [token] }
            var rest = folded
            var out: [String] = []
            while !rest.isEmpty {
                guard let w = gluedWords.first(where: { rest.hasPrefix($0) })
                else { return [token] }
                out.append(w)
                rest = String(rest.dropFirst(w.count))
            }
            return out.count > 1 ? out : [token]
        }
        tokens = tokens.flatMap(segment)
        func folded(_ t: String) -> String {
            normalizeFoodName(t).trimmingCharacters(in: .whitespaces)
        }
        // Slogans marketing.
        for phrase in marketingPhrases {
            var i = 0
            while i + phrase.count <= tokens.count {
                if (0..<phrase.count).allSatisfy({
                    folded(tokens[i + $0]) == phrase[$0]
                }) {
                    tokens.removeSubrange(i..<(i + phrase.count))
                } else { i += 1 }
            }
        }
        // Quantités d'emballage : « 50 cl », « 500ml » déjà séparé,
        // « x12 », « lot de 4 ». Le pourcentage et la fraction
        // (« 0 % », « 1/2 écrémé ») décrivent le produit : gardés.
        let units: Set<String> = ["g", "kg", "mg", "ml", "cl", "l",
            "gr", "gramme", "grammes", "litre", "litres",
            "liter", "liters"]
        var kept: [String] = []
        var i = 0
        while i < tokens.count {
            let f = folded(tokens[i])
            let isNumber = !f.isEmpty && f.allSatisfy({ $0.isNumber })
            if isNumber, i + 1 < tokens.count,
               units.contains(folded(tokens[i + 1])) {
                i += 2; continue
            }
            if (f == "x" || f == "lot" || f == "pack"), i + 1 < tokens.count,
               folded(tokens[i + 1]).allSatisfy({ $0.isNumber }) {
                i += 2; continue
            }
            if f.hasPrefix("x"), f.count > 1,
               f.dropFirst().allSatisfy({ $0.isNumber }) {
                i += 1; continue
            }
            kept.append(tokens[i]); i += 1
        }
        tokens = kept
        // Marque dupliquée en préfixe (« Auchan Bio lait… », marque
        // Auchan affichée à part). Jamais si le nom EST la marque
        // (« Nutella », « Coca-Cola » : il ne resterait rien).
        // Seulement si ce qui suit est un nom d'aliment générique :
        // « Monster Energy », « Coca-Cola Zéro » gardent leur marque,
        // elle fait partie du nom du produit.
        let genericHeads: Set<String> = ["bio", "lait", "yaourt",
            "fromage", "compote", "jus", "biscuits", "pate", "pain",
            "riz", "soupe", "confiture", "beurre", "creme", "poulet",
            "jambon", "thon", "saumon", "cafe", "the", "chocolat",
            "cereales", "muesli"]
        let brandTokens = searchTokens(brand)
        if !brandTokens.isEmpty,
           tokens.count >= brandTokens.count + 2,
           (0..<brandTokens.count).allSatisfy({
               folded(tokens[$0]) == brandTokens[$0]
           }),
           genericHeads.contains(folded(tokens[brandTokens.count])) {
            tokens.removeFirst(brandTokens.count)
        }
        // « SSA » développé, « demi écrémé » et « 1/2 écrémé »
        // harmonisés, accents courants restaurés.
        var words: [String] = []
        var j = 0
        while j < tokens.count {
            let f = folded(tokens[j])
            if f == "ssa" {
                words += ["sans", "sucres", "ajoutés"]; j += 1; continue
            }
            if tokens[j].range(of: #"^\d+\.\d+$"#,
                               options: .regularExpression) != nil {
                words.append(tokens[j].replacingOccurrences(of: ".",
                                                            with: ","))
                j += 1; continue
            }
            if f == "degre", j + 1 < tokens.count,
               folded(tokens[j + 1]) == "alcool" {
                words += ["degré", "d'alcool"]; j += 2; continue
            }
            if (f == "demi" || tokens[j] == "1/2"), j + 1 < tokens.count,
               folded(tokens[j + 1]) == "ecreme" {
                words.append("demi-écrémé"); j += 2; continue
            }
            words.append(accentRestore[f] ?? tokens[j]); j += 1
        }
        // « Bio lait… » → « Lait… bio » : le descripteur suit le nom.
        if words.count > 2, folded(words[0]) == "bio" {
            words.removeFirst()
            if !words.contains(where: { folded($0) == "bio" }) {
                words.append("bio")
            }
        }
        // Casse : les mots tout en majuscules redescendent en
        // minuscules (sauf sigles courts : UHT, AB…), première
        // lettre en majuscule. Les noms déjà en casse normale
        // (« Blanc de Poulet - Doré au Four ») sont conservés.
        words = words.map { w in
            let letters = w.filter { $0.isLetter }
            if letters.count > 3, w == w.uppercased() {
                return w.lowercased()
            }
            return w
        }
        // Doublons consécutifs (« lait lait »).
        var deduped: [String] = []
        for w in words where deduped.last.map({ folded($0) }) != folded(w) {
            deduped.append(w)
        }
        var result = deduped.joined(separator: " ")
            .replacingOccurrences(of: " - ", with: " ")
        if let first = result.first, first.isLowercase {
            result = first.uppercased() + result.dropFirst()
        }
        return result
    }

    /// Nom affiché d'un produit de marque, façon Yazio : le nom
    /// générique propre est préféré quand le nom brut est un pavé
    /// marketing (« Auchan BioLAIT DEMI ECREMEORIGINE FRANCE
    /// SOLIDAIRES…50 cL » → « Lait équitable demi-écrémé », marque
    /// Auchan Bio à part) ; un nom court de marque garde sa
    /// dénomination en précision (« Nutella, Pâte à tartiner… ») ;
    /// un nom déjà descriptif et propre est conservé tel quel
    /// (« Blanc de Poulet Doré au Four »). Le nettoyage a lieu à
    /// l'ingestion (recherche et scan), jamais par frappe, et le
    /// nom d'origine reste cherchable via `searchAliases`.
    static func clearName(_ raw: String, generic: String?,
                          categories: [String],
                          brand: String = "") -> String {
        let rawClean = cleanedProductName(raw, brand: brand)
        var name = rawClean
        if let g = generic?.trimmingCharacters(in: .whitespaces),
           !g.isEmpty {
            let genClean = cleanedProductName(g, brand: brand)
            let nRaw = normalizeFoodName(rawClean)
            let nGen = normalizeFoodName(genClean)
            let rawTokens = searchTokens(rawClean)
            let genTokens = searchTokens(genClean)
            let overlap = Set(rawTokens).intersection(genTokens)
                .subtracting(["de", "du", "des", "a", "au", "aux", "et",
                              "la", "le", "les", "en"])
            let letters = raw.filter { $0.isLetter }
            let upperRatio = letters.isEmpty ? 0
                : Double(letters.filter { $0.isUppercase }.count)
                    / Double(letters.count)
            let rawDirty = raw.count > 48 || searchTokens(raw).count > 7
                || upperRatio > 0.5
            if nGen.contains(nRaw), genClean.count > rawClean.count {
                name = genClean
            } else if rawDirty, genTokens.count >= 2,
                      genClean.count <= rawClean.count + 12, !overlap.isEmpty {
                // Pavé marketing : le générique propre gagne, le
                // descripteur bio du nom brut est conservé s'il
                // n'est ni dans le générique ni dans la marque.
                name = genClean
                if searchTokens(raw).contains("bio"),
                   !genTokens.contains("bio"),
                   !searchTokens(brand).contains("bio") {
                    name += " bio"
                }
            } else if !nRaw.contains(nGen),
                      rawClean.contains(where: { $0.isLetter }),
                      // Seulement derrière un nom court / nom de
                      // marque (« Nutella ») : coller la dénomination
                      // derrière un nom déjà descriptif le reléguait
                      // loin derrière les génériques (capture 18/12).
                      rawTokens.count <= 2,
                      genClean.count > rawClean.count + 4 {
                name = rawClean + ", " + genClean
            }
        }
        let map = ["Compotes": "Compote", "Yaourts": "Yaourt", "Fromages blancs": "Fromage blanc",
                   "Biscuits": "Biscuits", "Céréales": "Céréales", "Jus de fruits": "Jus",
                   "Soupes": "Soupe", "Plats préparés": "Plat préparé", "Barres": "Barre",
                   "Purées": "Purée", "Confitures": "Confiture", "Chocolats": "Chocolat"]
        for cat in categories.reversed() {
            if let prefix = map[cat], !name.lowercased().hasPrefix(prefix.lowercased()) {
                name = prefix + " " + name.prefix(1).lowercased() + name.dropFirst()
                break
            }
        }
        return name.isEmpty ? raw.trimmingCharacters(in: .whitespaces) : name
    }

    /// Scan code-barres : une fiche classique embarquée contrôlée
    /// sur l'emballage pour ce code exact prime sur la fiche en
    /// ligne (Skyr nature Danone, capture 19/12 : 41 kcal en ligne
    /// contre 51 sur l'emballage). Scores et catégories de la fiche
    /// en ligne sont conservés quand elle répond ; hors-ligne, la
    /// fiche embarquée répond seule. Jamais de source affichée.
    static func barcode(_ code: String) async throws -> OFFResult? {
        let digits = code.filter { $0.isNumber }
        if let classic = FastFood.rows.first(where: {
            !$0.barcode.isEmpty && $0.barcode == digits
        }) {
            var result = classic
            result.categories = mergedFoodCategories(
                result.categories, name: result.name, brand: result.brand)
            if let online = (try? await barcodeOnline(code)) ?? nil {
                result.info = online.info
                result.popularity = online.popularity
                result.categories = mergedFoodCategories(
                    result.categories + online.categories,
                    name: result.name, brand: result.brand)
            }
            return result
        }
        return try await barcodeOnline(code)
    }

    private static func barcodeOnline(_ code: String) async throws -> OFFResult? {
        let cacheKey = FoodCountry.offLanguage + "|" + code
        if let cached = await FoodResultCache.shared.barcode(cacheKey) {
            return cached
        }
        var r = URLRequest(url: URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=product_name,product_name_\(FoodCountry.offLanguage),generic_name_\(FoodCountry.offLanguage),generic_name,categories_tags_\(FoodCountry.offLanguage),categories_tags,categories,food_groups_tags,pnns_groups_2_tags,brands,nutriments,unique_scans_n,serving_quantity,serving_quantity_unit,nutriscore_grade,nutrition_grades,nova_group,ecoscore_grade,allergens_tags,traces_tags,additives_tags,labels_tags,ingredients_analysis_tags")!)
        r.timeoutInterval = 12
        r.setValue("Assiette/1.0 (iOS)", forHTTPHeaderField: "User-Agent")
        let (d, _) = try await URLSession.shared.data(for: r)
        guard let j = try JSONSerialization.jsonObject(with: d) as? [String: Any], let p = j["product"] as? [String: Any],
              let nu = p["nutriments"] as? [String: Any] else { return nil }
        func rawVal(_ k: String) -> Double? { (nu[k] as? NSNumber)?.doubleValue ?? Double(nu[k] as? String ?? "") }
        // Repli « préparé » : certains produits (poudres, dosettes, plats à
        // reconstituer) n'ont leurs valeurs que pour le produit préparé
        // (energy-kcal_prepared_100g…), sans aucun champ _100g classique :
        // sans ce repli ils étaient introuvables au scan comme en recherche
        // (ex. Choco Mix Ivoria 3250391316465, 95 kcal préparé).
        func v(_ k: String) -> Double? { rawVal(k) ?? rawVal(k.replacingOccurrences(of: "_100g", with: "_prepared_100g")) }
        let preparedOnly = rawVal("energy-kcal_100g") == nil && rawVal("energy-kj_100g") == nil && rawVal("energy_100g") == nil
        // Repli : beaucoup de produits n'ont l'énergie qu'en kJ (1 kcal = 4,184 kJ).
        guard let kcal = v("energy-kcal_100g") ?? v("energy-kj_100g").map({ $0 / 4.184 }) ?? v("energy_100g").map({ $0 / 4.184 }) else { return nil }
        // Nutriments détaillés (batch 9) : Open Food Facts les donne en g/100 g ;
        // conversion en mg (× 1 000) ou µg (× 1 000 000) selon le champ Macros.
        // Champ absent = inconnu (nil). L'eau n'est pas fournie par OFF.
        let rawName = p["product_name_\(FoodCountry.offLanguage)"] as? String ?? p["product_name"] as? String ?? "Produit"
        let genericName = p["generic_name_\(FoodCountry.offLanguage)"] as? String ?? p["generic_name"] as? String
        // Marque d'abord : le nettoyage du nom retire la marque
        // dupliquée en préfixe et préfère « Auchan Bio » à « Auchan »
        // quand le produit est bio.
        let brand = displayBrand((p["brands"] as? String ?? "").components(separatedBy: ","), query: rawName, productName: rawName)
        let name = clearName(rawName, generic: genericName, categories: p["categories_tags_\(FoodCountry.offLanguage)"] as? [String] ?? [], brand: brand)
        // Valeurs du produit préparé : le dire dans le nom, pour que les
        // grammes saisis soient ceux du plat/boisson préparé, pas du sec.
        let displayName = preparedOnly && !name.lowercased().contains("prépar") ? name + String(localized: " (préparé)") : name
        let servingQty = (p["serving_quantity"] as? NSNumber)?.doubleValue
            ?? Double(p["serving_quantity"] as? String ?? "")
        let servingUnit = p["serving_quantity_unit"] as? String ?? "g"
        // Portion en ml/cl/l convertie (Ciao Energy 250 ml,
        // Celsius 355 ml), pas seulement en grammes.
        let cats = productCategories(p, name: displayName, brand: brand)
        let portion = offServingPortionGrams(quantity: servingQty, unit: servingUnit,
                                             foodName: displayName, brand: brand,
                                             categories: cats)
        var result = OFFResult(name: displayName, brand: brand,
                         per100: Macros(kcal: kcal, p: v("proteins_100g") ?? 0, l: v("fat_100g") ?? 0, g: v("carbohydrates_100g") ?? 0,
                                        water: nil, sugars: v("sugars_100g"), fibers: v("fiber_100g"),
                                        alcohol: v("alcohol_100g"), saturatedFat: v("saturated-fat_100g"),
                                        monounsaturatedFat: v("monounsaturated-fat_100g"),
                                        polyunsaturatedFat: v("polyunsaturated-fat_100g"),
                                        cholesterol: v("cholesterol_100g").map { $0 * 1000 },
                                        salt: v("salt_100g"), sodium: v("sodium_100g").map { $0 * 1000 },
                                        calcium: v("calcium_100g").map { $0 * 1000 },
                                        iron: v("iron_100g").map { $0 * 1000 },
                                        magnesium: v("magnesium_100g").map { $0 * 1000 },
                                        potassium: v("potassium_100g").map { $0 * 1000 },
                                        zinc: v("zinc_100g").map { $0 * 1000 },
                                        vitaminC: v("vitamin-c_100g").map { $0 * 1000 },
                                        vitaminD: v("vitamin-d_100g").map { $0 * 1_000_000 },
                                        vitaminE: v("vitamin-e_100g").map { $0 * 1000 },
                                        vitaminK: v("vitamin-k_100g").map { $0 * 1_000_000 }),
                         portionGrams: portion,
                         popularity: (p["unique_scans_n"] as? NSNumber)?.intValue ?? 0,
                         categories: cats, info: productInfo(p),
                         searchAliases: rawName + " " + (genericName ?? ""))
        result.hasVerificationBlocker = preparedOnly
            || v("proteins_100g") == nil || v("fat_100g") == nil
            || v("carbohydrates_100g") == nil
            || (servingQty != nil && (servingQty ?? 0) > 0
                && portion == nil)
        // Code scanné, jamais affiché : identité stable de la
        // fiche pour les corrections locales.
        result.barcode = code.filter { $0.isNumber }
        await FoodResultCache.shared.storeBarcode(cacheKey, result)
        return result
    }
}

enum Ciqual {
    static let file = URL.documentsDirectory.appending(path: "ciqual.csv")
    static var rows: [OFFResult] = []

    static func split(_ line: String, _ sep: Character) -> [String] {
        var out: [String] = [], cur = "", q = false
        for ch in line {
            if ch == "\"" { q.toggle() } else if ch == sep && !q { out.append(cur); cur = "" } else { cur.append(ch) }
        }
        out.append(cur); return out
    }
    static func num(_ s: String) -> Double {
        Double(s.replacingOccurrences(of: ",", with: ".").replacingOccurrences(of: "<", with: "").trimmingCharacters(in: .whitespaces)) ?? 0
    }
    /// Champ optionnel de l'extrait embarqué : vide = inconnu (nil), sinon nombre.
    static func optNum(_ s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return nil }
        return Double(t.replacingOccurrences(of: ",", with: "."))
    }
    /// Vrai quand les lignes viennent d'un fichier importé manuellement (il prime sur la base embarquée).
    static var manualLoaded = false

    static func parse(_ t: String) -> [OFFResult] {
        let lines = t.split(whereSeparator: \.isNewline).map(String.init)
        guard let h = lines.first else { return [] }
        // Base embarquée (batch 9) : 24 colonnes positionnelles
        // nom;kcal;p;g;l;eau;sucres;fibres;alcool;ags;agmi;agpi;cholesterol;
        // sel;sodium;calcium;fer;magnesium;potassium;zinc;vitC;vitD;vitE;vitK
        // (champ vide = inconnu ; 0 = traces ou sous le seuil).
        // Attention : p;g;l dans le fichier, Macros(kcal:p:l:g:) dans le code.
        if h.hasPrefix("nom;kcal;p;g;l;") {
            return lines.dropFirst().compactMap { ln -> OFFResult? in
                let c = split(ln, ";")
                guard c.count >= 24 else { return nil }
                return OFFResult(name: c[0], brand: "", per100: Macros(
                    kcal: num(c[1]), p: num(c[2]), l: num(c[4]), g: num(c[3]),
                    water: optNum(c[5]), sugars: optNum(c[6]), fibers: optNum(c[7]),
                    alcohol: optNum(c[8]), saturatedFat: optNum(c[9]),
                    monounsaturatedFat: optNum(c[10]), polyunsaturatedFat: optNum(c[11]),
                    cholesterol: optNum(c[12]), salt: optNum(c[13]), sodium: optNum(c[14]),
                    calcium: optNum(c[15]), iron: optNum(c[16]), magnesium: optNum(c[17]),
                    potassium: optNum(c[18]), zinc: optNum(c[19]), vitaminC: optNum(c[20]),
                    vitaminD: optNum(c[21]), vitaminE: optNum(c[22]), vitaminK: optNum(c[23])),
                    source: "CIQUAL",
                    // Catégorie déduite paresseusement, à la demande
                    // et mise en cache (foodCategoryKind) : la déduire
                    // pour les 3 341 lignes au chargement gelait le
                    // lancement (build 110).
                    categories: [],
                    // 25e colonne optionnelle `verifie` (MEXT 2023) :
                    // 0 = kcal/macros estimés dans la source, jamais
                    // de coche « Produit vérifié ». Absente des autres
                    // bases embarquées : vérifié par défaut, les portes
                    // plausibilité/cohérence de FoodDB.isVerified
                    // s'appliquant ensuite dans tous les cas.
                    verified: c.count <= 24 || c[24] != "0")
            }
        }
        // Fichier importé manuellement (ancien format) : colonnes repérées par
        // l'en-tête, nutriments détaillés inconnus (nil).
        let sep: Character = h.contains(";") ? ";" : (h.contains("\t") ? "\t" : ",")
        let cols = split(h, sep).map { $0.lowercased() }
        func idx(_ f: (String) -> Bool) -> Int? { cols.firstIndex(where: f) }
        guard let n = idx({ $0.contains("alim_nom_fr") }),
              let k = idx({ $0.contains("kcal") && $0.contains("1169") }) ?? idx({ $0.contains("kcal") }),
              let p = idx({ $0.hasPrefix("prot") }), let l = idx({ $0.hasPrefix("lipides") }), let g = idx({ $0.hasPrefix("glucides") }) else { return [] }
        // Colonnes optionnelles d'un fichier importé : marque,
        // catégorie(s) et portion en grammes, quand elles existent.
        let brandIdx = idx({ $0.contains("marque") || $0.contains("brand") })
        let catIdx = idx({ $0.contains("categ") || $0.contains("groupe") || $0.contains("group") })
        let portionIdx = idx({ $0.contains("portion") })
        return lines.dropFirst().compactMap { ln -> OFFResult? in
            let c = split(ln, sep)
            guard c.count > max(n, k, p, l, g) else { return nil }
            let brand = brandIdx.flatMap { $0 < c.count ? c[$0] : nil } ?? ""
            let rawCats = catIdx.flatMap { $0 < c.count ? c[$0] : nil }
                .map { $0.split(separator: "|").map(String.init) } ?? []
            let portion = portionIdx.flatMap { $0 < c.count ? Double(c[$0].replacingOccurrences(of: ",", with: ".")) : nil }
            return OFFResult(name: c[n], brand: brand,
                             per100: Macros(kcal: num(c[k]), p: num(c[p]), l: num(c[l]), g: num(c[g])),
                             source: "CIQUAL",
                             portionGrams: (portion ?? 0) > 0 ? portion : nil,
                             categories: rawCats)
        }
    }

    private static let loadLock = NSLock()
    private static var loaded = false

    /// Chargement unique, synchronisé : le préchargement en
    /// arrière-plan au lancement et la première recherche peuvent
    /// arriver en même temps, un seul parse a lieu.
    static func ensureLoaded() {
        loadLock.lock(); defer { loadLock.unlock() }
        if !loaded { loadLocked() }
    }

    /// Précharge la base hors du thread principal : le lancement ne
    /// doit pas attendre le parse des 3 341 lignes.
    static func preloadInBackground() {
        DispatchQueue.global(qos: .utility).async { ensureLoaded() }
    }

    static func load() {
        loadLock.lock(); defer { loadLock.unlock() }
        loadLocked()
    }

    private static func loadLocked() {
        rows = []
        manualLoaded = false
        // 1. Base embarquée : table CIQUAL 2025 (ANSES), 3 341 aliments, hors ligne,
        //    embarquée en dur dans le code (CiqualData, 4 fichiers, 23 valeurs par
        //    aliment depuis le batch 9) : les fichiers CSV n'étaient pas retrouvés
        //    dans le bundle à l'exécution (0 aliments affichés).
        switch FoodCountry.effective {
        case "en":
            rows += parse(UsdaData.csv1); rows += parse(UsdaData.csv2)
            rows += parse(UsdaData.csv3); rows += parse(UsdaData.csv4)
        case "de":
            rows += parse(BlsData.csv1); rows += parse(BlsData.csv2)
            rows += parse(BlsData.csv3); rows += parse(BlsData.csv4)
        case "it":
            rows += parse(CreaData.csv1)
        case "ja":
            rows += parse(MextData.csv1); rows += parse(MextData.csv2)
        case "es":
            rows += parse(EsData.csv1)
        default:
            rows += parse(CiqualData.csv1); rows += parse(CiqualData.csv2)
            rows += parse(CiqualData.csv3); rows += parse(CiqualData.csv4)
        }
        // 2. Fichier importé manuellement : il prime et remplace la base embarquée.
        if let d = try? Data(contentsOf: file),
           let t = String(data: d, encoding: .utf8) ?? String(data: d, encoding: .isoLatin1) {
            let manual = parse(t)
            if !manual.isEmpty { rows = manual; manualLoaded = true }
        }
        loaded = true
    }
    static func search(_ q: String) -> [OFFResult] {
        Array(rows.filter { $0.name.range(of: q, options: [.caseInsensitive, .diacriticInsensitive]) != nil }.prefix(15))
    }
    static func importFile(_ url: URL) throws {
        let ok = url.startAccessingSecurityScopedResource()
        defer { if ok { url.stopAccessingSecurityScopedResource() } }
        try? FileManager.default.removeItem(at: file)
        try FileManager.default.copyItem(at: url, to: file)
        load()
    }
}

struct BarcodeScanner: UIViewControllerRepresentable {
    var onCode: (String) -> Void
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let v = DataScannerViewController(recognizedDataTypes: [.barcode()], qualityLevel: .balanced, recognizesMultipleItems: false,
                                          isHighFrameRateTrackingEnabled: false, isPinchToZoomEnabled: true, isGuidanceEnabled: true, isHighlightingEnabled: true)
        v.delegate = context.coordinator
        return v
    }
    func updateUIViewController(_ v: DataScannerViewController, context: Context) { if !v.isScanning { try? v.startScanning() } }
    func makeCoordinator() -> Coord { Coord(onCode) }
    final class Coord: NSObject, DataScannerViewControllerDelegate {
        let onCode: (String) -> Void
        var done = false
        init(_ f: @escaping (String) -> Void) { onCode = f }
        func dataScanner(_ s: DataScannerViewController, didAdd items: [RecognizedItem], allItems: [RecognizedItem]) {
            guard !done else { return }
            for case .barcode(let b) in items {
                if let p = b.payloadStringValue { done = true; onCode(p); break }
            }
        }
    }
}

struct ScannerSheet: View {
    var onCode: (String) -> Void
    @Environment(\.dismiss) var dismiss
    var body: some View {
        NavigationStack {
            BarcodeScanner(onCode: onCode).ignoresSafeArea()
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
        }
    }
}

struct CameraView: UIViewControllerRepresentable {
    var onImage: (UIImage) -> Void
    @Environment(\.dismiss) var dismiss
    func makeUIViewController(context: Context) -> UIImagePickerController {
        let p = UIImagePickerController()
        p.sourceType = UIImagePickerController.isSourceTypeAvailable(.camera) ? .camera : .photoLibrary
        p.delegate = context.coordinator
        return p
    }
    func updateUIViewController(_ v: UIImagePickerController, context: Context) {}
    func makeCoordinator() -> Coord { Coord(self) }
    final class Coord: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let p: CameraView
        init(_ p: CameraView) { self.p = p }
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey: Any]) {
            if let i = info[.originalImage] as? UIImage { p.onImage(i) }
            p.dismiss()
        }
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) { p.dismiss() }
    }
}








// Relance build : file macos-26 sans runner.













