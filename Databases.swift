import SwiftUI
import VisionKit


/// Pays de la base alimentaire : réglage manuel ou automatique (langue appareil).
enum FoodCountry: String, CaseIterable {
    case auto, fr, us, de, it, jp, es
    var title: String {
        switch self {
        case .auto: return "Automatique"
        case .fr: return "France"
        case .us: return "États-Unis"
        case .de: return "Allemagne"
        case .it: return "Italie"
        case .jp: return "Japon"
        case .es: return "Espagne"
        }
    }
    /// Base effective : fr, en ou de (repli fr).
    static var effective: String {
        let saved = UserDefaults.standard.string(forKey: "foodCountry") ?? "auto"
        switch saved {
        case "fr": return "fr"
        case "us": return "en"
        case "de": return "de"
        case "it": return "it"
        case "jp": return "ja"
        case "es": return "es"
        default:
            let lang = Locale.preferredLanguages.first?.prefix(2) ?? "fr"
            return ["fr", "en", "de", "it", "ja", "es"].contains(String(lang)) ? String(lang) : "fr"
        }
    }
    static var offLanguage: String { effective }
}

extension FoodDB {
    /// Recherche d'un produit par code-barres dans Open Food Facts.
    /// Nom clair façon Yazio : catégorie en tête si absente (« Compote
    /// pomme pêche »), abréviations développées (SSA = sans sucres ajoutés).
    static func clearName(_ raw: String, generic: String?, categories: [String]) -> String {
        var name = raw.trimmingCharacters(in: .whitespaces)
        if let g = generic?.trimmingCharacters(in: .whitespaces), g.count > name.count + 4 {
            // Ne jamais perdre le nom du produit au profit de la seule
            // dénomination générique : « Nutella » devenait « Pâte à
            // tartiner aux noisettes et au cacao », sans le mot cherché,
            // et le produit principal tombait derrière les biscuits et
            // cookies de la même marque (capture build 111). Le nom
            // reste en tête, la dénomination suit en précision :
            // « Nutella, Pâte à tartiner aux noisettes et au cacao ».
            // Formes normalisées entourées d'espaces : la comparaison
            // se fait en mots entiers, pas en sous-chaîne.
            let nName = normalizeFoodName(name)
            let nGeneric = normalizeFoodName(g)
            if nGeneric.contains(nName) {
                name = g
            } else if !nName.contains(nGeneric),
                      name.contains(where: { $0.isLetter }),
                      // Seulement derrière un nom court / nom de
                      // marque (« Nutella ») : coller la dénomination
                      // derrière un nom déjà descriptif (« Blanc de
                      // Poulet - Doré au Four, Blanc de poulet de
                      // qualité supérieure cuit et préparé en
                      // salaison, doré au four ») le reléguait loin
                      // derrière les génériques (capture 18/12).
                      searchTokens(name).count <= 2 {
                name = name + ", " + g
            }
        }
        name = name.replacingOccurrences(of: " SSA", with: " sans sucres ajoutés")
                   .replacingOccurrences(of: "SSa", with: "sans sucres ajoutés")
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
        return name
    }

    static func barcode(_ code: String) async throws -> OFFResult? {
        let cacheKey = FoodCountry.offLanguage + "|" + code
        if let cached = await FoodResultCache.shared.barcode(cacheKey) {
            return cached
        }
        var r = URLRequest(url: URL(string: "https://world.openfoodfacts.org/api/v2/product/\(code).json?fields=product_name,product_name_\(FoodCountry.offLanguage),generic_name_\(FoodCountry.offLanguage),categories_tags_\(FoodCountry.offLanguage),categories_tags,categories,food_groups_tags,pnns_groups_2_tags,brands,nutriments,unique_scans_n,serving_quantity,serving_quantity_unit,nutriscore_grade,nutrition_grades,nova_group,ecoscore_grade,allergens_tags,traces_tags,additives_tags,labels_tags,ingredients_analysis_tags")!)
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
        let name = clearName(p["product_name_\(FoodCountry.offLanguage)"] as? String ?? p["product_name"] as? String ?? "Produit", generic: p["generic_name_\(FoodCountry.offLanguage)"] as? String, categories: p["categories_tags_\(FoodCountry.offLanguage)"] as? [String] ?? [])
        // Valeurs du produit préparé : le dire dans le nom, pour que les
        // grammes saisis soient ceux du plat/boisson préparé, pas du sec.
        let displayName = preparedOnly && !name.lowercased().contains("prépar") ? name + " (préparé)" : name
        let servingQty = (p["serving_quantity"] as? NSNumber)?.doubleValue
            ?? Double(p["serving_quantity"] as? String ?? "")
        let servingUnit = p["serving_quantity_unit"] as? String ?? "g"
        let brand = displayBrand((p["brands"] as? String ?? "").components(separatedBy: ","), query: name, productName: name)
        // Portion en ml/cl/l convertie (Ciao Energy 250 ml,
        // Celsius 355 ml), pas seulement en grammes.
        let cats = productCategories(p, name: displayName, brand: brand)
        let portion = offServingPortionGrams(quantity: servingQty, unit: servingUnit,
                                             foodName: displayName, brand: brand,
                                             categories: cats)
        let result = OFFResult(name: displayName, brand: brand,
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
                         categories: cats, info: productInfo(p))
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
                    categories: [])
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









