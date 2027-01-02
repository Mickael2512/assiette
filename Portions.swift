import Foundation

/// Unités de portion proposées quand on ajoute un aliment, façon Yazio :
/// grammes, millilitres, cuillère à café, cuillère à soupe, tasse ou unité.
/// Les macros sont toujours calculées depuis les grammes
/// (quantité × grammes par unité, valeurs pour 100 g de la base).

enum PortionUnit: String, CaseIterable, Identifiable {
    case gramme, millilitre, cuillereCafe, cuillereSoupe, tasse, verre, canette, bouteille, portion, unite
    var id: String { rawValue }

    /// Libellé affiché dans le sélecteur et dans le détail de la portion.
    var label: String {
        switch self {
        case .gramme: return "g"
        case .millilitre: return "ml"
        case .cuillereCafe: return String(localized: "c. à café")
        case .cuillereSoupe: return String(localized: "c. à soupe")
        case .tasse: return String(localized: "tasse")
        case .verre: return String(localized: "verre")
        case .canette: return String(localized: "canette")
        case .bouteille: return String(localized: "bouteille")
        case .portion: return String(localized: "portion")
        case .unite: return String(localized: "unité")
        }
    }

    /// Volume en ml pour les unités volumiques (nil pour le gramme et l'unité).
    var ml: Double? {
        switch self {
        case .millilitre: return 1
        case .cuillereCafe: return 5
        case .cuillereSoupe: return Units.region == "AU" ? 20 : 15
        case .tasse: return Units.region == "JP" ? 200 : (Units.region == "AU" ? 250 : 240)
        case .verre: return 200
        case .canette: return Units.region == "US" ? 355 : 330
        case .bouteille: return 500
        case .gramme, .portion, .unite: return nil
        }
    }

    /// Pas du stepper pour cette unité.
    var step: Double {
        switch self {
        case .gramme, .millilitre: return 10
        case .cuillereCafe, .cuillereSoupe: return 0.5
        case .tasse, .verre, .portion, .canette, .bouteille: return 0.25
        case .unite: return 0.5
        }
    }

    /// Plage raisonnable du stepper pour cette unité.
    var range: ClosedRange<Double> {
        switch self {
        case .gramme, .millilitre: return 1...2000
        case .cuillereCafe: return 0.1...50
        case .cuillereSoupe: return 0.1...30
        case .tasse, .verre: return 0.01...8
        case .canette, .bouteille: return 0.25...10
        case .portion: return 0.25...10
        case .unite: return 0.5...50
        }
    }
}

// MARK: - Normalisation des noms d'aliments

/// Nom normalisé pour les comparaisons : minuscules, sans accents,
/// ligatures œ/æ dépliées, ponctuation remplacée par des espaces
/// (« Banane, chair sans peau, crue » → « banane chair sans peau crue »,
/// sinon la virgule empêche de reconnaître le mot « banane »),
/// espaces simples, entouré d'espaces pour tester des mots entiers
/// (« oeuf » ne doit pas correspondre à « boeuf »).
private let normalizeCacheLock = NSLock()
private var normalizeCache: [String: String] = [:]

func normalizeFoodName(_ s: String) -> String {
    normalizeCacheLock.lock()
    if let hit = normalizeCache[s] { normalizeCacheLock.unlock(); return hit }
    normalizeCacheLock.unlock()
    let folded = s.lowercased()
        .folding(options: .diacriticInsensitive, locale: nil)
        .replacingOccurrences(of: "œ", with: "oe")
        .replacingOccurrences(of: "æ", with: "ae")
        .replacingOccurrences(of: "ß", with: "ss")
        .replacingOccurrences(of: "ø", with: "o")
        .replacingOccurrences(of: "đ", with: "d")
        .replacingOccurrences(of: "ł", with: "l")
    let cleaned = String(folded.map { $0.isLetter || $0.isNumber ? $0 : " " })
    let result = " " + cleaned.split(separator: " ").joined(separator: " ") + " "
    normalizeCacheLock.lock()
    if normalizeCache.count > 20000 { normalizeCache.removeAll() }
    normalizeCache[s] = result
    normalizeCacheLock.unlock()
    return result
}

/// Mots normalisés d'un nom, calculés une fois par aliment puis
/// réutilisés par toutes les listes de mots-clés (catégories,
/// boissons, unités). Avant : chaque mot-clé rescannait la chaîne
/// entière (~800 `contains` par aliment, × 3 341 lignes au
/// chargement et à chaque recherche : clavier figé, watchdog).
struct FoodNameWords {
    let words: [String]
    let set: Set<String>
    init(_ name: String) {
        words = normalizeFoodName(name).split(separator: " ").map(String.init)
        set = Set(words)
    }
}

private let keywordWordsLock = NSLock()
private var keywordWordsCache: [String: [String]] = [:]

/// Mots normalisés d'un mot-clé, mis en cache (les listes sont fixes).
private func keywordWords(_ keyword: String) -> [String] {
    keywordWordsLock.lock()
    if let hit = keywordWordsCache[keyword] {
        keywordWordsLock.unlock(); return hit
    }
    keywordWordsLock.unlock()
    let words = normalizeFoodName(keyword).split(separator: " ").map(String.init)
    keywordWordsLock.lock()
    if keywordWordsCache.count > 5000 { keywordWordsCache.removeAll() }
    keywordWordsCache[keyword] = words
    keywordWordsLock.unlock()
    return words
}

/// Correspondance mot-clé / nom sur mots déjà découpés : séquence de
/// mots entiers, pluriel simple sur le premier mot (« oeuf » →
/// « oeufs », « pomme de terre » → « pommes de terre »). Équivalent
/// exact de l'ancien test par sous-chaîne entourée d'espaces.
func foodWordsMatch(_ name: FoodNameWords, _ keyword: String) -> Bool {
    let k = keywordWords(keyword)
    guard let first = k.first else { return false }
    if k.count == 1 {
        return name.set.contains(first) || name.set.contains(first + "s")
    }
    guard name.set.contains(first) || name.set.contains(first + "s") else {
        return false
    }
    let rest = Array(k.dropFirst())
    for i in name.words.indices where name.words[i] == first
        || name.words[i] == first + "s" {
        let tail = Array(name.words.dropFirst(i + 1).prefix(rest.count))
        // Pluriel simple sur chaque mot : « haricot vert » doit
        // correspondre à « haricots verts », pas seulement au
        // premier mot au pluriel.
        if tail.count == rest.count,
           zip(tail, rest).allSatisfy({ $0 == $1 || $0 == $1 + "s" }) {
            return true
        }
    }
    return false
}

/// Vrai si le mot ou l'expression `keyword` apparaît dans le nom
/// (mot entier, pluriel simple accepté : « oeuf » correspond à « oeufs »,
/// « pomme de terre » à « pommes de terre »).
func foodNameMatches(_ name: String, _ keyword: String) -> Bool {
    foodWordsMatch(FoodNameWords(name), keyword)
}

/// Index de mots-clés par premier mot : pour un nom de quelques
/// mots, seuls les mots-clés commençant par un de ces mots sont
/// testés (quelques-uns), au lieu des 400 à 800 de chaque liste.
/// L'ordre des groupes (priorité) est conservé : on renvoie le
/// premier groupe qui correspond. Les mots-clés chinois/japonais,
/// cherchés en sous-chaîne, sont toujours testés.
struct KeywordOrderIndex {
    private var byFirstWord: [String: [(order: Int, words: [String])]] = [:]
    private var always: [(order: Int, raw: String)] = []

    init(groups: [[String]]) {
        for (order, keys) in groups.enumerated() {
            for key in keys {
                if key.unicodeScalars.contains(where: {
                    (0x3040...0x30FF).contains($0.value)
                        || (0x4E00...0x9FFF).contains($0.value)
                }) {
                    always.append((order, key))
                    continue
                }
                let words = keywordWords(key)
                guard let first = words.first else { continue }
                byFirstWord[first, default: []].append((order, words))
            }
        }
    }

    /// Premier groupe (plus petit ordre) dont un mot-clé correspond
    /// au nom, nil si aucun.
    func firstMatchingOrder(words name: FoodNameWords,
                            rawText: String) -> Int? {
        var best: Int?
        for (order, raw) in always where rawText.contains(raw) {
            if best == nil || order < best! { best = order }
        }
        for word in name.set {
            var candidates = byFirstWord[word] ?? []
            if word.hasSuffix("s"), word.count > 1 {
                candidates += byFirstWord[String(word.dropLast())] ?? []
            }
            for candidate in candidates {
                if let b = best, candidate.order >= b { continue }
                if foodWordsMatch(name, candidate.words) {
                    best = candidate.order
                    if best == 0 { return 0 }
                }
            }
        }
        return best
    }
}

/// Correspondance sur mots-clé déjà découpé (index ci-dessus).
func foodWordsMatch(_ name: FoodNameWords, _ k: [String]) -> Bool {
    guard let first = k.first else { return false }
    if k.count == 1 {
        return name.set.contains(first) || name.set.contains(first + "s")
    }
    guard name.set.contains(first) || name.set.contains(first + "s") else {
        return false
    }
    let rest = Array(k.dropFirst())
    for i in name.words.indices where name.words[i] == first
        || name.words[i] == first + "s" {
        let tail = Array(name.words.dropFirst(i + 1).prefix(rest.count))
        if tail.count == rest.count,
           zip(tail, rest).allSatisfy({ $0 == $1 || $0 == $1 + "s" }) {
            return true
        }
    }
    return false
}



// MARK: - Catégories produit (toutes sources, jamais affichées)
//
// La catégorie est le signal principal des unités logiques, avant le
// nom : un yaourt aux fruits reste un pot (pas un fruit), un fromage
// « Orange » reste du fromage, une soupe se compte en bol, une huile
// en cuillère, un biscuit en biscuit. Sources, par fiabilité :
// catégories Open Food Facts canoniques + localisées (recherche et
// scan), catégorie choisie pour un aliment perso, catégorie déduite
// du nom pour les bases génériques embarquées, les portions du
// quotidien, les favoris anciens et les estimations IA. Aucune
// catégorie ni source n'est affichée à l'utilisateur.

enum FoodCategoryKind: String {
    case drink, fruit, vegetable, legume, pastaRice, grainFlour, bread
    case pastry, biscuit, candy, chocolate, chips, breakfastCereal
    case yogurt, compote, cheese, dairy, egg, meat, fish, charcuterie
    case preparedMeal, pizza, sandwichBurger, soup, sauce, spread
    case oilFat, jamHoneySugar, nutsSeeds, driedFruit, iceCream
    case dessert, babyFood, supplement
}

/// Mots-clés de catégories produit (canoniques « en:fruit-yogurts »,
/// localisées « Yaourts aux fruits », internes « assiette:yogurt »),
/// du plus spécifique au plus général : la première famille qui
/// correspond dans l'ensemble des catégories gagne, donc le yaourt
/// aux fruits est un yaourt et le biscuit au chocolat un biscuit.
private let foodCategoryKeywords: [(FoodCategoryKind, [String])] = [
    (.babyFood, ["baby food", "baby meal", "baby cereal", "infant formula",
                 "aliments pour bebe", "plats pour bebe", "cereales pour bebe"]),
    (.supplement, ["dietary supplement", "protein powder", "protein bar",
                   "whey", "creatine", "complement alimentaire",
                   "poudre proteinee", "barre proteinee"]),
    (.yogurt, ["yogurt", "yoghurt", "yaourt", "joghurt", "yogur", "skyr",
               "fromage blanc", "fermented dairy", "produits laitiers fermentes"]),
    (.compote, ["compote", "fruit puree", "puree de fruit", "applesauce"]),
    (.iceCream, ["ice cream", "icecream", "gelato", "sorbet", "glace",
                 "frozen dessert", "dessert glace"]),
    (.breakfastCereal, ["breakfast cereal", "cereales du petit dejeuner",
                        "cereales petit dejeuner", "muesli", "granola",
                        "oatmeal", "porridge", "flocons d avoine",
                        "flocons", "flakes", "cereal flakes", "rolled oats",
                        "oat flakes", "haferflocken", "copos de avena",
                        "fiocchi di avena", "corn flakes", "cornflakes"]),
    (.biscuit, ["biscuit", "cookie", "cracker", "wafer", "gaufrette",
                "cereal bar", "barre de cereales", "madeleine", "speculoos"]),
    (.pastry, ["pastry", "viennoiserie", "croissant", "brioche", "cake",
               "gateau", "tarte", "pie", "muffin", "donut", "doughnut",
               "pancake", "crepe", "gaufre", "waffle", "eclair", "macaron"]),
    (.spread, ["spread", "pate a tartiner", "nut butter", "peanut butter",
               "beurre de cacahuete", "beurre d amande", "houmous", "hummus",
               "guacamole", "tzatziki", "rillettes", "tapenade"]),
    (.candy, ["candy", "candies", "bonbon", "sweet", "gummy", "lollipop",
              "sucette", "dragée", "dragee", "marshmallow", "guimauve",
              "chewing gum", "nougat", "praline"]),
    (.chocolate, ["chocolate", "chocolat", "chocolate bar", "barre chocolatee",
                  "chocolate tablet", "tablette de chocolat", "cocoa product"]),
    (.chips, ["crisp", "chips", "potato chip", "salty snack", "snack sale",
              "aperitif", "popcorn", "pretzel", "tortilla chip"]),
    (.pizza, ["pizza", "quiche", "tarte salee", "flammekueche"]),
    (.sandwichBurger, ["sandwich", "burger", "wrap", "hot dog", "tacos",
                       "burrito", "kebab", "panini", "croque monsieur"]),
    (.soup, ["soup", "soupe", "veloute", "bouillon", "broth", "potage",
             "vegetable puree", "puree de legume"]),
    (.sauce, ["sauce", "mayonnaise", "ketchup", "mustard", "moutarde",
              "vinaigrette", "dressing", "condiment", "pesto", "salsa",
              "aioli", "bearnaise", "hollandaise", "sriracha", "tabasco",
              "harissa", "sambal", "gochujang", "hot sauce",
              "sauce piquante", "worcestershire"]),
    (.oilFat, ["oil", "huile", "butter", "beurre", "margarine", "fat",
               "matiere grasse", "lard", "ghee", "creme fraiche", "cream"]),
    (.jamHoneySugar, ["jam", "confiture", "marmalade", "honey", "miel",
                      "sugar", "sucre", "sweetener", "edulcorant", "syrup",
                      "sirop", "maple syrup"]),
    (.cheese, ["cheese", "fromage", "queso", "kase", "formaggio", "cheddar",
               "mozzarella", "camembert", "brie", "emmental", "gruyere",
               "parmesan", "feta", "ricotta", "mascarpone"]),
    (.charcuterie, ["charcuterie", "prepared meat", "ham", "jambon",
                    "sausage", "saucisse", "saucisson", "salami", "bacon",
                    "chorizo", "mortadelle", "pate", "terrine", "lardons"]),
    (.egg, ["egg", "oeuf", "eier", "huevo", "uovo"]),
    (.fish, ["fish", "poisson", "seafood", "fruits de mer", "shellfish",
             "crustace", "thon", "tuna", "saumon", "salmon", "sardine",
             "maquereau", "cabillaud", "crevette", "shrimp", "prawn"]),
    (.meat, ["meat", "viande", "beef", "boeuf", "pork", "porc", "chicken",
             "poulet", "poultry", "volaille", "turkey", "dinde", "lamb",
             "agneau", "veal", "veau", "duck", "canard", "steak", "filet",
             "escalope", "viande hachee", "ground meat"]),
    (.vegetable, ["green bean", "wax bean", "runner bean", "haricot vert",
                  "haricot beurre", "haricot plat", "mange tout",
                  "snow pea", "sugar snap pea"]),
    (.legume, ["legume", "lentil", "lentille", "chickpea", "pois chiche",
               "bean", "haricot sec", "flageolet", "fava", "soja", "tofu",
               "legumineuse", "leguminous", "pulses",
               "tempeh", "edamame"]),
    (.pastaRice, ["pasta", "pates", "spaghetti", "penne", "noodle",
                  "nouille", "macaroni", "coquillettes", "fusilli",
                  "tagliatelle", "linguine", "farfalle", "rigatoni",
                  "vermicelle", "orzo", "rice", "riz", "couscous",
                  "quinoa", "semoule", "semolina", "bulgur", "boulgour"]),
    (.grainFlour, ["flour", "farine", "grain", "cereale", "oat", "avoine",
                   "wheat", "ble", "barley", "orge", "cornmeal", "polenta",
                   "starch", "fecule", "levure", "yeast", "cacao", "cocoa",
                   "spice", "epice", "sel", "salt"]),
    (.bread, ["bread", "pain", "baguette", "toast", "bun", "roll",
              "pain de mie", "sliced bread", "tortilla", "pita", "naan"]),
    (.nutsSeeds, ["nut", "noix", "almond", "amande", "hazelnut", "noisette",
                  "peanut", "cacahuete", "cashew", "cajou", "pistachio",
                  "pistache", "seed", "graine", "sesame", "tournesol",
                  "chia", "lin", "pignon"]),
    (.driedFruit, ["dried fruit", "fruit sec", "raisin sec", "pruneau",
                   "datte", "figue seche", "abricot sec", "cranberry"]),
    (.fruit, ["fruit", "apple", "pomme", "banana", "banane", "orange",
              "pear", "poire", "peach", "peche", "berry", "baie", "citrus",
              "agrumes", "melon", "watermelon", "pasteque", "mango",
              "mangue", "kiwi", "grape", "raisin", "strawberry", "fraise"]),
    (.vegetable, ["vegetable", "legume", "potato", "pomme de terre",
                  "tomato", "tomate", "carrot", "carotte", "onion",
                  "oignon", "salad", "salade verte", "mushroom",
                  "champignon", "courgette", "zucchini", "pepper",
                  "poivron", "cucumber", "concombre", "broccoli",
                  "brocoli", "cauliflower", "chou fleur", "spinach",
                  "epinard", "avocado", "avocat", "garlic", "ail"]),
    (.preparedMeal, ["prepared meal", "ready meal", "plat prepare",
                     "prepared dish", "meal", "plat cuisine", "lasagne",
                     "lasagna", "curry", "gratin", "risotto", "paella",
                     "chili", "ragout", "blanquette", "bourguignon",
                     "meat substitute", "substitut de viande"]),
    (.dessert, ["dessert", "pudding", "flan", "mousse", "tiramisu",
                "creme brulee", "panna cotta", "riz au lait", "custard"]),
    (.dairy, ["dairy", "produit laitier", "milk product", "laitage",
              "creme dessert"]),
]

/// Déduction depuis le nom seul (bases génériques embarquées sans
/// colonne catégorie, portions du quotidien, anciens favoris, IA).
/// Même ordre de spécificité : « pain au chocolat » est une
/// viennoiserie, « pomme de terre » un légume, « riz au lait » un
/// dessert, « veau, noix » une viande.
private let inferredCategoryKeywords: [(FoodCategoryKind, [String])] = [
    (.babyFood, ["petit pot bebe", "aliment bebe", "lait infantile"]),
    (.supplement, ["whey", "proteine en poudre", "poudre proteinee",
                   "barre proteinee", "creatine", "gainer"]),
    (.yogurt, ["yaourt", "yogurt", "yoghurt", "joghurt", "yogur", "skyr",
               "fromage blanc", "petit suisse", "lait fermente"]),
    (.compote, ["compote", "puree de pomme", "puree de fruit"]),
    (.iceCream, ["glace", "sorbet", "gelato", "ice cream", "creme glacee"]),
    (.breakfastCereal, ["cereales", "muesli", "granola", "flocons d avoine",
                        "flocons", "porridge", "oatmeal", "chocapic",
                        "corn flakes", "cornflakes", "rolled oats",
                        "oat flakes", "haferflocken", "copos de avena",
                        "fiocchi di avena", "weetabix"]),
    (.biscuit, ["biscuit", "cookie", "speculoos", "petit beurre", "sable",
                "galette", "boudoir", "cracker", "gaufrette", "barre de cereales"]),
    (.pastry, ["chouquette", "pain au chocolat", "chocolatine", "croissant",
               "brioche", "madeleine", "financier", "muffin", "brownie",
               "beignet", "donut", "eclair", "tartelette", "macaron",
               "canele", "palmier", "gaufre", "crepe", "pancake", "gateau",
               "tarte", "cake", "pain d epices", "chausson aux pommes",
               "viennoiserie", "patisserie"]),
    (.spread, ["pate a tartiner", "nutella", "beurre de cacahuete",
               "beurre d amande", "houmous", "hummus", "guacamole",
               "tzatziki", "rillettes", "tapenade", "fromage a tartiner"]),
    (.candy, ["bonbon", "dragee", "sucette", "guimauve", "chamallow",
              "nougat", "praline", "chewing gum", "candy", "gummy"]),
    (.chocolate, ["chocolat", "chocolate", "barre chocolatee"]),
    (.chips, ["chips", "crisps", "popcorn", "pretzel", "bretzel",
              "cacahuetes aperitif", "biscuits aperitif"]),
    (.pizza, ["pizza", "quiche", "flammekueche"]),
    (.sandwichBurger, ["sandwich", "burger", "wrap", "hot dog", "tacos",
                       "burrito", "kebab", "panini", "croque monsieur",
                       "croque-monsieur"]),
    (.soup, ["soupe", "soup", "veloute", "bouillon", "potage", "bisque",
             "puree de legume", "puree de pomme de terre"]),
    (.sauce, ["sauce", "mayonnaise", "ketchup", "moutarde", "vinaigrette",
              "pesto", "salsa", "aioli", "bearnaise", "hollandaise",
              "vinaigre", "vinegar", "sriracha", "tabasco", "harissa",
              "sambal", "gochujang", "sauce piquante"]),
    (.oilFat, ["huile", "oil", "beurre", "butter", "margarine", "ghee",
               "creme fraiche", "creme epaisse", "creme liquide"]),
    (.jamHoneySugar, ["confiture", "marmalade", "miel", "honey", "sucre",
                      "sugar", "sirop d erable", "sirop d agave"]),
    (.cheese, ["fromage", "cheese", "camembert", "brie", "emmental",
               "gruyere", "comte", "parmesan", "mozzarella", "cheddar",
               "feta", "ricotta", "mascarpone", "chevre", "roquefort",
               "reblochon", "raclette", "morbier", "cantal", "beaufort"]),
    (.charcuterie, ["jambon", "ham", "saucisson", "salami", "saucisse",
                    "chorizo", "mortadelle", "bacon", "lardons", "pate en croute",
                    "pate de campagne", "pate de foie", "terrine", "coppa",
                    "bresaola", "merguez", "chipolata"]),
    (.egg, ["oeuf", "egg", "omelette"]),
    (.fish, ["poisson", "fish", "thon", "tuna", "saumon", "salmon",
             "sardine", "maquereau", "cabillaud", "colin", "merlu", "lieu",
             "truite", "crevette", "shrimp", "moule", "huitre", "calamar",
             "poulpe", "crabe", "homard", "saint jacques", "fruits de mer"]),
    (.meat, ["boeuf", "beef", "veau", "veal", "porc", "pork", "agneau",
             "lamb", "poulet", "chicken", "dinde", "turkey", "canard",
             "duck", "viande", "meat", "steak", "bifteck", "escalope",
             "filet de poulet", "cuisse de poulet", "gigot", "roti",
             "cote de porc", "entrecote", "faux filet", "rumsteck"]),
    (.legume, ["lentilles", "lentil", "pois chiches", "chickpea",
               "haricots secs", "haricots rouges", "haricots blancs",
               "flageolets", "feves", "tofu", "tempeh", "edamame", "soja"]),
    (.dessert, ["dessert", "flan", "mousse au chocolat", "tiramisu",
                "creme brulee", "panna cotta", "riz au lait",
                "semoule au lait", "creme dessert", "pudding"]),
    (.pastaRice, ["pates", "spaghetti", "penne", "coquillettes", "fusilli",
                  "macaroni", "nouilles", "pasta", "noodles", "riz", "rice",
                  "couscous", "quinoa", "semoule", "boulgour", "polenta"]),
    (.grainFlour, ["farine", "flour", "avoine", "oats", "ble", "orge",
                   "fecule", "levure", "cacao", "cocoa", "sel", "salt",
                   "epice", "spice", "poivre", "pepper"]),
    (.bread, ["pain", "bread", "baguette", "toast", "pain de mie",
              "tortilla", "pita", "naan", "bun"]),
    (.nutsSeeds, ["noix", "amande", "almond", "noisette", "hazelnut",
                  "cacahuete", "peanut", "cajou", "cashew", "pistache",
                  "pistachio", "graines", "seeds", "sesame", "tournesol",
                  "chia", "pignon"]),
    (.driedFruit, ["raisins secs", "pruneau", "datte", "figue seche",
                   "abricot sec", "cranberry", "fruit sec"]),
    (.vegetable, ["pomme de terre", "potato", "tomate", "tomato",
                  "carotte", "carrot", "oignon", "onion", "courgette",
                  "zucchini", "poivron", "concombre", "cucumber",
                  "betterave", "navet", "poireau", "endive", "champignon",
                  "mushroom", "brocoli", "broccoli", "chou fleur",
                  "epinard", "spinach", "haricot vert", "haricot beurre",
                  "haricot plat", "mange tout", "petit pois",
                  "mais", "corn", "aubergine", "eggplant", "avocat",
                  "avocado", "gousse d ail", "ail", "salade verte",
                  "laitue", "legume", "vegetable"]),
    (.fruit, ["pomme", "apple", "banane", "banana", "orange", "kiwi",
              "clementine", "mandarine", "citron", "lemon",
              "pamplemousse", "poire", "pear", "peche", "peach",
              "nectarine", "prune", "abricot", "cerise", "cherry",
              "fraise", "strawberry", "framboise", "raspberry", "mure",
              "myrtille", "blueberry", "raisin", "grape", "figue", "kaki",
              "mangue", "mango", "grenade", "litchi", "melon", "pasteque",
              "ananas", "pineapple", "fruit"]),
    (.preparedMeal, ["lasagne", "lasagna", "curry", "gratin", "risotto",
                     "paella", "chili", "ragout", "blanquette",
                     "bourguignon", "plat prepare", "salade composee",
                     "salade cesar", "salade nicoise", "poke bowl",
                     "buddha bowl", "ramen", "sushi", "maki"]),
]

private let inferredCategoryIndex = KeywordOrderIndex(
    groups: inferredCategoryKeywords.map { $0.1 })

private func singularCategoryWord(_ w: String) -> String {
    if w.count > 4, w.hasSuffix("ies") { return String(w.dropLast(3)) + "y" }
    if w.count > 3, w.hasSuffix("s") || w.hasSuffix("x") {
        return String(w.dropLast())
    }
    return w
}

/// Catégorie normalisée en mots singuliers : « en:fruit-yogurts » et
/// « Yaourts aux fruits » donnent tous deux « yaourt/yogurt + fruit ».
private func normalizedCategory(_ category: String) -> String {
    // CamelCase interne découpé : « assiette:breakfastCereal » doit
    // donner « breakfast cereal », comme les tags canoniques.
    var spaced = ""
    for ch in category {
        if ch.isUppercase, !spaced.isEmpty { spaced.append(" ") }
        spaced.append(ch)
    }
    var c = spaced.lowercased()
    if let colon = c.firstIndex(of: ":") {
        c = String(c[c.index(after: colon)...])
    }
    let words = normalizeFoodName(c).split(separator: " ")
        .map { singularCategoryWord(String($0)) }
    return " " + words.joined(separator: " ") + " "
}

private let categoryKeywordLock = NSLock()
private var categoryKeywordCache: [String: String] = [:]

/// Mot-clé de catégorie normalisé (mots singuliers), mis en cache.
private func normalizedCategoryKeyword(_ keyword: String) -> String {
    categoryKeywordLock.lock()
    if let hit = categoryKeywordCache[keyword] {
        categoryKeywordLock.unlock(); return hit
    }
    categoryKeywordLock.unlock()
    let k = normalizeFoodName(keyword).split(separator: " ")
        .map { singularCategoryWord(String($0)) }.joined(separator: " ")
    categoryKeywordLock.lock()
    if categoryKeywordCache.count > 5000 { categoryKeywordCache.removeAll() }
    categoryKeywordCache[keyword] = k
    categoryKeywordLock.unlock()
    return k
}

/// Tous les n-grammes (1 à 4 mots) des catégories normalisées d'un
/// produit, en un ensemble : tester 417 mots-clés devient 417
/// lectures d'ensemble au lieu de 417 × (jusqu'à 40 catégories)
/// scans de chaînes.
private func categoryNGrams(_ categories: [String]) -> Set<String> {
    var grams = Set<String>()
    for cat in categories {
        let words = normalizedCategory(cat).split(separator: " ").map(String.init)
        for i in words.indices {
            var gram = ""
            for j in i..<min(words.count, i + 4) {
                gram = gram.isEmpty ? words[j] : gram + " " + words[j]
                grams.insert(gram)
            }
        }
    }
    return grams
}

/// Famille déduite des seules catégories produit (nil si aucune
/// catégorie reconnaissable : on déduira alors depuis le nom).
func foodCategoryKind(fromCategories categories: [String]) -> FoodCategoryKind? {
    guard !categories.isEmpty else { return nil }
    // Tag interne exact (« assiette:yogurt ») : réponse immédiate,
    // sans balayer les 417 mots-clés.
    for c in categories where c.hasPrefix("assiette:") {
        if let kind = FoodCategoryKind(
            rawValue: String(c.dropFirst("assiette:".count))) {
            return kind
        }
    }
    let grams = categoryNGrams(categories)
    for (kind, keys) in foodCategoryKeywords
    where keys.contains(where: {
        grams.contains(normalizedCategoryKeyword($0))
    }) {
        return kind
    }
    return nil
}

/// Pâtisserie qui se sert en part, pas en biscuit (capture
/// 02/01/2027 : « Galette des rois Frangipane 6 parts » affichée
/// « 1 biscuit (15 g) : 67 kcal », sous-estimation x5). Le mot
/// « galette » seul désigne le biscuit breton au beurre (~15 g,
/// juste), mais la galette des rois / frangipane est un gâteau
/// feuilleté vendu en parts (~80 g la part, fiche U à l'appui),
/// et tout gâteau/tarte/flan annoncé « N parts » se sert en
/// part, quelle que soit la catégorie produit renvoyée.
func isSliceablePastry(_ name: String) -> Bool {
    if foodNameMatches(name, "galette des rois")
        || foodNameMatches(name, "frangipane") { return true }
    let words = Set(searchTokens(name))
    guard words.contains("part") || words.contains("parts") else {
        return false
    }
    return !words.isDisjoint(with: ["galette", "gateau", "tarte",
        "flan", "cheesecake", "cake", "quiche", "pizza", "brioche",
        "patisserie", "pithivier", "king"])
}

/// Famille déduite du nom (et de l'indice de rayon pour les portions
/// du quotidien : Boulangerie, Dessert, Boisson, Restaurant…).
func inferredFoodCategoryKind(name: String, brand: String = "",
                              sourceHint: String = "") -> FoodCategoryKind? {
    if drinkKind(for: name, brand: brand) != nil { return .drink }
    // Galette des rois et gâteaux « N parts » : pâtisserie en
    // part, jamais biscuit (capture 02/01/2027).
    if isSliceablePastry(name) { return .pastry }
    if foodNameMatches(name, "galette de sarrasin") {
        return .pastry
    }
    // « Haricot beurre » est un légume, pas du beurre : ces noms
    // composés priment sur le mot « beurre » de la famille huiles
    // (capture 20/12 : 1 c. à soupe par défaut).
    if ["haricot beurre", "haricot plat", "haricot vert",
        "mange tout", "pois mange tout"].contains(where: {
        foodNameMatches(name, $0)
    }) { return .vegetable }
    // Poisson ou viande en sauce : « Maquereaux à la moutarde »
    // Saupiquet classé sauce par le mot « moutarde », servi à la
    // cuillère à soupe (capture 21/12). La protéine nommée prime
    // sur le condiment : portion boîte/filet/grammes, jamais
    // cuillère. Rillettes et tartinables exclus (cuillère
    // légitime), sauce seule sans protéine inchangée.
    let proteinGuardWords = Set(searchTokens(name))
    let spreadNamed = !proteinGuardWords.isDisjoint(with: [
        "rillettes", "rilletta", "tartinable", "houmous", "hummus",
        "tapenade", "guacamole", "tzatziki"])
    if !spreadNamed {
        if !proteinGuardWords.isDisjoint(with: ["maquereau",
            "maquereaux", "sardine", "sardines", "thon", "tuna",
            "saumon", "salmon", "anchois", "anchovy", "hareng",
            "cabillaud", "colin", "merlu", "lieu", "truite",
            "crevette", "crevettes", "moule", "moules", "poisson",
            "fish", "seafood"]) {
            return .fish
        }
        if !proteinGuardWords.isDisjoint(with: ["poulet",
            "chicken", "dinde", "turkey", "boeuf", "beef", "porc",
            "pork", "veau", "veal", "agneau", "lamb", "canard",
            "duck", "viande", "meat", "jambon", "ham"]) {
            return .meat
        }
    }
    let nameWords = FoodNameWords(name)
    if let order = inferredCategoryIndex.firstMatchingOrder(
        words: nameWords, rawText: name) {
        return inferredCategoryKeywords[order].0
    }
    let hint = normalizeFoodName(sourceHint + " " + brand)
    if hint.contains(" boulangerie ") { return .pastry }
    if hint.contains(" dessert ") { return .dessert }
    if hint.contains(" boisson ") { return .drink }
    if [" restaurant ", " fast food ", " mcdonald ", " burger king ",
        " kfc ", " quick ", " domino ", " o tacos "]
        .contains(where: { hint.contains($0) }) {
        return .preparedMeal
    }
    return nil
}

/// Famille effective d'un aliment : boisson d'abord (marque/catégorie/
/// nom, voir drinkKind), puis catégorie produit, puis nom. C'est elle
/// qui pilote unités, libellés et quantités par défaut partout.
private let foodKindLock = NSLock()
private var foodKindCache: [String: FoodCategoryKind?] = [:]

/// Famille effective, mise en cache par (nom, marque, catégories) :
/// les lignes de résultats et le sélecteur de quantité la demandent
/// à chaque rendu, elle ne doit être déduite qu'une fois.
func foodCategoryKind(name: String, brand: String = "",
                      categories: [String] = []) -> FoodCategoryKind? {
    let key = name + "\u{1}" + brand + "\u{1}"
        + categories.joined(separator: "\u{2}")
    foodKindLock.lock()
    if let hit = foodKindCache[key] {
        foodKindLock.unlock(); return hit
    }
    foodKindLock.unlock()
    let kind: FoodCategoryKind?
    if drinkKind(for: name, brand: brand, categories: categories) != nil {
        kind = .drink
    } else if let fromCats = foodCategoryKind(fromCategories: categories) {
        // Catégories « sauces/moutardes » sur une conserve de
        // poisson en sauce : la protéine du nom prime (capture
        // maquereaux moutarde 21/12, cuillère à soupe absurde).
        if isSliceablePastry(name) {
            // Catégories « biscuits/gâteaux » sur une galette des
            // rois : le nom en parts prime (capture 02/01/2027).
            kind = .pastry
        } else if fromCats == .sauce,
           let inferred = inferredFoodCategoryKind(name: name,
                                                   brand: brand),
           inferred == .fish || inferred == .meat {
            kind = inferred
        } else {
            kind = fromCats
        }
    } else {
        kind = inferredFoodCategoryKind(name: name, brand: brand)
    }
    foodKindLock.lock()
    if foodKindCache.count > 20000 { foodKindCache.removeAll() }
    foodKindCache[key] = kind
    foodKindLock.unlock()
    return kind
}

/// Catégories complétées et dédupliquées : canoniques + localisées
/// quand elles existent, sinon catégorie interne déduite du nom, de
/// la marque ou du rayon. Plafonnées, jamais affichées.
func mergedFoodCategories(_ categories: [String], name: String,
                          brand: String = "",
                          sourceHint: String = "") -> [String] {
    var seen = Set<String>()
    var out: [String] = []
    for c in categories {
        let t = c.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty, seen.insert(t.lowercased()).inserted else { continue }
        out.append(t)
        if out.count >= 40 { break }
    }
    if foodCategoryKind(fromCategories: out) == nil {
        if let d = drinkKind(for: name, brand: brand, categories: out) {
            let tag: String
            switch d {
            case .canned: tag = "assiette:energy-drinks"
            case .juice: tag = "assiette:fruit-juices"
            case .milk: tag = "assiette:milks"
            case .water: tag = "assiette:waters"
            case .hot: tag = "assiette:hot-drinks"
            case .wine: tag = "assiette:wines"
            case .spirits: tag = "assiette:spirits"
            case .syrup: tag = "assiette:syrups"
            case .smoothie: tag = "assiette:smoothies"
            case .generic: tag = "assiette:beverages"
            }
            if seen.insert(tag).inserted { out.append(tag) }
        } else if let kind = inferredFoodCategoryKind(
            name: name, brand: brand, sourceHint: sourceHint) {
            let tag = "assiette:\(kind.rawValue)"
            if seen.insert(tag).inserted { out.append(tag) }
        }
    }
    return out
}

/// Texte de recherche de la famille, pour le classement : un produit
/// nommé « Nature » mais catégorisé yaourt doit répondre à « yaourt ».
func foodCategorySearchText(name: String, brand: String = "",
                            categories: [String] = []) -> String {
    switch foodCategoryKind(name: name, brand: brand, categories: categories) {
    case .drink: return "boisson drink"
    case .fruit: return "fruit fruits"
    case .vegetable: return "legume legumes vegetable"
    case .legume: return "legumineuse lentilles pois chiches haricots"
    case .pastaRice: return "pates riz feculents"
    case .grainFlour: return "farine cereales"
    case .bread: return "pain boulangerie"
    case .pastry: return "viennoiserie patisserie gateau"
    case .biscuit: return "biscuit biscuits"
    case .candy: return "bonbon bonbons confiserie"
    case .chocolate: return "chocolat"
    case .chips: return "chips aperitif snack sale"
    case .breakfastCereal: return "cereales petit dejeuner muesli granola"
    case .yogurt: return "yaourt yogourt skyr fromage blanc"
    case .compote: return "compote"
    case .cheese: return "fromage"
    case .dairy: return "produit laitier"
    case .egg: return "oeuf oeufs"
    case .meat: return "viande"
    case .fish: return "poisson fruits de mer"
    case .charcuterie: return "charcuterie jambon saucisson"
    case .preparedMeal: return "plat prepare plat cuisine"
    case .pizza: return "pizza quiche"
    case .sandwichBurger: return "sandwich burger"
    case .soup: return "soupe veloute"
    case .sauce: return "sauce condiment"
    case .spread: return "pate a tartiner tartinable"
    case .oilFat: return "huile matiere grasse beurre"
    case .jamHoneySugar: return "confiture miel sucre"
    case .nutsSeeds: return "noix graines fruits a coque"
    case .driedFruit: return "fruits secs"
    case .iceCream: return "glace sorbet"
    case .dessert: return "dessert"
    case .babyFood: return "bebe petit pot"
    case .supplement: return "proteine complement"
    case nil: return ""
    }
}

/// Familles proposées à la création d'un aliment personnalisé :
/// l'utilisateur choisit le type, les unités logiques suivent.
struct CustomFoodCategoryOption: Identifiable {
    var tag: String
    var label: String
    var id: String { tag }
}

let customFoodCategoryOptions: [CustomFoodCategoryOption] = [
    CustomFoodCategoryOption(tag: "", label: "Automatique (d'après le nom)"),
    CustomFoodCategoryOption(tag: "assiette:fruit", label: "Fruit"),
    CustomFoodCategoryOption(tag: "assiette:vegetable", label: "Légume"),
    CustomFoodCategoryOption(tag: "assiette:meat", label: "Viande / volaille"),
    CustomFoodCategoryOption(tag: "assiette:fish", label: "Poisson / fruits de mer"),
    CustomFoodCategoryOption(tag: "assiette:charcuterie", label: "Charcuterie"),
    CustomFoodCategoryOption(tag: "assiette:egg", label: "Œuf"),
    CustomFoodCategoryOption(tag: "assiette:yogurt", label: "Yaourt / fromage blanc"),
    CustomFoodCategoryOption(tag: "assiette:cheese", label: "Fromage"),
    CustomFoodCategoryOption(tag: "assiette:bread", label: "Pain"),
    CustomFoodCategoryOption(tag: "assiette:pastry", label: "Viennoiserie / pâtisserie"),
    CustomFoodCategoryOption(tag: "assiette:biscuit", label: "Biscuit"),
    CustomFoodCategoryOption(tag: "assiette:candy", label: "Bonbon / confiserie"),
    CustomFoodCategoryOption(tag: "assiette:chocolate", label: "Chocolat"),
    CustomFoodCategoryOption(tag: "assiette:breakfastCereal", label: "Céréales du petit déjeuner"),
    CustomFoodCategoryOption(tag: "assiette:pastaRice", label: "Pâtes / riz / féculents"),
    CustomFoodCategoryOption(tag: "assiette:legume", label: "Légumineuses"),
    CustomFoodCategoryOption(tag: "assiette:soup", label: "Soupe"),
    CustomFoodCategoryOption(tag: "assiette:sauce", label: "Sauce / condiment"),
    CustomFoodCategoryOption(tag: "assiette:spread", label: "Pâte à tartiner / tartinable"),
    CustomFoodCategoryOption(tag: "assiette:oilFat", label: "Huile / matière grasse"),
    CustomFoodCategoryOption(tag: "assiette:jamHoneySugar", label: "Confiture / miel / sucre"),
    CustomFoodCategoryOption(tag: "assiette:compote", label: "Compote"),
    CustomFoodCategoryOption(tag: "assiette:nutsSeeds", label: "Noix / graines"),
    CustomFoodCategoryOption(tag: "assiette:chips", label: "Chips / apéritif"),
    CustomFoodCategoryOption(tag: "assiette:preparedMeal", label: "Plat préparé"),
    CustomFoodCategoryOption(tag: "assiette:pizza", label: "Pizza / quiche"),
    CustomFoodCategoryOption(tag: "assiette:sandwichBurger", label: "Sandwich / burger"),
    CustomFoodCategoryOption(tag: "assiette:iceCream", label: "Glace / sorbet"),
    CustomFoodCategoryOption(tag: "assiette:dessert", label: "Dessert"),
    CustomFoodCategoryOption(tag: "assiette:beverages", label: "Boisson"),
    CustomFoodCategoryOption(tag: "assiette:supplement", label: "Complément / protéine"),
]

// MARK: - Classement « aliment simple d'abord »

/// Score de simplicité d'un nom d'aliment pour une requête (plus bas =
/// plus simple, donc plus haut dans la recherche) : pénalités de
/// préparation (même liste que l'estimateur de recettes, complétée),
/// bonus cru/nature/aliment moyen. Une pénalité ne compte que si le mot
/// est dans le nom et absent de la requête (« tomate cuite » cherchée
/// reste en tête). Tri d'affichage uniquement, données inchangées.
/// Pénalités de préparation, liste fixe calculée une fois (avant :
/// reconstruite à chaque aliment classé).
private let simpleFoodPenalties = ["plantain", "chevre", "brebis", "jument", "sauvage", "pilon",
        "grisons", "orge", "avoine", "allongee", "cerise", "cuit", "cuite", "cuits",
        "cuites", "conserve", "appertise", "appertisee", "appertises", "sirop", "preemballe",
        "preemballee", "rayon", "surgele", "surgelee", "deshydrate", "deshydratee", "puree",
        "rillettes", "marinade", "fume", "fumee", "grille", "grillee", "roti", "rotie",
        "frit", "frite", "pane", "instantane", "precuis", "bouilli", "bouillie",
        "concentre", "concentree", "coulis", "confiture", "nectar", "jus", "aromatise",
        "aromatisee", "sucre", "sucree", "en sauce", "farci", "farcie", "bebe",
        "nourrisson", "belle helene", "poudre", "chausson", "gateau", "tarte", "confit",
        "marine", "marinee", "sale", "salee", "au lait", "a la creme", "en boite",
        "egoutte", "egouttee", "edulcorant", "edulcorants", "sans sucres",
        "sans sucre", "zero", "light", "allege", "allegee",
        // Batterie 18/12 : parfum/variante non demandés (« pain au
        // chocolat » pour « pain », « confiture de lait » pour
        // « confiture », « citron givré » pour « citron », café
        // sec pour « café », « eau de coco/vie » pour « eau »).
        "de lait", "sorbet", "givre", "givree", "moulu",
        "moulue", "cuisse", "amande", "amandes",
        "au yaourt", "a l eau",
        // Équivalents étrangers : la même logique « simple d'abord »
        // doit valoir pour USDA, BLS, CREA et les génériques espagnols.
        "cooked", "fried", "roasted", "grilled", "baked", "boiled", "canned",
        "sweetened", "flavored", "flavoured", "smoked", "dried", "frozen",
        "prepared", "instant", "powdered", "concentrated", "in syrup",
        "gekocht", "gebraten", "gegrillt", "gerostet", "geraeuchert",
        "getrocknet", "gefroren", "konserve", "gezuckert", "aromatisiert",
        "cocido", "cocida", "frito", "frita", "asado", "asada", "ahumado",
        "enlatado", "endulzado", "congelado", "deshidratado",
        "cotto", "cotta", "fritto", "fritta", "arrosto", "affumicato",
        "congelato", "essiccato", "zuccherato", "in scatola"]

func simpleFoodScore(name: String, query: String) -> Double {
    let n = normalizeFoodName(name)
    let q = normalizeFoodName(query)
    var score = 0.0
    for w in simpleFoodPenalties where n.contains(" \(w) ") && !q.contains(" \(w) ") {
        score += 4
    }
    // Cas particuliers : « pomme » ne doit pas ramener la pomme de terre,
    // « oeuf » ne doit pas ramener le blanc/jaune avant l'œuf entier.
    if q.contains(" pomme ") && !q.contains(" terre ") && n.contains(" pomme de terre ") {
        score += 8
    }
    if q.contains(" oeuf ") || q.contains(" oeufs ") {
        for w in ["blanc", "jaune"] where n.contains(" \(w) ") && !q.contains(" \(w) ") {
            score += 6
        }
    }
    if ["cru", "crue", "crus", "crues"].contains(where: { n.contains(" \($0) ") }) {
        score -= 3
    }
    if n.contains(" nature ") { score -= 2 }
    if n.contains(" aliment moyen ") { score -= 2 }
    if n.contains(" frais ") || n.contains(" fraiche ") { score -= 1 }
    if ["raw", "fresh", "plain", "natural", "roh", "frisch", "natur",
        "crudo", "cruda", "fresco", "fresca", "naturale"]
        .contains(where: { n.contains(" \($0) ") }) {
        score -= 2
    }
    let words = n.split(separator: " ").count
    if words > 4 { score += min(4, Double(words - 4) * 0.5) }
    return score
}

/// Mots de liaison ignorés dans une requête (« huile d'olive »,
/// « compote de pomme » doivent retrouver les fiches même si l'ordre
/// ou les liaisons diffèrent). « the » n'y est pas : normalisé,
/// c'est « thé » en français, et la recherche « thé » ne ramenait
/// rien du tout (batterie 18/12).
private let searchStopwords: Set<String> = ["de", "du", "des", "la", "le", "les",
    "au", "aux", "a", "d", "l", "en", "et", "ou", "of", "with", "and", "or",
    "in", "on", "und", "mit", "von", "der", "die", "das", "den", "con", "di",
    "e", "y", "il", "lo", "gli", "al", "alla", "del", "della"]

func searchTokens(_ s: String) -> [String] {
    normalizeFoodName(s).split(separator: " ").map(String.init)
        .filter { !searchStopwords.contains($0) }
}

/// Synonymes de requête, contextuels : « blanc de poulet » = filet,
/// « lait d'amande » = boisson à l'amande, « thon en boîte » =
/// appertisé, « crème fraîche » = crème épaisse, « patate » seule =
/// pomme de terre, « jambon blanc » = jambon cuit.
private func queryTokenAlternatives(_ token: String, queryTokens: [String]) -> [String] {
    var alt = [token]
    let q = Set(queryTokens)
    switch token {
    case "grec": alt.append("grecque")
    case "grecque": alt.append("grec")
    case "boite": alt += ["appertise", "appertises", "conserve"]
    case "escalope" where q.contains("poulet"): alt.append("filet")
    case "blanc" where !q.intersection(["poulet", "dinde", "volaille"]).isEmpty:
        alt.append("filet")
    case "lait" where !q.intersection(["amande", "avoine", "soja", "noisette", "coco", "vegetal", "vegetale"]).isEmpty:
        alt.append("boisson")
    case "fraiche" where q.contains("creme"): alt.append("epaisse")
    // Français courant / fautes fréquentes.
    case "steack": alt += ["steak", "bifteck"]
    case "bifteck": alt += ["steak", "boeuf"]
    case "hache", "hachee" where q.contains("boeuf"): alt += ["steak", "viande"]
    case "cacahuete", "cacahuetes": alt.append("arachide")
    case "arachide": alt.append("cacahuete")
    case "pates": alt.append("pate")
    case "spaghettis": alt.append("spaghetti")
    case "frites": alt.append("frite")
    case "dur" where q.contains("oeuf"): alt += ["cuit", "dur"]
    case "mollet" where q.contains("oeuf"): alt.append("cuit")
    case "rapé", "rape" where q.contains("fromage"): alt += ["emmental", "gruyere"]
    case "soda": alt.append("cola")
    case "cola": alt += ["soda", "coca"]
    case "coca": alt.append("cola")
    case "yaourt": alt += ["yogourt", "yogurt", "joghurt", "yogur"]
    case "yogourt": alt += ["yaourt", "yogurt"]
    // Anglais (USDA) et variantes internationales.
    case "yoghurt": alt += ["yogurt", "yaourt", "joghurt", "yogur"]
    case "yogurt": alt += ["yoghurt", "yaourt", "joghurt", "yogur"]
    case "aubergine": alt.append("eggplant")
    case "eggplant": alt.append("aubergine")
    case "courgette": alt.append("zucchini")
    case "zucchini": alt.append("courgette")
    case "coriander": alt.append("cilantro")
    case "cilantro": alt.append("coriander")
    case "prawn", "prawns": alt.append("shrimp")
    case "shrimp": alt += ["prawn", "crevette"]
    case "crisps": alt.append("chips")
    case "fries": alt += ["fried", "frites"]
    case "oatmeal": alt.append("oats")
    case "oats": alt += ["oatmeal", "avoine", "hafer"]
    case "minced": alt.append("ground")
    case "ground" where q.contains("beef"): alt.append("minced")
    case "beefsteak": alt.append("steak")
    case "sweetcorn": alt.append("corn")
    case "corn": alt += ["sweetcorn", "mais"]
    // Allemand (BLS) : pluriels et composés fréquents.
    case "joghurt": alt += ["yogurt", "yaourt", "yogur"]
    case "haehnchen": alt += ["hahnchen", "huhn", "huhner", "poulet"]
    case "hahnchen": alt += ["haehnchen", "huhn", "huhner", "poulet"]
    case "huhn": alt += ["haehnchen", "huhner"]
    case "rind": alt.append("rindfleisch")
    case "schwein": alt.append("schweinefleisch")
    case "kartoffeln": alt.append("kartoffel")
    case "eier": alt.append("ei")
    case "apfel": alt.append("aepfel")
    case "bananen": alt.append("banane")
    case "tomaten": alt.append("tomate")
    case "haferflocken": alt += ["hafer", "oats"]
    // Espagnol / italien.
    case "yogur": alt += ["yogurt", "yaourt", "joghurt"]
    case "platano": alt.append("banana")
    case "banana": alt.append("platano")
    case "fresa": alt.append("frutilla")
    case "frutilla": alt.append("fresa")
    case "aguacate": alt.append("palta")
    case "palta": alt.append("aguacate")
    case "maiz": alt.append("choclo")
    case "choclo": alt.append("maiz")
    case "uova": alt.append("uovo")
    case "uovo": alt.append("uova")
    default: break
    }
    return alt
}

private func rewrittenQueryTokens(_ query: String) -> [String] {
    var tokens = searchTokens(query)
    // « maison / fait maison » est un qualifiant, pas un mot exigé :
    // « sauce tomate maison » ne matchait que les plats de la marque
    // Maison, le générique sans « maison » était exclu (20/12).
    if tokens.count > 1 {
        tokens = tokens.filter { !["maison", "faite", "fait"].contains($0) }
    }
    if tokens == ["patate"] || tokens == ["patates"] { return ["pomme", "terre"] }
    if tokens == ["jambon", "blanc"] { return ["jambon", "cuit"] }
    if tokens == ["lait", "vegetal"] || tokens == ["lait", "vegetale"] {
        return ["boisson", "vegetale"]
    }
    if tokens == ["pate", "tartiner"] { return ["pate", "tartiner"] }
    if tokens == ["beurre", "cacahuete"] { return ["beurre", "cacahuete"] }
    return tokens
}

/// Correspondance d'un mot de requête à un mot du nom : égalité,
/// pluriel simple, accord en genre/nombre (cuit/cuite, grec/grecque),
/// ou préfixe en cours de frappe (« banan » → banane, pénalisé dans
/// le score pour ne pas passer devant un mot exact : « chèvre » ne
/// doit pas ramener chevreau avant le fromage de chèvre).
/// Renvoie 0 = exact, 1 = préfixe, nil = pas de correspondance.
private func searchTokenMatch(_ token: String, nameWords: [String],
                              queryTokens: [String]) -> Int? {
    var prefixOnly = false
    for candidate in queryTokenAlternatives(token, queryTokens: queryTokens) {
        for word in nameWords {
            if word == candidate || word == candidate + "s" || word == candidate + "x"
                || candidate == word + "s" || candidate == word + "x" {
                return 0
            }
            if candidate.count >= 4, word.hasPrefix(candidate) {
                let suffix = String(word.dropFirst(candidate.count))
                if ["e", "es", "ee", "ees", "que", "ques"].contains(suffix) { return 0 }
                prefixOnly = true
            }
            if word.count >= 4, candidate.hasPrefix(word) {
                let suffix = String(candidate.dropFirst(word.count))
                if ["e", "es", "ee", "ees"].contains(suffix) { return 0 }
            }
        }
    }
    // Composés allemands et noms collés : « kartoffel » dans
    // « Süßkartoffel », « hafer » dans « Haferflocken ». Pénalisé
    // comme un préfixe pour ne pas passer devant le mot exact.
    if token.count >= 5, nameWords.contains(where: { $0.contains(token) }) {
        return 1
    }
    return prefixOnly ? 1 : nil
}

/// Rang de correspondance nom/requête, mot par mot (l'ordre et les
/// liaisons ne comptent plus : « poulet grillé », « huile olive »,
/// « escalope poulet » retrouvent leurs fiches) : 0 exact, 1 tous les
/// mots présents et le premier en tête du nom, 2 tous les mots
/// présents, 3 sous-chaîne (marques composées), 4 sinon.
/// Frontière de mot toujours exigée pour l'exact : « poire » ne
/// correspond pas à « poireau » en exact, seulement en préfixe pénalisé.
func foodNameRank(name: String, query: String) -> Int {
    let n = normalizeFoodName(name).trimmingCharacters(in: .whitespaces)
    let q = normalizeFoodName(query).trimmingCharacters(in: .whitespaces)
    guard !q.isEmpty else { return 4 }
    if n == q { return 0 }
    // Japonais / chinois : pas d'espaces entre les mots, la
    // correspondance se fait en sous-chaîne (« 鶏むね » dans le nom).
    let isCJK = q.unicodeScalars.contains {
        (0x3040...0x30FF).contains($0.value) || (0x4E00...0x9FFF).contains($0.value)
    }
    if isCJK {
        if n.hasPrefix(q) { return 1 }
        if n.contains(q) { return 2 }
        return 4
    }
    let queryTokens = rewrittenQueryTokens(query)
    guard !queryTokens.isEmpty else { return 4 }
    let nameWords = searchTokens(name)
    guard queryTokens.allSatisfy({
        searchTokenMatch($0, nameWords: nameWords, queryTokens: queryTokens) != nil
    }) else {
        if n.replacingOccurrences(of: " ", with: "")
            .contains(q.replacingOccurrences(of: " ", with: "")) { return 3 }
        return 4
    }
    if let first = nameWords.first, let head = queryTokens.first,
       searchTokenMatch(head, nameWords: [first], queryTokens: queryTokens) != nil {
        return 1
    }
    return 2
}

/// Score de pertinence unique pour classer toutes les sources
/// (plus bas = plus haut) : rang de correspondance, simplicité
/// (cru/nature d'abord, préparations ensuite), mot de tête exact,
/// pénalité de préfixe en cours de frappe, et quelques aliments
/// courants remontés (farine de blé, lait demi-écrémé, jambon cuit).
/// Avant, la simplicité passait avant le rang : « beurre » ramenait
/// le haricot beurre, « sucre » un yaourt sucré, « amande » une dragée.
func foodRelevanceScore(name: String, query: String) -> Double {
    let rank = foodNameRank(name: name, query: query)
    if rank == 0 { return -20 }
    var score = Double(rank) * 6 + simpleFoodScore(name: name, query: query)
    let queryTokens = rewrittenQueryTokens(query)
    let nameWords = searchTokens(name)
    if let first = nameWords.first, let head = queryTokens.first,
       first == head || first == head + "s" || first == head + "x" {
        score -= 4
    }
    // Mot exact cherché présent : bonus. Mot retrouvé seulement par
    // synonyme (« bifteck » → tous les bœufs) : pénalité, sinon le
    // synonyme large écrase la fiche qui porte le mot exact.
    for token in queryTokens {
        if nameWords.contains(token) || nameWords.contains(token + "s")
            || nameWords.contains(token + "x") {
            score -= 5
        } else if searchTokenMatch(token, nameWords: nameWords,
                                   queryTokens: queryTokens) == 0 {
            score += 4
        }
    }
    if queryTokens.contains(where: {
        searchTokenMatch($0, nameWords: nameWords, queryTokens: queryTokens) == 1
    }) {
        score += 8
    }
    let n = normalizeFoodName(name)
    if queryTokens == ["farine"], n.contains(" ble ") { score -= 3 }
    if queryTokens == ["lait"], n.contains(" demi ecreme ") { score -= 3 }
    if queryTokens == ["jambon"], n.hasPrefix(" jambon cuit ") { score -= 8 }
    if queryTokens == ["poulet"], n.contains(" viande crue ") { score -= 2 }
    if queryTokens == ["salade"], n.contains(" salade de fruits ") { score += 6 }
    // Requête « sauce X / soupe X / purée X » : l'aliment générique
    // en tête de nom d'abord, les plats composés qui contiennent
    // l'aliment ensuite (« Cannellonis … sauce tomate Maison »
    // devant « Sauce tomate, faite maison », capture 20/12).
    if ["sauce", "soupe", "puree", "veloute"].contains(queryTokens.first ?? ""),
       let first = nameWords.first, first != queryTokens.first {
        score += 10
    }
    // Batterie 18/12, aliments courants remontés : thon en boîte
    // avant les espèces crues, salade verte, compote de pomme,
    // café prêt à boire avant le café sec ; fromage blanc et
    // chocolat blanc relégués quand ils ne sont pas demandés.
    if queryTokens == ["thon"],
       n.contains(" appertise") || n.contains(" au naturel ") { score -= 6 }
    if queryTokens == ["salade"], n.contains(" salade verte ") { score -= 4 }
    if queryTokens == ["compote"], n.contains(" pomme") { score -= 4 }
    if queryTokens == ["cafe"], n.contains(" pret a boire ") { score -= 6 }
    if queryTokens == ["fromage"], n.contains(" fromage blanc ") { score += 6 }
    if queryTokens == ["chocolat"], n.contains(" chocolat blanc ") { score += 4 }
    // Parfum chocolat non demandé sur un aliment générique
    // (« pain » → pain au chocolat relégué), sans pénaliser les
    // produits de marque au chocolat cherchés par leur marque
    // (« Prince goût chocolat », « Coco Pops »).
    if ["pain", "biscuit", "cereales", "glace", "croissant"]
        .contains(queryTokens.first ?? ""), queryTokens.count == 1,
       n.contains(" chocolat") { score += 4 }
    if queryTokens == ["eau"],
       n.contains(" coco ") || n.contains(" de vie ") { score += 6 }
    if queryTokens == ["miel"], n.contains(" pops ") { score += 8 }
    if queryTokens == ["the"], n.contains(" infuse") { score -= 6 }
    if queryTokens == ["cafe"],
       n.contains(" grains ") || n.contains(" capsules ") { score += 6 }
    if queryTokens == ["thon"], n.contains(" au naturel ") { score -= 4 }
    if queryTokens == ["cafe"], n.contains(" decafeine") { score += 4 }
    // « pomme » seule = le fruit ; l'homonyme passe après les
    // variétés de pommes (capture 18/12).
    if queryTokens == ["pomme"], n.contains(" pomme de terre ") { score += 8 }
    if queryTokens == ["chevre"], n.contains(" fromage ") { score -= 4 }
    if queryTokens == ["noix"], n.contains(" cerneau ") { score -= 4 }
    if Set(queryTokens) == ["blanc", "poulet"] || Set(queryTokens) == ["escalope", "poulet"],
       n.contains(" filet ") { score -= 6 }
    // Phrase exacte de la requête en tête du nom (« Blanc de poulet
    // doré au four » pour « blanc de poulet ») : le produit cherché
    // doit rester dans les premiers résultats visibles, pas derrière
    // tous les génériques synonymes (capture 18/12). Accord en
    // genre/nombre accepté (« yaourt grec » → « Yaourt à la
    // grecque… »), mais pas les synonymes (« blanc » → « filet »).
    if queryTokens.count >= 2, nameWords.count >= queryTokens.count,
       zip(queryTokens, nameWords).allSatisfy({ token, word in
           word == token || word == token + "s" || word == token + "x"
               || (token.count >= 4 && word.hasPrefix(token)
                   && ["e", "es", "ee", "ees", "que", "ques"]
                       .contains(String(word.dropFirst(token.count))))
       }) {
        score -= 6
    }
    if queryTokens == ["milk"], n.contains(" whole ") { score -= 2 }
    if queryTokens == ["egg"], n.contains(" whole ") { score -= 3 }
    if queryTokens == ["rice"], n.contains(" white ") { score -= 2 }
    if queryTokens == ["chicken"], n.contains(" breast ") { score -= 2 }
    if queryTokens == ["milch"], n.contains(" vollmilch ") { score -= 2 }
    if queryTokens == ["leche"], n.contains(" entera ") { score -= 2 }
    if queryTokens == ["latte"], n.contains(" intero ") { score -= 2 }
    return score
}

/// Vrai si le nom correspond à la requête à une faute de frappe près
/// sur un mot d'au moins 5 lettres (« bananne », « choclat »), les
/// autres mots devant correspondre normalement. Repli uniquement
/// quand la recherche normale ramène presque rien.
func foodNameTypoMatch(name: String, query: String) -> Bool {
    let queryTokens = rewrittenQueryTokens(query)
    let nameWords = searchTokens(name)
    guard !queryTokens.isEmpty else { return false }
    func editDistanceOne(_ a: String, _ b: String) -> Bool {
        let x = Array(a), y = Array(b)
        if x.count == y.count {
            let diff = zip(x, y).filter { $0 != $1 }.count
            if diff == 1 { return true }
            // Transposition de deux lettres voisines (« chocloat »).
            let idx = zip(x, y).enumerated().filter { $0.element.0 != $0.element.1 }.map { $0.offset }
            return idx.count == 2 && idx[1] == idx[0] + 1
                && x[idx[0]] == y[idx[1]] && x[idx[1]] == y[idx[0]]
        }
        guard abs(x.count - y.count) == 1 else { return false }
        let (short, long) = x.count < y.count ? (x, y) : (y, x)
        var i = 0, j = 0, skipped = false
        while i < short.count, j < long.count {
            if short[i] == long[j] { i += 1; j += 1 }
            else if !skipped { skipped = true; j += 1 }
            else { return false }
        }
        return true
    }
    var typoUsed = false
    for token in queryTokens {
        if searchTokenMatch(token, nameWords: nameWords, queryTokens: queryTokens) != nil {
            continue
        }
        guard !typoUsed, token.count >= 5,
              nameWords.contains(where: { editDistanceOne(token, $0) }) else { return false }
        typoUsed = true
    }
    return typoUsed
}

// MARK: - Densités (g par ml) pour le repli volumique

/// Densité en g/ml d'après le nom de l'aliment (1,0 par défaut :
/// eau, jus, crème). Sert au repli quand aucune valeur de table
/// n'existe pour l'unité choisie (ex. 1 c. à soupe de lait = 15 ml × 1,03).
func density(for foodName: String, brand: String = "", categories: [String] = []) -> Double {
    switch drinkKind(for: foodName, brand: brand, categories: categories) {
    case .syrup: return 1.3
    case .juice: return 1.04
    case .milk: return 1.03
    default: break
    }
    switch foodCategoryKind(name: foodName, brand: brand, categories: categories) {
    case .oilFat: return 0.92
    case .jamHoneySugar:
        return foodNameMatches(foodName, "miel") || foodNameMatches(foodName, "honey")
            ? 1.42 : 1.35
    case .sauce: return 1.05
    case .spread: return 0.95
    case .yogurt, .compote, .soup, .dairy: return 1.03
    case .grainFlour:
        if foodNameMatches(foodName, "cacao") || foodNameMatches(foodName, "cocoa") {
            return 0.5
        }
        return 0.55
    case .nutsSeeds, .breakfastCereal: return 0.45
    default: break
    }
    if foodNameMatches(foodName, "huile") || foodNameMatches(foodName, "oil") { return 0.92 }
    if foodNameMatches(foodName, "miel") || foodNameMatches(foodName, "honey") { return 1.42 }
    if foodNameMatches(foodName, "sirop") || foodNameMatches(foodName, "syrup") { return 1.3 }
    if foodNameMatches(foodName, "jus") || foodNameMatches(foodName, "juice") { return 1.04 }
    if foodNameMatches(foodName, "confiture") { return 1.35 }
    if foodNameMatches(foodName, "cacao") { return 0.5 }
    if foodNameMatches(foodName, "lait") || foodNameMatches(foodName, "milk") { return 1.03 }
    return 1.0
}

// MARK: - Table cuillères / tasse (valeurs usuelles, en grammes)

private struct SpoonEntry {
    var keys: [String]
    var cac: Double?
    var cas: Double?
    var tasse: Double?
    var exclude: [String] = []
}

/// Valeurs de référence par aliment (première correspondance gagne,
/// du plus précis au plus général).
private let spoonTable: [SpoonEntry] = [
    SpoonEntry(keys: ["huile", "oil"], cac: 4.5, cas: 13.5),
    SpoonEntry(keys: ["beurre", "butter"], cac: 5, cas: 14),
    SpoonEntry(keys: ["sucre", "sugar"], cac: 4, cas: 12),
    SpoonEntry(keys: ["farine", "flour"], cac: 3, cas: 8),
    SpoonEntry(keys: ["miel", "honey"], cac: 7, cas: 21),
    SpoonEntry(keys: ["confiture", "jam", "marmalade"], cas: 20),
    SpoonEntry(keys: ["cacao", "cocoa"], cas: 7),
    SpoonEntry(keys: ["riz", "rice"], tasse: 185),
    SpoonEntry(keys: ["pates", "spaghetti", "penne", "coquillettes", "fusilli", "macaroni", "nouilles", "pasta", "noodles"],
               tasse: 100, exclude: ["tartiner"]),
    SpoonEntry(keys: ["lait", "milk"], cas: 15, tasse: 240),
    SpoonEntry(keys: ["creme", "cream"], cas: 15),
    SpoonEntry(keys: ["jus", "juice"], tasse: 240),
]

private func spoonEntry(for foodName: String, brand: String = "",
                        categories: [String] = []) -> SpoonEntry? {
    if let e = spoonTable.first(where: { e in
        e.keys.contains { foodNameMatches(foodName, $0) }
            && !e.exclude.contains { foodNameMatches(foodName, $0) }
    }) { return e }
    // Valeurs usuelles par famille quand le nom ne dit rien
    // (« Nature » catégorisé yaourt, « Original » catégorisé sauce…).
    switch foodCategoryKind(name: foodName, brand: brand, categories: categories) {
    case .oilFat: return SpoonEntry(keys: [], cac: 4.5, cas: 13.5)
    case .sauce, .spread: return SpoonEntry(keys: [], cac: 5, cas: 15)
    case .jamHoneySugar: return SpoonEntry(keys: [], cac: 7, cas: 20)
    case .yogurt, .compote, .dairy, .dessert:
        return SpoonEntry(keys: [], cas: 15, tasse: 240)
    case .soup: return SpoonEntry(keys: [], cas: 15, tasse: 240)
    case .breakfastCereal: return SpoonEntry(keys: [], cas: 5, tasse: 40)
    case .pastaRice: return SpoonEntry(keys: [], cas: 15, tasse: 150)
    case .legume: return SpoonEntry(keys: [], cas: 15, tasse: 180)
    case .grainFlour: return SpoonEntry(keys: [], cac: 3, cas: 8, tasse: 120)
    case .nutsSeeds, .driedFruit:
        return SpoonEntry(keys: [], cac: 3, cas: 10, tasse: 120)
    case .cheese: return SpoonEntry(keys: [], cas: 5)
    case .supplement: return SpoonEntry(keys: [], cac: 5, cas: 10)
    case .babyFood: return SpoonEntry(keys: [], cas: 15)
    default: return nil
    }
}

// MARK: - Poids d'une pièce (en grammes)

/// Poids d'une pièce pour les aliments qui se comptent
/// (première correspondance gagne, du plus précis au plus général :
/// « oeuf de caille » avant « oeuf »).
private let unitWeights: [(keys: [String], grams: Double)] = [
    // Viennoiseries et pâtisseries (poids usuels d'une pièce, prudents :
    // chouquette ~15 g, croissant ~60 g, pain au chocolat ~70 g)
    (["galette des rois", "frangipane"], 80),
    (["galette de sarrasin"], 60),
    (["galette de riz", "galette de mais"], 9),
    (["chouquette"], 15),
    (["pain au chocolat", "chocolatine"], 70),
    (["croissant"], 60),
    (["pain suisse", "brioche suisse"], 80),
    (["chausson aux pommes"], 90),
    (["brioche"], 60),
    (["madeleine"], 25),
    (["financier"], 20),
    (["muffin"], 80),
    (["cookie"], 40),
    (["brownie"], 60),
    (["beignet", "donut", "doughnut"], 60),
    (["eclair"], 80),
    (["tartelette"], 90),
    (["macaron"], 15),
    (["canele"], 45),
    (["palmier"], 30),
    (["gaufre"], 60),
    (["crepe"], 50),
    (["pancake"], 40),
    (["part de tarte", "tarte", "part de gateau", "gateau", "quiche", "pizza"], 100),
    (["cake", "pain d'epices"], 40),
    // Biscuits
    (["speculoos"], 8),
    (["petit beurre"], 9),
    (["sable"], 12),
    (["galette"], 15),
    (["boudoir"], 8),
    // Bonbons et chocolats
    (["barre chocolatee", "barre de chocolat"], 45),
    (["tablette de chocolat", "chocolat tablette"], 100),
    (["carre de chocolat", "chocolat"], 5),
    (["bonbon"], 5),
    (["dragee"], 3),
    (["chewing gum", "chewing-gum"], 2),
    (["sucette"], 12),
    (["guimauve", "chamallow"], 8),
    (["nougat"], 20),
    (["praline"], 10),
    (["truffe au chocolat"], 12),
    // Charcuterie en tranches et compote en pot
    (["tranche de saucisson", "saucisson", "salami"], 10),
    (["mortadelle"], 20),
    (["bacon"], 15),
    (["compote"], 100),
    (["oeuf de caille"], 10),
    (["blanc d'oeuf"], 33),
    (["jaune d'oeuf"], 17),
    (["oeuf"], 60),
    (["pomme de terre"], 150),
    (["pomme"], 150),
    (["banane"], 120),
    (["orange"], 150),
    (["kiwi"], 75),
    (["yaourt", "lait fermente", "yogurt", "yoghurt"], 125),
    (["soupe", "soup", "veloute", "bouillon"], 250),
    (["tranche de pain", "pain blanc", "pain complet", "pain de campagne", "pain de mie", "pain aux cereales", "baguette", "pain"], 30),
    (["tranche de jambon", "jambon"], 40),
    (["saucisse", "merguez", "chipolata"], 60),
    (["pate de campagne", "pate de foie", "terrine"], 40),
    (["tranche de fromage"], 20),
    (["biscuit"], 10),
    (["avocat"], 150),
    (["tomate"], 120),
    (["carotte"], 100),
    (["oignon"], 80),
    (["gousse d'ail"], 5),
    (["noix"], 5),
    (["amande"], 1.5),
    (["datte"], 8),
    (["pruneau"], 10),
    (["abricot sec"], 8),
    (["figue seche"], 15),
    // Fruits (chair comestible, façon Yazio « 1 fruit »)
    (["clementine", "mandarine"], 75),
    (["citron"], 60),
    (["pamplemousse", "pomelo"], 200),
    (["poire"], 160),
    (["peche"], 150),
    (["nectarine", "brugnon"], 140),
    (["prune"], 60),
    (["abricot"], 45),
    (["cerise"], 8),
    (["fraise"], 15),
    (["framboise"], 4),
    (["mure"], 5),
    (["myrtille"], 1.5),
    (["grain de raisin"], 5),
    (["figue"], 50),
    (["kaki"], 170),
    (["mangue"], 200),
    (["grenade"], 150),
    (["fruit de la passion"], 30),
    (["litchi"], 10),
    // Légumes qui se comptent
    (["courgette"], 200),
    (["poivron"], 150),
    (["concombre"], 250),
    (["betterave"], 100),
    (["navet"], 100),
    (["poireau"], 150),
    (["endive"], 100),
    (["champignon"], 20),
]

/// Fruits pour lesquels l'unité s'affiche « fruit » comme sur Yazio.
private let fruitKeys = ["pomme", "banane", "orange", "kiwi", "clementine", "mandarine",
    "citron", "pamplemousse", "pomelo", "poire", "peche", "nectarine", "brugnon",
    "prune", "abricot", "cerise", "fraise", "framboise", "mure", "myrtille",
    "figue", "kaki", "mangue", "grenade", "litchi", "avocat", "datte"]

func isFruit(_ foodName: String) -> Bool {
    fruitKeys.contains { foodNameMatches(foodName, $0) }
        && !foodNameMatches(foodName, "pomme de terre")
}

/// Libellé de l'unité pièce pour cet aliment : « fruit » ou « unité ».
func pieceLabel(for foodName: String, qty: Double = 1,
                brand: String = "", categories: [String] = []) -> String {
    // Part de galette/gâteau : « part », jamais « biscuit ».
    if isSliceablePastry(foodName) {
        return qty > 1 ? String(localized: "parts") : String(localized: "part")
    }
    // La famille d'abord : un yaourt aux fruits est un pot, un
    // fromage « Orange » n'est pas un fruit, une pizza une part.
    switch foodCategoryKind(name: foodName, brand: brand, categories: categories) {
    case .yogurt, .compote, .babyFood:
        return qty > 1 ? String(localized: "pots") : String(localized: "pot")
    case .soup:
        return qty > 1 ? String(localized: "bols") : String(localized: "bol")
    case .pizza:
        return qty > 1 ? String(localized: "parts") : String(localized: "part")
    case .bread:
        return qty > 1 ? String(localized: "tranches") : String(localized: "tranche")
    case .charcuterie:
        if ["saucisse", "merguez", "chipolata"].contains(where: {
            foodNameMatches(foodName, $0)
        }) {
            return qty > 1 ? String(localized: "pièces") : String(localized: "pièce")
        }
        return qty > 1 ? String(localized: "tranches") : String(localized: "tranche")
    case .cheese:
        if foodNameMatches(foodName, "part")
            || ["camembert", "brie", "comte", "roquefort", "reblochon",
                "morbier", "cantal", "beaufort", "raclette"].contains(where: {
                foodNameMatches(foodName, $0)
            }) {
            return qty > 1 ? String(localized: "parts") : String(localized: "part")
        }
        return qty > 1 ? String(localized: "tranches") : String(localized: "tranche")
    case .meat, .fish:
        return qty > 1 ? String(localized: "pièces") : String(localized: "pièce")
    case .egg:
        return qty > 1 ? String(localized: "œufs") : String(localized: "œuf")
    case .iceCream:
        return qty > 1 ? String(localized: "boules") : String(localized: "boule")
    case .dessert, .dairy:
        return qty > 1 ? String(localized: "pots") : String(localized: "pot")
    case .preparedMeal:
        return qty > 1 ? String(localized: "plats") : String(localized: "plat")
    case .chips:
        return qty > 1 ? String(localized: "poignées") : String(localized: "poignée")
    case .biscuit:
        return qty > 1 ? String(localized: "biscuits") : String(localized: "biscuit")
    case .fruit:
        return qty > 1 ? String(localized: "fruits") : String(localized: "fruit")
    case .pastry, .candy, .sandwichBurger:
        return qty > 1 ? String(localized: "pièces") : String(localized: "pièce")
    case .chocolate:
        if foodNameMatches(foodName, "tablette") {
            return qty > 1 ? String(localized: "tablettes") : String(localized: "tablette")
        }
        if foodNameMatches(foodName, "barre") {
            return qty > 1 ? String(localized: "barres") : String(localized: "barre")
        }
        return qty > 1 ? String(localized: "carrés") : String(localized: "carré")
    case .supplement:
        if foodNameMatches(foodName, "barre") {
            return qty > 1 ? String(localized: "barres") : String(localized: "barre")
        }
        return qty > 1 ? String(localized: "doses") : String(localized: "dose")
    default:
        break
    }
    if ["part de tarte", "tarte", "part de gateau", "gateau", "quiche", "pizza", "cake"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? String(localized: "parts") : String(localized: "part")
    }
    if ["chouquette", "pain au chocolat", "chocolatine", "croissant", "pain suisse",
        "chausson aux pommes", "brioche", "madeleine", "financier", "muffin",
        "cookie", "brownie", "beignet", "donut", "eclair", "tartelette",
        "macaron", "canele", "palmier", "gaufre", "crepe", "pancake",
        "bonbon", "dragee", "sucette", "guimauve", "chamallow", "nougat",
        "praline", "barre chocolatee"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? String(localized: "pièces") : String(localized: "pièce")
    }
    if ["pain", "baguette", "tranche de jambon", "tranche de fromage",
        "saucisson", "salami", "mortadelle", "bacon", "pain d'epices"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? String(localized: "tranches") : String(localized: "tranche")
    }
    if foodNameMatches(foodName, "tablette de chocolat") || foodNameMatches(foodName, "chocolat tablette") {
        return qty > 1 ? String(localized: "tablettes") : String(localized: "tablette")
    }
    if foodNameMatches(foodName, "chocolat") { return qty > 1 ? String(localized: "carrés") : String(localized: "carré") }
    if ["soupe", "soup", "veloute", "bouillon"].contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? String(localized: "bols") : String(localized: "bol")
    }
    if ["yaourt", "lait fermente", "yogurt", "yoghurt", "compote"].contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? String(localized: "pots") : String(localized: "pot")
    }
    if foodNameMatches(foodName, "gousse d'ail") { return qty > 1 ? String(localized: "gousses") : String(localized: "gousse") }
    if foodNameMatches(foodName, "biscuit") { return qty > 1 ? String(localized: "biscuits") : String(localized: "biscuit") }
    if isFruit(foodName) { return qty > 1 ? String(localized: "fruits") : String(localized: "fruit") }
    return qty > 1 ? String(localized: "unités") : String(localized: "unité")
}

/// Poids d'une pièce en grammes pour cet aliment (nil si inconnu :
/// l'unité « unité » n'est alors pas proposée).
func unitWeight(for foodName: String, brand: String = "", categories: [String] = []) -> Double? {
    // Une boisson ne se compte pas en pièce (« cidre de pomme » n'est
    // pas une pomme, « jus d'orange » pas une orange) : ml / verre /
    // canette / portion à la place.
    if isDrink(foodName, brand: brand, categories: categories) { return nil }
    let kind = foodCategoryKind(name: foodName, brand: brand, categories: categories)
    // Familles qui ne se comptent jamais en pièce, même si le nom
    // contient un mot comptable (« veau, noix », « fromage orange »,
    // « sauce tomate », « huile d'avocat ») : grammes, cuillère,
    // tasse ou portion selon la famille.
    switch kind {
    case .meat, .fish, .cheese, .sauce, .spread, .oilFat,
         .jamHoneySugar, .grainFlour, .pastaRice, .legume,
         .breakfastCereal, .nutsSeeds, .driedFruit, .chips:
        // Exceptions nommées, pièces comptables par famille :
        // fromage en tranche/part, viande et poisson en pièce
        // nommée (steak, escalope, filet, pavé…), jamais pour un
        // râpé, un haché ou un nom générique sans pièce.
        if kind == .cheese {
            if ["rape", "rapee", "grated", "frais", "blanc"].contains(where: {
                foodNameMatches(foodName, $0)
            }) { return nil }
            if foodNameMatches(foodName, "part")
                || ["camembert", "brie", "comte", "roquefort", "reblochon",
                    "morbier", "cantal", "beaufort", "raclette"].contains(where: {
                    foodNameMatches(foodName, $0)
                }) { return 30 }
            return 20
        }
        if kind == .meat || kind == .fish {
            let pieces: [(String, Double)] = [
                ("steak", 150), ("entrecote", 200), ("escalope", 120),
                ("filet", 150), ("cuisse", 150), ("pilon", 100),
                ("aile", 80), ("cote", 150), ("pave", 125),
                ("darne", 150), ("tranche", 125), ("brochette", 120),
            ]
            for (key, grams) in pieces
            where foodNameMatches(foodName, key) { return grams }
            return nil
        }
        if kind == .chips { return 30 }
        return nil
    default:
        break
    }
    for bad in ["jus", "juice", "confiture", "marmelade", "sirop", "syrup", "nectar", "puree", "chocolat chaud", "hot chocolate",
                "huile", "sauce", "veau", "boeuf", "coquille", "petoncle", "pecten", "ecorce", "farine"] {
        if foodNameMatches(foodName, bad) { return nil }
    }
    if kind == .vegetable {
        // Légumes découpés/râpés/surgelés/en conserve : pas de pièce,
        // même si le nom contient un légume comptable (« carottes
        // râpées » n'est pas 1 carotte).
        for bad in ["surgele", "surgelee", "conserve", "coupe", "coupee",
                    "emince", "emincee", "rape", "rapee", "frozen",
                    "canned", "chopped", "sliced", "grated"] {
            if foodNameMatches(foodName, bad) { return nil }
        }
    }
    // Part de gâteau/tarte/galette annoncée « N parts » : part
    // de 80 g (galette) à 100 g, jamais le biscuit de 15 g que
    // la table donnerait au mot « galette » seul.
    if isSliceablePastry(foodName) {
        return foodNameMatches(foodName, "galette")
            || foodNameMatches(foodName, "frangipane") ? 80 : 100
    }
    for e in unitWeights {
        if e.keys.contains(where: { foodNameMatches(foodName, $0) }) { return e.grams }
    }
    // Poids d'une pièce par famille quand le nom précis est inconnu
    // (produit de marque catégorisé mais au nom fantaisie).
    switch kind {
    case .fruit: return 120
    case .vegetable:
        // Pas de pièce générique pour un légume : seuls les légumes
        // comptables nommés ci-dessus (tomate, carotte, courgette…)
        // se comptent. « 1 unité » de haricot vert ou de brocoli
        // n'a aucun sens (capture 20/12) : grammes, 100 g par défaut.
        return nil
    case .yogurt: return 125
    case .compote: return 100
    case .babyFood: return 200
    case .egg: return 60
    case .bread: return 30
    case .charcuterie: return 15
    case .pastry: return 60
    case .biscuit: return 10
    case .candy: return 5
    case .chocolate:
        if foodNameMatches(foodName, "tablette") { return 100 }
        if foodNameMatches(foodName, "barre") { return 45 }
        return 5
    case .pizza: return 125
    case .sandwichBurger: return 200
    case .soup: return 250
    case .iceCream: return 60
    case .dessert, .dairy: return 100
    case .preparedMeal: return 300
    case .supplement: return 30
    default: return nil
    }
}

// MARK: - Conversions

/// Grammes correspondant à 1 unité de mesure pour cet aliment.
/// Gramme : 1. Millilitre / cuillères / tasse : valeur de table si elle
/// existe, sinon volume × densité. Unité : poids de la pièce (nil si inconnu).
func gramsPerUnit(_ unit: PortionUnit, foodName: String, brand: String = "", categories: [String] = []) -> Double? {
    switch unit {
    case .gramme:
        return 1
    case .millilitre:
        return density(for: foodName, brand: brand, categories: categories)
    case .cuillereCafe:
        if let v = spoonEntry(for: foodName, brand: brand, categories: categories)?.cac { return v }
        return 5 * density(for: foodName, brand: brand, categories: categories)
    case .cuillereSoupe:
        if let v = spoonEntry(for: foodName, brand: brand, categories: categories)?.cas { return v }
        return 15 * density(for: foodName, brand: brand, categories: categories)
    case .tasse:
        if let v = spoonEntry(for: foodName, brand: brand, categories: categories)?.tasse { return v }
        return 240 * density(for: foodName, brand: brand, categories: categories)
    case .verre:
        return 200 * density(for: foodName, brand: brand, categories: categories)
    case .canette:
        return 330 * density(for: foodName, brand: brand, categories: categories)
    case .bouteille:
        // Bouteille usuelle 50 cl ; la portion produit connue
        // (33 cl, 1 l, 1,5 l) reste proposée à côté quand elle existe.
        return 500 * density(for: foodName, brand: brand, categories: categories)
    case .portion:
        // Poids d'une portion inconnu en général : fourni par l'appelant
        // quand la fiche le connaît (produit emballé, fast-food, recette).
        return nil
    case .unite:
        return unitWeight(for: foodName, brand: brand, categories: categories)
    }
}

/// Type de boisson : pilote l'unité par défaut et les unités proposées.
/// Le classement croise trois signaux, du plus fiable au moins fiable :
/// la catégorie produit (Open Food Facts, étiquettes canoniques), la
/// marque quand elle ne fait que des boissons (Monster, Red Bull,
/// Coca-Cola, Perrier… : « Monster Lando Norris » ou « RedBull Orange »
/// ne contiennent aucun mot de boisson, et « Orange » seul donnait
/// « 1 fruit »), puis le nom dans les langues des bases (français,
/// anglais, allemand, espagnol, italien, russe, chinois, japonais).
enum DrinkKind {
    case canned    // canette 33 cl : energy drink, soda, bière, cidre, thé glacé
    case juice     // jus, nectar : 250 ml
    case milk      // lait, boissons végétales, lait aromatisé : 250 ml
    case water     // eau plate/gazeuse/aromatisée : 250 ml
    case hot       // café, thé, tisane, chocolat chaud : 1 tasse
    case wine      // vin, champagne, saké : 125 ml
    case spirits   // spiritueux, liqueurs, apéritifs : 40 ml
    case syrup     // sirop, concentré à diluer : 20 ml
    case smoothie  // smoothie, milkshake, kéfir, yaourt à boire : 250 ml
    case generic   // boisson sans type précis : 250 ml
}

/// Marques qui ne font (pratiquement) que des boissons en canette :
/// energy drinks, sodas, bières, cidres, thés glacés. Cherchées dans
/// le nom ET la marque (« Monster Lando Norris », marque Monster Energy).
private let cannedDrinkBrands = ["monster", "red bull", "redbull", "rockstar",
    "celsius", "celcius", "ciao energy", "reign", "relentless",
    "crazy tiger", "dark dog", "burn energy",
    "coca cola", "coca-cola", "pepsi", "fanta", "sprite", "orangina",
    "schweppes", "canada dry", "dr pepper", "mountain dew", "7up", "7 up",
    "mirinda", "oasis", "fuze tea", "nestea", "lipton ice tea", "arizona",
    "snapple", "capri sun", "capri-sun", "heineken", "kronenbourg", "1664",
    "leffe", "grimbergen", "desperados", "corona extra", "budweiser",
    "guinness", "carlsberg", "stella artois", "hoegaarden", "affligem",
    "pelforth", "fischer", "meteor", "pietra", "skoll", "somersby",
    "strongbow", "magners", "san pellegrino", "sanpellegrino"]

/// Marques boissons cherchées dans le nom ET la marque, par type.
private let drinkBrands: [(DrinkKind, [String])] = [
    (.juice, ["tropicana", "minute maid", "granini", "pampryl", "pressade",
              "sunny delight", "sunnyd", "hi c", "pago"]),
    (.milk, ["alpro", "oatly", "lactel", "candia", "bjorg boisson",
             "provamel", "isola bio", "rude health"]),
    (.water, ["perrier", "badoit", "evian", "volvic", "vittel", "cristaline",
              "hepar", "contrex", "quezac", "salvetat", "rozana", "arvie",
              "mont roucous", "fiji water", "smartwater", "dasani",
              "aquafina", "vichy celestins", "saint yorre", "courmayeur"]),
    (.smoothie, ["innocent", "yfood", "soylent", "ensure", "fresubin",
                 "karma kombucha", "captain kombucha"]),
    (.syrup, ["teisseire", "monin", "moulin de valdonne", "routin"]),
    (.spirits, ["ricard", "pastis 51", "martini", "aperol", "campari",
                "jack daniel", "johnnie walker", "absolut", "smirnoff",
                "bacardi", "havana club", "tanqueray", "bombay sapphire",
                "baileys", "jagermeister", "get 27", "malibu", "cointreau",
                "grand marnier", "chivas", "glenfiddich", "gordon s"]),
    (.wine, ["moet", "veuve clicquot", "nicolas feuillatte", "mumm",
             "laurent perrier", "taittinger", "ruinart"]),
    (.generic, ["gatorade", "powerade", "aquarius", "isostar", "nocco",
                "vitamin well", "holy energy", "holy hydration", "air up",
                "starbucks", "costa coffee", "pret a manger"]),
]

/// Marques ambiguës : seulement si c'est la marque du produit
/// (« Prime » hydratation, pas un steak prime ; « Burn », « Nos »…).
private let drinkBrandsOnly: [(DrinkKind, [String])] = [
    (.canned, ["burn", "nos", "bang", "hell", "battery", "black energy",
               "full throttle", "prime energy", "ciao"]),
    (.generic, ["prime", "huel", "feed", "jimmy joy",
                "innocent", "arizona", "pago", "oasis", "lipton",
                "twinings", "tetley", "kusmi", "yogi tea", "lavazza",
                "illy", "nescafe", "nespresso", "dolce gusto", "tassimo"]),
]

/// Mots de boisson dans le nom, par type, ordre = priorité.
/// « thé » est testé à part avec son accent : normalisé en « the »,
/// il correspondrait à l'article anglais de n'importe quel nom.
/// Les mots chinois/japonais sont cherchés en sous-chaîne (pas
/// d'espaces entre les mots dans ces langues).
private let drinkNameKeywords: [(DrinkKind, [String])] = [
    (.syrup, ["sirop", "syrup", "sirup", "sciroppo", "jarabe", "grenadine",
              "orgeat", "cordial", "concentré à diluer", "concentrate",
              "сироп", "シロップ", "糖浆"]),
    (.spirits, ["whisky", "whiskey", "vodka", "rhum", "rum", "gin",
                "tequila", "liqueur", "aperitif", "apéritif", "pastis",
                "ricard", "eau de vie", "cognac", "armagnac",
                "calvados", "porto", "madere", "vermouth", "digestif",
                "schnaps", "likor", "likör", "grappa", "liquore",
                "aguardiente", "licor", "водка", "виски", "коньяк",
                "ウイスキー", "焼酎", "白酒", "烈酒"]),
    (.wine, ["vin", "wine", "wein", "vino", "champagne", "prosecco",
             "cava", "sake", "saké", "gluhwein", "sekt", "spumante",
             "sangria", "kir", "вино", "шампанское", "ワイン", "日本酒",
             "葡萄酒", "红酒"]),
    (.canned, ["energy drink", "boisson energisante", "boisson énergisante",
               "bebida energetica", "bevanda energetica", "energydrink",
               "soda", "cola", "soft drink", "boisson gazeuse",
               "limonade", "lemonade", "ginger beer", "root beer",
               "cream soda", "tonic", "the glace", "thé glacé",
               "iced tea", "eistee", "te freddo", "té helado",
               "biere", "beer", "bier", "birra", "cerveza", "ale",
               "lager", "stout", "porter", "pilsner", "ipa", "radler",
               "weizenbier", "pils", "helles", "dunkel", "kolsch",
               "altbier", "schwarzbier", "apfelschorle",
               "panache", "monaco", "cidre", "cider", "sidra", "sidro",
               "kombucha", "hard seltzer", "seltzer", "квас", "пиво",
               "ビール", "コーラ", "ソーダ", "啤酒", "可乐", "汽水",
               "энергетик", "エナジードリンク", "能量饮料"]),
    (.juice, ["jus", "juice", "saft", "zumo", "jugo", "succo", "suco",
              "nectar", "nektar", "spremuta", "сок", "ジュース", "果汁",
              "apfelsaft", "orangensaft", "fruchtsaft", "汁"]),
    (.smoothie, ["smoothie", "milkshake", "batido", "frullato", "lassi",
                 "ayran", "kefir", "kéfir", "yaourt a boire",
                 "skyr a boire", "drinking skyr",
                 "yaourt à boire", "drinking yogurt", "protein shake",
                 "meal replacement", "nutrition shake", "bubble tea",
                 "iced coffee", "cafe glace", "café glacé", "cold brew",
                 "frappuccino",
                 "boba", "смузи", "кефир", "スムージー", "奶昔"]),
    (.milk, ["lait", "milk", "milch", "leche", "latte intero",
             "latte fresco", "leite", "boisson vegetale",
             "boisson végétale", "oat drink", "almond drink",
             "soy drink", "coconut drink", "rice drink", "pea milk",
             "hafermilch", "sojamilch", "mandelmilch", "bebida vegetal",
             "bevanda vegetale", "молоко", "牛乳", "ミルク", "牛奶",
             "豆乳", "豆浆"]),
    (.hot, ["cafe", "coffee", "kaffee", "caffe", "espresso", "cappuccino",
            "latte", "americano", "macchiato", "mocha", "chai", "tea",
            "tee", "tisane", "infusion", "decoction", "matcha",
            "chocolat chaud", "hot chocolate", "cacao chaud",
            "кофе", "чай", "какао", "コーヒー", "お茶", "紅茶", "緑茶",
            "咖啡", "奶茶"]),
    (.water, ["eau", "water", "wasser", "agua", "acqua", "mineralwasser",
              "sprudel", "coconut water", "eau de coco", "вода", "水",
              "ミネラルウォーター", "矿泉水", "苏打水", "椰子水"]),
    (.generic, ["boisson", "drink", "beverage", "getrank", "getränk",
                "bebida", "bevanda", "refresco", "gaseosa", "bibita",
                "refrigerante", "sports drink", "boisson isotonique",
                "bebida isotonica", "electrolyte", "hydration drink",
                "horchata", "agua fresca", "tepache",
                "ginger shot", "aloe vera drink", "birch water", "diabolo",
                "spritz", "mojito", "margarita", "pina colada",
                "bloody mary", "cocktail",
                "maple water", "напиток", "газировка", "лимонад",
                "морс", "飲料", "饮料", "スポーツドリンク", "运动饮料",
                "ラムネ", "カルピス", "甘酒"]),
]

/// Catégories produit canoniques (Open Food Facts, « en:… ») par type.
private let drinkCategoryKeywords: [(DrinkKind, [String])] = [
    (.canned, ["energy-drink", "carbonated-drink", "soda", "cola",
               "iced-tea", "beer", "cider", "kombucha", "lemonade"]),
    (.juice, ["fruit-juice", "vegetable-juice", "juice", "nectar"]),
    // Pas de « milk » nu : la catégorie « fermented-milk-products »
    // des yaourts et skyrs contient ce mot et les classait boissons
    // (capture Skyr Danone 19/12 : détail « Pour 100 ml », sucres
    // jugés aux seuils boisson). Le lait se reconnaît au nom
    // (« lait », « milk ») et aux catégories de laits à boire.
    (.milk, ["cow-milks", "flavoured-milks", "chocolate-milks",
             "plant-based-beverages", "milk-beverages",
             "oat-milks", "almond-milks", "soy-milks"]),
    (.water, ["water"]),
    (.hot, ["coffee", "tea", "herbal-tea", "hot-chocolate", "cocoa-drink", "hot-drink"]),
    (.wine, ["wine", "champagne", "sparkling-wine", "sake"]),
    (.spirits, ["spirit", "liqueur", "aperitif", "whisky", "vodka",
                "rum", "gin", "tequila"]),
    (.syrup, ["syrup", "cordial", "concentrate"]),
    (.smoothie, ["smoothie", "milkshake", "kefir", "drinking-yogurt",
                 "protein-shake", "meal-replacement"]),
    (.generic, ["beverage", "drink", "sports-drink", "soft-drink"]),
]

/// Solides et poudres qui contiennent un mot de boisson : jamais
/// classés boisson (« chocolat au lait », « lait concentré »,
/// « café en grains », yaourt à la cuillère, capsules…).
private let drinkExclusions = ["yaourt", "yogurt", "yoghurt", "joghurt",
    "skyr", "petit suisse", "faisselle", "cottage cheese",
    "lait fermente", "fromage blanc", "chocolat au lait", "milk chocolate",
    "lait concentre", "condensed milk", "lait en poudre", "milk powder",
    "powdered milk", "cafe en grains", "cafe en grain", "grains de cafe",
    "coffee beans", "cafe moulu", "sauce", "poulet", "boeuf", "veau",
    "porc", "gateau", "cake", "biscuit", "cookie", "bonbon", "candy",
    "glace", "sorbet", "fromage", "brioche", "crepe", "gaufre", "tarte",
    "pizza", "riz au lait", "semoule au lait", "flan", "tiramisu",
    "ground coffee", "cafe soluble", "instant coffee", "the en poudre",
    "tea powder", "capsule", "dosette", "sachet", "tea bag", "poudre",
    "powder", "tang", "kool aid"]

/// Même test sur mots déjà découpés (le nom n'est normalisé qu'une
/// fois pour les ~450 marques/mots de boisson testés).
private func drinkWordsMatch(_ text: String, _ words: FoodNameWords,
                             _ keyword: String) -> Bool {
    // Chinois / japonais : sous-chaîne, pas de frontières de mot.
    if keyword.unicodeScalars.contains(where: {
        (0x3040...0x30FF).contains($0.value) || (0x4E00...0x9FFF).contains($0.value)
    }) {
        return text.contains(keyword)
    }
    return foodWordsMatch(words, keyword)
}

/// Type de boisson de l'aliment, nil si ce n'est pas une boisson.
/// La marque et la catégorie comptent autant que le nom : c'est ce
/// qui manquait à « Monster Lando Norris » (grammes seuls) et à
/// « RedBull Orange » (1 fruit) dans le build 109.
private let drinkExclusionIndex = KeywordOrderIndex(groups: [drinkExclusions])
private let cannedBrandIndex = KeywordOrderIndex(groups: [cannedDrinkBrands])
private let drinkBrandIndex = KeywordOrderIndex(
    groups: drinkBrands.map { $0.1 })
private let drinkBrandOnlyIndex = KeywordOrderIndex(
    groups: drinkBrandsOnly.map { $0.1 })
private let drinkNameIndex = KeywordOrderIndex(
    groups: drinkNameKeywords.map { $0.1 })

private let drinkKindLock = NSLock()
private var drinkKindCache: [String: DrinkKind?] = [:]

func drinkKind(for foodName: String, brand: String = "",
               categories: [String] = []) -> DrinkKind? {
    let cacheKey = foodName + "\u{1}" + brand + "\u{1}"
        + categories.joined(separator: "\u{2}")
    drinkKindLock.lock()
    if let hit = drinkKindCache[cacheKey] {
        drinkKindLock.unlock(); return hit
    }
    drinkKindLock.unlock()
    let result = drinkKindUncached(for: foodName, brand: brand,
                                   categories: categories)
    drinkKindLock.lock()
    if drinkKindCache.count > 20000 { drinkKindCache.removeAll() }
    drinkKindCache[cacheKey] = result
    drinkKindLock.unlock()
    return result
}

private func drinkKindUncached(for foodName: String, brand: String = "",
                               categories: [String] = []) -> DrinkKind? {
    let name = foodName
    let combined = brand.isEmpty ? name : name + " " + brand
    let combinedWords = FoodNameWords(combined)
    let nameWords = brand.isEmpty ? combinedWords : FoodNameWords(name)
    let brandWords = FoodNameWords(brand)
    // Boissons qui contiennent un mot d'exclusion mais se boivent.
    let drinkableExceptions = ["yaourt a boire", "yaourt à boire",
        "skyr a boire", "skyr à boire", "drinking skyr",
        "drinking yogurt", "chocolat chaud", "hot chocolate",
        "lait chocolate", "chocolate milk", "protein shake",
        "the glace", "thé glacé", "cafe glace", "café glacé",
        "lait fermente a boire", "lait fermenté à boire"]
    let isException = drinkableExceptions.contains {
        drinkWordsMatch(combined, combinedWords, $0)
    }
    if !isException {
        if drinkExclusionIndex.firstMatchingOrder(
            words: combinedWords, rawText: combined) != nil {
            return nil
        }
        if (foodNameMatches(name, "chocolat") || foodNameMatches(name, "chocolate"))
            && !foodNameMatches(name, "chocolat chaud")
            && !foodNameMatches(name, "hot chocolate") {
            return nil
        }
    }
    // Céréales du petit déjeuner nommées comme telles (flocons
    // d'avoine, muesli, granola…) : solides en grammes, jamais une
    // boisson, même marque boisson (Alpro, Innocent…), catégorie
    // « plant-based foods and beverages » (capture Bjorg 20/12 :
    // détail « Pour 100 ml ») ou qualifiant « au lait ». Seules les
    // formes qui se boivent échappent : « boisson aux céréales »,
    // « céréales à boire », « lait aux céréales » (mot de boisson
    // en tête ou forme buvable explicite). « Lait d'avoine » n'est
    // pas dans cette famille (grainFlour) et reste une boisson.
    if let order = inferredCategoryIndex.firstMatchingOrder(
        words: nameWords, rawText: name),
       inferredCategoryKeywords[order].0 == .breakfastCereal {
        let drinkableForms = ["boisson", "drink", "beverage", "jus",
                              "juice", "smoothie", "shake", "milkshake",
                              "a boire", "à boire"]
        let drinkHeads: Set<String> = ["lait", "milk", "boisson",
                                       "drink", "jus", "juice",
                                       "smoothie", "shake"]
        let head = nameWords.words.first ?? ""
        if !drinkHeads.contains(head),
           !drinkableForms.contains(where: {
               drinkWordsMatch(name, nameWords, $0)
           }) {
            return nil
        }
    }
    // 1. Marques boissons (nom + marque), puis marques ambiguës
    //    seulement dans le champ marque.
    if cannedBrandIndex.firstMatchingOrder(
        words: combinedWords, rawText: combined) != nil {
        return .canned
    }
    if let order = drinkBrandIndex.firstMatchingOrder(
        words: combinedWords, rawText: combined) {
        return drinkBrands[order].0
    }
    if !brand.isEmpty {
        if let order = drinkBrandOnlyIndex.firstMatchingOrder(
            words: brandWords, rawText: brand) {
            let kind = drinkBrandsOnly[order].0
            // Marques de café/thé en poudre ou capsules : les valeurs
            // sont celles du produit sec, grammes sauf nom de boisson.
            let powderBrand = ["nescafe", "nespresso", "dolce gusto",
                "tassimo", "lavazza", "illy"].contains(where: {
                    drinkWordsMatch(brand, brandWords, $0)
                })
            if !powderBrand { return kind }
        }
    }
    // Fruit ou légume entier au nom simple (« Framboises »,
    // « Pommes ») : jamais une boisson, même si une catégorie
    // produit erronée dit beverage (capture 18/12 : framboises
    // en 250 ml). Les marques boissons ci-dessus ont déjà gagné
    // (« RedBull Orange » reste une boisson), et un nom qui
    // commence par un mot de boisson (« Jus de pomme »,
    // « Smoothie framboise ») n'est pas un nom simple.
    if let head = nameWords.words.first {
        let plainHeads = Set(inferredCategoryKeywords
            .filter { $0.0 == .fruit || $0.0 == .vegetable }
            .flatMap { $0.1 }
            .compactMap { keywordWords($0).first })
        let qualifiers: Set<String> = ["cru", "crue", "crus", "crues",
            "frais", "fraiche", "surgele", "surgelee", "surgeles",
            "surgelees", "bio", "entier", "entiere", "chair", "peau",
            "sans", "avec", "noyau", "denoyaute", "denoyautee",
            "frozen", "fresh", "raw", "whole"]
        if (plainHeads.contains(head) || plainHeads.contains(head + "s")
                || (head.hasSuffix("s")
                    && plainHeads.contains(String(head.dropLast())))),
           nameWords.words.dropFirst().allSatisfy({
               qualifiers.contains($0) || plainHeads.contains($0)
           }) {
            return nil
        }
    }
    // Aliment solide nommé comme tel (pâtes, riz, légume, viande…)
    // sans mot de boisson dans le nom : jamais une boisson, même si
    // une catégorie produit erronée dit beverage/drink (capture
    // Macaroni Bio 20/12 : 250 ml, « Pour 100 ml »). Les marques
    // boissons ci-dessus ont déjà gagné, et « jus de pomme » garde
    // son mot de boisson. Famille lue dans l'index des noms
    // directement : inferredFoodCategoryKind rappelle drinkKind.
    let solidFamilies: Set<FoodCategoryKind> = [
        .pastaRice, .legume, .vegetable, .grainFlour, .fruit,
        .bread, .meat, .fish, .cheese, .charcuterie, .egg,
        .biscuit, .pastry, .candy, .chocolate, .chips,
        .nutsSeeds, .driedFruit, .breakfastCereal, .pizza,
        .sandwichBurger, .preparedMeal]
    let noDrinkWord = drinkNameIndex.firstMatchingOrder(
        words: nameWords, rawText: name) == nil
        && !name.lowercased().contains("thé")
    if noDrinkWord {
        if let order = inferredCategoryIndex.firstMatchingOrder(
            words: nameWords, rawText: name),
           solidFamilies.contains(inferredCategoryKeywords[order].0) {
            return nil
        }
        // Nom fantaisie mais catégorie produit solide (« Nature »
        // catégorisé breakfast-cereals + plant-based-foods-and-
        // beverages) : la catégorie solide prime sur le mot
        // « beverage » de la catégorie parapluie.
        if let fromCats = foodCategoryKind(fromCategories: categories),
           solidFamilies.contains(fromCats) {
            return nil
        }
    }
    // 2. Catégorie produit canonique, sauf préparations/poudres.
    let cats = categories.map { $0.lowercased() }
    let preparation = cats.contains {
        $0.contains("beverage-preparation") || $0.contains("instant")
            || $0.contains("powder") || $0.contains("capsule")
            || $0.contains("coffee-bean") || $0.contains("ground-coffee")
    }
    if !preparation {
        // Frontières de mot : « en:chocolate-bars » contient « cola »
        // en sous-chaîne et ne doit pas devenir une boisson en canette.
        // Catégories parapluie ignorées : « plant-based-foods-and-
        // beverages » coiffe tous les solides végétaux (flocons
        // d'avoine Bjorg, tofu, lentilles…) et son mot « beverage »
        // les classait boissons. Une vraie boisson végétale garde
        // ses catégories propres (plant-based-beverages, oat-milks).
        let drinkCats = categories.filter { c in
            let l = c.lowercased()
            return !l.contains("plant-based-foods-and-beverages")
                && !l.contains("foods-and-beverages")
                && !l.contains("aliments-et-boissons")
        }
        let grams = categoryNGrams(drinkCats)
        for (kind, keys) in drinkCategoryKeywords
        where keys.contains(where: {
            grams.contains(normalizedCategoryKeyword($0))
        }) {
            return kind
        }
    }
    // 3. Nom, toutes langues des bases. « thé » avec accent à part.
    if name.lowercased().contains("thé") {
        if foodNameMatches(name, "glace") || foodNameMatches(name, "glacé") {
            return .canned
        }
        return .hot
    }
    if let order = drinkNameIndex.firstMatchingOrder(
        words: nameWords, rawText: name) {
        return drinkNameKeywords[order].0
    }
    return nil
}

/// Vrai si l'aliment se boit ou se verse (ml / verre / canette logiques).
func isDrink(_ foodName: String, brand: String = "",
             categories: [String] = []) -> Bool {
    drinkKind(for: foodName, brand: brand, categories: categories) != nil
}

/// Vrai si la boisson se vend couramment en canette de 33 cl.
func isCannedDrink(_ foodName: String, brand: String = "",
                   categories: [String] = []) -> Bool {
    drinkKind(for: foodName, brand: brand, categories: categories) == .canned
}

/// Quantité par défaut d'une boisson sans portion produit connue :
/// 1 canette (energy drink, soda, bière…), 1 tasse (café, thé),
/// 125 ml (vin), 40 ml (spiritueux), 20 ml (sirop), sinon 250 ml.
/// Nil si ce n'est pas une boisson.
func drinkDefault(for foodName: String, brand: String = "",
                  categories: [String] = []) -> (qty: Double, unit: PortionUnit)? {
    switch drinkKind(for: foodName, brand: brand, categories: categories) {
    case .canned: return (1, .canette)
    case .hot: return (1, .tasse)
    case .wine: return (125, .millilitre)
    case .spirits: return (40, .millilitre)
    case .syrup: return (20, .millilitre)
    case .juice, .milk, .water, .smoothie, .generic: return (250, .millilitre)
    case nil: return nil
    }
}

/// Portion produit plausible pour une boisson. Capture Ricard
/// 18/12 : fiche à portion 4 g / 0 kcal affichée telle quelle,
/// alors qu'une dose de spiritueux fait 40 ml (~106 kcal).
/// Une portion de référence d'étiquette (100 g/ml) n'est pas
/// une dose, une bouteille entière n'est pas une portion de
/// spiritueux, et aucun verre ne fait 4 g : dans ces cas la
/// portion fiche est ignorée et le défaut du type s'applique
/// (dose 40 ml, verre de vin 125 ml, canette 33 cl…).
func plausibleDrinkPortionGrams(_ grams: Double, foodName: String,
                                brand: String = "",
                                categories: [String] = []) -> Bool {
    guard grams > 0, grams <= 1000 else { return false }
    switch drinkKind(for: foodName, brand: brand, categories: categories) {
    case .spirits:
        return grams >= 15 && grams <= 150 && abs(grams - 100) >= 0.5
    case .wine:
        return grams >= 50 && grams <= 400 && abs(grams - 100) >= 0.5
    case .canned:
        return grams >= 50 && abs(grams - 100) >= 0.5
    case .juice, .milk, .water, .smoothie, .generic:
        return grams >= 30
    case .hot:
        return grams >= 15
    case .syrup:
        return grams >= 5
    case nil:
        return true
    }
}

/// Portion produit plausible pour la famille, hors boissons
/// (jugées par plausibleDrinkPortionGrams). Capture Sriracha
/// 31/12 : les fiches en ligne donnent souvent « 100 ml »,
/// référence d'étiquette, convertie en 105 g par la densité
/// sauce et affichée « 1 portion (105 g) : 138 kcal » cochée
/// vérifiée, alors qu'une sauce piquante se sert à la cuillère.
/// Même piège que la canette de 100 ml, côté condiments :
/// sauces, tartinables, huiles/beurres et confitures/miels
/// n'acceptent qu'une portion bornée de cuillère (mayo 25 g,
/// sriracha mayo 15-25 g, pesto ~30-47 g, houmous ~50 g) ;
/// au-delà, la portion fiche est ignorée et le défaut famille
/// s'applique (1 c. à soupe = 15 g, grammes toujours dispo).
/// Les autres familles gardent leur portion produit.
func plausibleFoodPortionGrams(_ grams: Double, foodName: String,
                               brand: String = "",
                               categories: [String] = []) -> Bool {
    guard grams > 0, grams <= 1000 else { return false }
    if drinkKind(for: foodName, brand: brand,
                 categories: categories) != nil {
        return plausibleDrinkPortionGrams(grams, foodName: foodName,
                                          brand: brand,
                                          categories: categories)
    }
    // Pâtisserie en part : une portion de 15 g (biscuit) ou le
    // gâteau entier (480 g) ne sont pas une part ; rejetée, le
    // défaut part 80-100 g s'applique. Biscuit : la référence
    // d'étiquette 100 g n'est pas un biscuit (vrai biscuit
    // 8-40 g, cookie compris). Pâtisserie : pièce ou part
    // 10-250 g, un gâteau entier en portion est rejeté.
    if isSliceablePastry(foodName) {
        return grams >= 40 && grams <= 200
    }
    switch foodCategoryKind(name: foodName, brand: brand,
                            categories: categories) {
    case .biscuit:
        return grams >= 3 && grams <= 60
    case .pastry:
        return grams >= 10 && grams <= 250
    case .sauce:
        return grams >= 3 && grams <= 50
    case .spread:
        return grams >= 5 && grams <= 60
    case .oilFat:
        return grams >= 3 && grams <= 40
    case .jamHoneySugar:
        return grams >= 3 && grams <= 40
    default:
        return true
    }
}

/// Portion produit Open Food Facts convertie en grammes. Les fiches
/// boissons donnent souvent la portion en ml (« 250 ml » pour une
/// Ciao Energy, « 355 ml » pour une Celsius) : l'ignorer retombait
/// sur la canette générique de 33 cl, fausse dans les deux cas.
/// Volume × densité pour ml/cl/l, poids direct pour g/kg.
/// Une portion de 100 ml sur une boisson en canette est la référence
/// d'étiquette, pas la canette : ignorée, le défaut canette s'applique.
func offServingPortionGrams(quantity: Double?, unit: String,
                            foodName: String, brand: String = "",
                            categories: [String] = []) -> Double? {
    guard let quantity, quantity.isFinite, quantity > 0 else { return nil }
    let u = unit.lowercased().trimmingCharacters(in: .whitespaces)
    let grams: Double
    switch u {
    case "", "g", "gramme", "grammes", "gram", "grams":
        grams = quantity
    case "kg":
        grams = quantity * 1000
    case "ml", "millilitre", "millilitres", "milliliter", "milliliters":
        grams = quantity * density(for: foodName, brand: brand, categories: categories)
    case "cl", "centilitre", "centilitres":
        grams = quantity * 10 * density(for: foodName, brand: brand, categories: categories)
    case "l", "litre", "litres", "liter", "liters":
        grams = quantity * 1000 * density(for: foodName, brand: brand, categories: categories)
    case "fl oz", "floz", "fluid ounce", "fluid ounces":
        grams = quantity * 29.5735 * density(for: foodName, brand: brand, categories: categories)
    default:
        return nil
    }
    guard grams > 0, grams <= 1000 else { return nil }
    // Portion en ml sur un solide (framboises « 250 ml ») : la
    // fiche produit se trompe d'unité, on ignore la portion et
    // les unités de la famille prennent le relais (fruit,
    // pièce, grammes). Boissons, soupes, sauces et huiles
    // gardent leur portion volumique convertie.
    if ["ml", "millilitre", "millilitres", "milliliter", "milliliters",
        "cl", "centilitre", "centilitres", "l", "litre", "litres",
        "liter", "liters", "fl oz", "floz", "fluid ounce",
        "fluid ounces"].contains(u),
       drinkKind(for: foodName, brand: brand, categories: categories) == nil {
        switch foodCategoryKind(name: foodName, brand: brand,
                                categories: categories) {
        case .fruit, .vegetable, .meat, .fish, .cheese, .charcuterie,
             .egg, .bread, .pastry, .biscuit, .candy, .chocolate,
             .chips, .nutsSeeds, .driedFruit, .pizza, .sandwichBurger,
             .preparedMeal, .yogurt, .compote, .dessert, .dairy,
             .iceCream, .babyFood, .pastaRice, .legume, .grainFlour,
             .breakfastCereal, .spread, .jamHoneySugar, .supplement:
            // Pâtes/riz/semoule/légumineuses secs en « 250 ml »
            // (capture Macaroni Bio 20/12) : même erreur d'unité,
            // portion ignorée, grammes de la famille ensuite.
            return nil
        default:
            break
        }
    }
    if !plausibleFoodPortionGrams(grams, foodName: foodName,
                                 brand: brand, categories: categories) {
        return nil
    }
    return grams
}

/// Vrai si l'aliment se sert à la cuillère (poudre, pâte, sauce,
/// liquide gras, yaourt, compote, soupe, féculent…), d'après sa
/// famille autant que son nom.
func isSpoonable(_ foodName: String, brand: String = "",
                 categories: [String] = []) -> Bool {
    switch foodCategoryKind(name: foodName, brand: brand, categories: categories) {
    case .sauce, .spread, .oilFat, .jamHoneySugar, .grainFlour, .yogurt,
         .compote, .soup, .breakfastCereal, .pastaRice, .legume,
         .nutsSeeds, .driedFruit, .dairy, .dessert, .babyFood,
         .supplement:
        return true
    case .cheese:
        return foodNameMatches(foodName, "rape")
            || foodNameMatches(foodName, "grated")
            || foodNameMatches(foodName, "frais")
    default:
        break
    }
    return ["huile", "oil", "beurre", "butter", "sucre", "sugar", "farine",
     "flour", "miel", "honey", "confiture", "jam", "marmalade",
     "cacao", "cocoa", "creme", "cream", "fromage blanc", "yaourt",
     "yogurt", "yoghurt", "sauce", "mayonnaise", "ketchup", "moutarde",
     "mustard", "pate a tartiner", "spread", "sel", "salt", "levure",
     "vinaigre", "vinegar", "compote", "puree", "soupe", "soup",
     "bouillon", "broth", "cereales", "cereal", "flocons", "oats",
     "riz", "rice", "semoule", "semolina", "quinoa", "lentilles",
     "lentils", "pois chiches", "chickpeas", "haricots", "beans"]
        .contains { foodNameMatches(foodName, $0) }
        || spoonEntry(for: foodName, brand: brand, categories: categories) != nil
}

/// Vrai si la tasse est une mesure logique (féculents, légumineuses,
/// céréales, noix, petits fruits, soupe, yaourt en vrac).
func isCupFood(_ foodName: String, brand: String = "",
               categories: [String] = []) -> Bool {
    switch foodCategoryKind(name: foodName, brand: brand, categories: categories) {
    case .pastaRice, .legume, .breakfastCereal, .nutsSeeds, .driedFruit,
         .soup, .yogurt, .grainFlour:
        return true
    default:
        break
    }
    return ["riz", "rice", "pates", "pasta", "spaghetti", "penne", "coquillettes",
     "fusilli", "macaroni", "nouilles", "noodles", "cereales", "cereal",
     "flocons", "oats", "quinoa", "semoule", "semolina", "lentilles",
     "lentils", "pois chiches", "chickpeas", "haricots", "beans",
     "myrtille", "blueberry", "blueberries", "framboise", "raspberry",
     "raspberries", "mure", "blackberry", "blackberries", "cerise",
     "cherry", "cherries", "fraise", "strawberry", "strawberries"]
        .contains { foodNameMatches(foodName, $0) }
}

/// Unités logiques proposées pour cet aliment, façon Yazio : l'unité
/// naturelle d'abord (fruit, tranche, pot, bol, verre, cuillère,
/// tasse, portion quand son poids est connu), grammes toujours
/// disponibles. Les unités suivent la catégorie d'article : fruit
/// et légume en fruit/pièce et grammes, boisson en ml/verre/
/// canette/bouteille, yaourt en pot, pain et charcuterie en
/// tranche, fromage en tranche/part, viande et poisson en pièce
/// nommée, sauce et tartinable à la cuillère. On ne propose ni ml
/// pour un fruit, ni cuillère pour un œuf.
func availableUnits(for foodName: String, portionGrams: Double? = nil,
                    brand: String = "", categories: [String] = []) -> [PortionUnit] {
    var units: [PortionUnit] = []
    func add(_ u: PortionUnit) { if !units.contains(u) { units.append(u) } }
    let kind = drinkKind(for: foodName, brand: brand, categories: categories)
    if kind == nil, unitWeight(for: foodName, brand: brand, categories: categories) != nil {
        add(.unite)
    }
    if let portionGrams,
       plausibleFoodPortionGrams(portionGrams, foodName: foodName,
                                 brand: brand, categories: categories) {
        add(.portion)
    }
    switch kind {
    case .canned:
        // Energy drink, soda, bière… : canette d'abord, ml et verre ensuite.
        // Portion produit connue (Ciao Energy 250 g, Celsius 355 g) :
        // c'est la vraie canette, l'unité générique de 33 cl ferait doublon faux.
        if portionGrams == nil { add(.canette) }
        add(.millilitre); add(.verre); add(.bouteille)
    case .syrup:
        // Un sirop se mesure en ml ou à la cuillère, pas au verre.
        add(.millilitre); add(.cuillereSoupe); add(.cuillereCafe)
    case .hot:
        add(.tasse); add(.millilitre)
    case .juice, .milk:
        add(.millilitre); add(.verre); add(.bouteille); add(.tasse)
        if kind == .milk { add(.cuillereSoupe); add(.cuillereCafe) }
    case .water, .smoothie, .generic:
        add(.millilitre); add(.verre); add(.bouteille)
    case .wine, .spirits:
        // Un verre générique vaudrait 200 ml : ml seulement.
        add(.millilitre)
    case nil:
        let family = foodCategoryKind(name: foodName, brand: brand,
                                      categories: categories)
        switch family {
        case .soup:
            add(.millilitre); add(.tasse)
            add(.cuillereSoupe); add(.cuillereCafe)
        case .yogurt, .compote, .dairy, .dessert, .babyFood:
            add(.cuillereSoupe); add(.cuillereCafe)
        case .sauce, .oilFat:
            add(.cuillereSoupe); add(.cuillereCafe); add(.millilitre)
        case .spread:
            // Pâte à tartiner : cuillère, pas de ml.
            add(.cuillereSoupe); add(.cuillereCafe)
        case .jamHoneySugar, .supplement:
            add(.cuillereCafe); add(.cuillereSoupe)
        case .grainFlour:
            add(.cuillereSoupe); add(.cuillereCafe); add(.tasse)
        case .iceCream:
            add(.cuillereSoupe)
        case .fruit, .vegetable, .meat, .fish, .charcuterie, .bread,
             .pastry, .biscuit, .candy, .chocolate, .chips, .egg,
             .pizza, .sandwichBurger, .preparedMeal:
            // Pièce de la famille (fruit, tranche, part, pièce,
            // poignée, plat…) déjà ajoutée via unitWeight quand
            // elle existe ; grammes toujours. Jamais de ml, de
            // verre ou de cuillère pour un solide comptable.
            // Petits fruits et légumes en tasse/cuillère en plus.
            if isCupFood(foodName, brand: brand, categories: categories) {
                add(.tasse); add(.cuillereSoupe)
            }
        case .pastaRice, .legume, .breakfastCereal, .nutsSeeds, .driedFruit:
            add(.tasse); add(.cuillereSoupe); add(.cuillereCafe)
        case .cheese:
            if isSpoonable(foodName, brand: brand, categories: categories) {
                add(.cuillereSoupe); add(.cuillereCafe)
            }
        default:
            if isSpoonable(foodName, brand: brand, categories: categories)
                || isCupFood(foodName, brand: brand, categories: categories) {
                if isCupFood(foodName, brand: brand, categories: categories) {
                    add(.tasse)
                }
                add(.cuillereSoupe); add(.cuillereCafe)
                if ["huile", "oil", "lait", "milk", "creme", "cream", "vinaigre",
                    "vinegar", "sauce", "soupe", "soup", "bouillon", "broth"]
                    .contains(where: { foodNameMatches(foodName, $0) }) {
                    add(.millilitre)
                }
            }
        }
    }
    // Sinon (viande, poisson, fromage, plat préparé, aliment inconnu) :
    // grammes, plus la portion si son poids est connu. Jamais de
    // cuillère ou de tasse absurdes pour un aliment solide.
    add(.gramme)
    return units
}

/// Quantité par défaut d'un aliment, toutes familles : portion
/// produit connue, pièce comptable (fruit, pot, tranche, biscuit,
/// bol…), boisson (canette, 250 ml, tasse…), cuillère pour les
/// sauces/huiles/tartinables, grammes usuels pour les féculents,
/// noix et céréales, sinon 100 g. Utilisée par l'ajout rapide, le
/// sous-titre des résultats et le sélecteur de quantité.
func foodDefaultPortion(name: String, brand: String = "",
                        categories: [String] = [],
                        portionGrams: Double? = nil)
    -> (qty: Double, unit: PortionUnit, grams: Double) {
    if let g = portionGrams, g > 0,
       plausibleFoodPortionGrams(g, foodName: name, brand: brand,
                                 categories: categories) {
        return (1, .portion, g)
    }
    if let w = unitWeight(for: name, brand: brand, categories: categories) {
        return (1, .unite, w)
    }
    if let d = drinkDefault(for: name, brand: brand, categories: categories),
       let g = gramsPerUnit(d.unit, foodName: name, brand: brand,
                            categories: categories) {
        return (d.qty, d.unit, d.qty * g)
    }
    switch foodCategoryKind(name: name, brand: brand, categories: categories) {
    case .sauce, .spread, .oilFat:
        let g = gramsPerUnit(.cuillereSoupe, foodName: name, brand: brand,
                             categories: categories) ?? 15
        return (1, .cuillereSoupe, g)
    case .jamHoneySugar, .grainFlour, .supplement:
        let g = gramsPerUnit(.cuillereCafe, foodName: name, brand: brand,
                             categories: categories) ?? 5
        return (1, .cuillereCafe, g)
    case .pastaRice:
        return (100, .gramme, 100)
    case .legume:
        return (150, .gramme, 150)
    case .breakfastCereal:
        return (40, .gramme, 40)
    case .nutsSeeds, .driedFruit, .chips:
        return (30, .gramme, 30)
    case .meat, .fish:
        return (125, .gramme, 125)
    case .cheese, .charcuterie:
        return (30, .gramme, 30)
    default:
        return (100, .gramme, 100)
    }
}

/// Libellé d'une unité pour cet aliment et cette quantité
/// (« fruit/fruits », « tranche », « verres », « portions », « g »…).
func unitDisplayLabel(_ unit: PortionUnit, foodName: String, qty: Double = 1,
                      brand: String = "", categories: [String] = []) -> String {
    switch unit {
    case .unite:
        return pieceLabel(for: foodName, qty: qty, brand: brand,
                          categories: categories)
    case .tasse: return qty > 1 ? String(localized: "tasses") : String(localized: "tasse")
    case .verre: return qty > 1 ? String(localized: "verres") : String(localized: "verre")
    case .canette: return qty > 1 ? String(localized: "canettes") : String(localized: "canette")
    case .bouteille: return qty > 1 ? String(localized: "bouteilles") : String(localized: "bouteille")
    case .portion: return qty > 1 ? String(localized: "portions") : String(localized: "portion")
    default: return unit.label
    }
}

// MARK: - Formatage

/// Quantité affichée à la française, zéros superflus enlevés
/// (« 2,5 », « 0,25 », « 100 »).
func formatQty(_ q: Double) -> String {
    Units.decimal(q.isFinite ? min(max(q, 0), 100000) : 0, digits: 2)
}

/// Détail de la portion affichée et enregistrée, ex. « 2 c. à soupe (27 g) »,
/// « 1 unité (60 g) », « 100 g ». En oz, l'once s'ajoute sans jamais
/// retirer les grammes (règle produit : grammes toujours visibles).
func portionDetail(qty: Double, unit: PortionUnit, foodName: String,
                   portionGrams: Double? = nil, customLabel: String? = nil,
                   brand: String = "", categories: [String] = []) -> String {
    let q = formatQty(qty)
    if unit == .gramme {
        return Units.portion == "oz"
            ? "\(Units.portionText(qty)) (\(q) g)" : "\(q) g"
    }
    if unit == .millilitre {
        return Units.portion == "oz"
            ? "\(Units.volumeText(qty)) (\(q) ml)" : "\(q) ml"
    }
    let label = customLabel ?? unitDisplayLabel(unit, foodName: foodName, qty: qty, brand: brand, categories: categories)
    let g = unit == .portion ? portionGrams : gramsPerUnit(unit, foodName: foodName, brand: brand, categories: categories)
    guard let g else { return "\(q) \(label)" }
    let grams = qty * g
    let gramsText = "\(Int(min(max(grams, 0), 100000).rounded())) g"
    return Units.portion == "oz"
        ? "\(q) \(label) (\(Units.portionText(grams)) · \(gramsText))"
        : "\(q) \(label) (\(gramsText))"
}


















