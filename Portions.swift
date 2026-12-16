import Foundation

/// Unités de portion proposées quand on ajoute un aliment, façon Yazio :
/// grammes, millilitres, cuillère à café, cuillère à soupe, tasse ou unité.
/// Les macros sont toujours calculées depuis les grammes
/// (quantité × grammes par unité, valeurs pour 100 g de la base).

enum PortionUnit: String, CaseIterable, Identifiable {
    case gramme, millilitre, cuillereCafe, cuillereSoupe, tasse, verre, canette, portion, unite
    var id: String { rawValue }

    /// Libellé affiché dans le sélecteur et dans le détail de la portion.
    var label: String {
        switch self {
        case .gramme: return "g"
        case .millilitre: return "ml"
        case .cuillereCafe: return "c. à café"
        case .cuillereSoupe: return "c. à soupe"
        case .tasse: return "tasse"
        case .verre: return "verre"
        case .canette: return "canette"
        case .portion: return "portion"
        case .unite: return "unité"
        }
    }

    /// Volume en ml pour les unités volumiques (nil pour le gramme et l'unité).
    var ml: Double? {
        switch self {
        case .millilitre: return 1
        case .cuillereCafe: return 5
        case .cuillereSoupe: return 15
        case .tasse: return 240
        case .verre: return 200
        case .canette: return 330
        case .gramme, .portion, .unite: return nil
        }
    }

    /// Pas du stepper pour cette unité.
    var step: Double {
        switch self {
        case .gramme, .millilitre: return 10
        case .cuillereCafe, .cuillereSoupe: return 0.5
        case .tasse, .verre, .portion, .canette: return 0.25
        case .unite: return 1
        }
    }

    /// Plage raisonnable du stepper pour cette unité.
    var range: ClosedRange<Double> {
        switch self {
        case .gramme, .millilitre: return 1...2000
        case .cuillereCafe: return 0.1...50
        case .cuillereSoupe: return 0.1...30
        case .tasse, .verre: return 0.01...8
        case .canette: return 0.25...10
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

/// Vrai si le mot ou l'expression `keyword` apparaît dans le nom
/// (mot entier, pluriel simple accepté : « oeuf » correspond à « oeufs »,
/// « pomme de terre » à « pommes de terre »).
func foodNameMatches(_ name: String, _ keyword: String) -> Bool {
    let n = normalizeFoodName(name)
    let k = normalizeFoodName(keyword).trimmingCharacters(in: .whitespaces)
    guard !k.isEmpty else { return false }
    if n.contains(" \(k) ") { return true }
    let words = k.split(separator: " ")
    if words.count > 1 {
        let plural = ([String(words[0]) + "s"] + words.dropFirst().map(String.init)).joined(separator: " ")
        if n.contains(" \(plural) ") { return true }
    } else if n.contains(" \(k)s ") { return true }
    return false
}


// MARK: - Classement « aliment simple d'abord »

/// Score de simplicité d'un nom d'aliment pour une requête (plus bas =
/// plus simple, donc plus haut dans la recherche) : pénalités de
/// préparation (même liste que l'estimateur de recettes, complétée),
/// bonus cru/nature/aliment moyen. Une pénalité ne compte que si le mot
/// est dans le nom et absent de la requête (« tomate cuite » cherchée
/// reste en tête). Tri d'affichage uniquement, données inchangées.
func simpleFoodScore(name: String, query: String) -> Double {
    let n = normalizeFoodName(name)
    let q = normalizeFoodName(query)
    let penalties = ["plantain", "chevre", "brebis", "jument", "sauvage", "pilon",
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
    var score = 0.0
    for w in penalties where n.contains(" \(w) ") && !q.contains(" \(w) ") {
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
/// ou les liaisons diffèrent).
private let searchStopwords: Set<String> = ["de", "du", "des", "la", "le", "les",
    "au", "aux", "a", "d", "l", "en", "et", "ou", "the", "of", "with", "and", "or",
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
    let tokens = searchTokens(query)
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
    if queryTokens == ["chevre"], n.contains(" fromage ") { score -= 4 }
    if queryTokens == ["noix"], n.contains(" cerneau ") { score -= 4 }
    if Set(queryTokens) == ["blanc", "poulet"] || Set(queryTokens) == ["escalope", "poulet"],
       n.contains(" filet ") { score -= 14 }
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
func density(for foodName: String) -> Double {
    if foodNameMatches(foodName, "huile") || foodNameMatches(foodName, "oil") { return 0.92 }
    if foodNameMatches(foodName, "miel") || foodNameMatches(foodName, "honey") { return 1.42 }
    if foodNameMatches(foodName, "sirop") || foodNameMatches(foodName, "syrup") { return 1.3 }
    if foodNameMatches(foodName, "jus") || foodNameMatches(foodName, "juice") { return 1.04 }
    // Confiture : 1,35 g/ml, cohérent avec les 20 g par c. à soupe du tableau.
    if foodNameMatches(foodName, "confiture") { return 1.35 }
    // Cacao en poudre : 0,5 g/ml, cohérent avec les 7 g par c. à soupe du tableau.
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

private func spoonEntry(for foodName: String) -> SpoonEntry? {
    spoonTable.first { e in
        e.keys.contains { foodNameMatches(foodName, $0) }
            && !e.exclude.contains { foodNameMatches(foodName, $0) }
    }
}

// MARK: - Poids d'une pièce (en grammes)

/// Poids d'une pièce pour les aliments qui se comptent
/// (première correspondance gagne, du plus précis au plus général :
/// « oeuf de caille » avant « oeuf »).
private let unitWeights: [(keys: [String], grams: Double)] = [
    // Viennoiseries et pâtisseries (poids usuels d'une pièce, prudents :
    // chouquette ~15 g, croissant ~60 g, pain au chocolat ~70 g)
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
    (["tranche de jambon"], 40),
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
func pieceLabel(for foodName: String, qty: Double = 1) -> String {
    if ["part de tarte", "tarte", "part de gateau", "gateau", "quiche", "pizza", "cake"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? "parts" : "part"
    }
    if ["chouquette", "pain au chocolat", "chocolatine", "croissant", "pain suisse",
        "chausson aux pommes", "brioche", "madeleine", "financier", "muffin",
        "cookie", "brownie", "beignet", "donut", "eclair", "tartelette",
        "macaron", "canele", "palmier", "gaufre", "crepe", "pancake",
        "bonbon", "dragee", "sucette", "guimauve", "chamallow", "nougat",
        "praline", "barre chocolatee"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? "pièces" : "pièce"
    }
    if ["pain", "baguette", "tranche de jambon", "tranche de fromage",
        "saucisson", "salami", "mortadelle", "bacon", "pain d'epices"]
        .contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? "tranches" : "tranche"
    }
    if foodNameMatches(foodName, "tablette de chocolat") || foodNameMatches(foodName, "chocolat tablette") {
        return qty > 1 ? "tablettes" : "tablette"
    }
    if foodNameMatches(foodName, "chocolat") { return qty > 1 ? "carrés" : "carré" }
    if ["soupe", "soup", "veloute", "bouillon"].contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? "bols" : "bol"
    }
    if ["yaourt", "lait fermente", "yogurt", "yoghurt", "compote"].contains(where: { foodNameMatches(foodName, $0) }) {
        return qty > 1 ? "pots" : "pot"
    }
    if foodNameMatches(foodName, "gousse d'ail") { return qty > 1 ? "gousses" : "gousse" }
    if foodNameMatches(foodName, "biscuit") { return qty > 1 ? "biscuits" : "biscuit" }
    if isFruit(foodName) { return qty > 1 ? "fruits" : "fruit" }
    return qty > 1 ? "unités" : "unité"
}

/// Poids d'une pièce en grammes pour cet aliment (nil si inconnu :
/// l'unité « unité » n'est alors pas proposée).
func unitWeight(for foodName: String) -> Double? {
    // Pas de pièce pour les jus, confitures, compotes, sirops…
    for bad in ["jus", "juice", "confiture", "marmelade", "sirop", "syrup", "nectar", "puree", "chocolat chaud", "hot chocolate",
                "huile", "sauce", "veau", "boeuf", "coquille", "petoncle", "pecten", "ecorce", "farine"] {
        if foodNameMatches(foodName, bad) { return nil }
    }
    // Une boisson ne se compte pas en pièce (« cidre de pomme » n'est
    // pas une pomme, « jus d'orange » pas une orange) : ml / verre /
    // canette / portion à la place.
    if isDrink(foodName) { return nil }
    for e in unitWeights {
        if e.keys.contains(where: { foodNameMatches(foodName, $0) }) { return e.grams }
    }
    return nil
}

// MARK: - Conversions

/// Grammes correspondant à 1 unité de mesure pour cet aliment.
/// Gramme : 1. Millilitre / cuillères / tasse : valeur de table si elle
/// existe, sinon volume × densité. Unité : poids de la pièce (nil si inconnu).
func gramsPerUnit(_ unit: PortionUnit, foodName: String) -> Double? {
    switch unit {
    case .gramme:
        return 1
    case .millilitre:
        return density(for: foodName)
    case .cuillereCafe:
        if let v = spoonEntry(for: foodName)?.cac { return v }
        return 5 * density(for: foodName)
    case .cuillereSoupe:
        if let v = spoonEntry(for: foodName)?.cas { return v }
        return 15 * density(for: foodName)
    case .tasse:
        if let v = spoonEntry(for: foodName)?.tasse { return v }
        return 240 * density(for: foodName)
    case .verre:
        return 200 * density(for: foodName)
    case .canette:
        return 330 * density(for: foodName)
    case .portion:
        // Poids d'une portion inconnu en général : fourni par l'appelant
        // quand la fiche le connaît (produit emballé, fast-food, recette).
        return nil
    case .unite:
        return unitWeight(for: foodName)
    }
}

/// Vrai si l'aliment se boit ou se verse (ml / verre / canette logiques).
/// Noms français ET anglais : les fiches en ligne arrivent souvent en
/// anglais (« Energy Drink Sugarfree », « Orange Juice », « Oat Milk »),
/// qui ne doivent pas retomber sur les seuls grammes.
/// « thé » est testé avec son accent : normalisé en « the », il
/// correspondrait à l'article anglais de n'importe quel nom.
func isDrink(_ foodName: String) -> Bool {
    // Solides et poudres qui contiennent un mot de boisson.
    for bad in ["yaourt", "yogurt", "yoghurt", "lait fermente", "fromage blanc",
                "chocolat au lait", "milk chocolate", "lait concentre",
                "condensed milk", "lait en poudre", "milk powder",
                "powdered milk", "cafe en grains", "coffee beans",
                "cafe moulu", "ground coffee", "cafe soluble",
                "instant coffee", "the en poudre", "tea powder"] {
        if foodNameMatches(foodName, bad) { return false }
    }
    if (foodNameMatches(foodName, "chocolat") || foodNameMatches(foodName, "chocolate"))
        && !foodNameMatches(foodName, "chocolat chaud")
        && !foodNameMatches(foodName, "hot chocolate") {
        return false
    }
    if foodName.lowercased().contains("thé") { return true }
    return ["lait", "milk", "jus", "juice", "eau", "water", "soda", "cola",
     "limonade", "lemonade", "biere", "beer", "vin", "wine", "cidre",
     "cider", "champagne", "cafe", "coffee", "espresso", "cappuccino",
     "latte", "americano", "macchiato", "tea", "iced tea", "the glace",
     "smoothie", "milkshake", "boisson", "drink", "beverage", "nectar",
     "sirop", "syrup", "chocolat chaud", "hot chocolate", "kombucha",
     "kefir", "cocktail", "spritz", "mojito", "whisky", "whiskey",
     "vodka", "rhum", "rum", "gin", "tequila", "liqueur", "aperitif",
     "energy drink", "soft drink", "sports drink", "protein shake",
     "sparkling water", "eau petillante", "eau minerale", "mineral water",
     "matcha", "canette"]
        .contains { foodNameMatches(foodName, $0) }
}

/// Vrai si la boisson se vend couramment en canette de 33 cl
/// (soda, energy drink, bière, cidre, limonade, thé glacé, kombucha).
/// Pas le jus (brique), le lait, le vin ni les boissons chaudes.
func isCannedDrink(_ foodName: String) -> Bool {
    ["energy drink", "soda", "cola", "soft drink", "limonade", "lemonade",
     "biere", "beer", "cidre", "cider", "kombucha", "iced tea",
     "the glace", "sparkling water", "eau petillante", "canette"]
        .contains { foodNameMatches(foodName, $0) }
}

/// Quantité par défaut d'une boisson sans portion produit connue :
/// 1 canette pour les boissons en canette, 1 tasse pour café/thé,
/// 125 ml pour vin et champagne, 40 ml pour les alcools forts,
/// 20 ml pour un sirop, sinon 250 ml (jus, lait, soda en bouteille…).
/// Nil si ce n'est pas une boisson.
func drinkDefault(for foodName: String) -> (qty: Double, unit: PortionUnit)? {
    guard isDrink(foodName) else { return nil }
    if isCannedDrink(foodName) { return (1, .canette) }
    if foodNameMatches(foodName, "sirop") || foodNameMatches(foodName, "syrup") {
        return (20, .millilitre)
    }
    if ["whisky", "whiskey", "vodka", "rhum", "rum", "gin", "tequila",
        "liqueur", "aperitif"].contains(where: { foodNameMatches(foodName, $0) }) {
        return (40, .millilitre)
    }
    if ["vin", "wine", "champagne"].contains(where: { foodNameMatches(foodName, $0) }) {
        return (125, .millilitre)
    }
    if ["cafe", "coffee", "espresso", "cappuccino", "latte", "americano",
        "macchiato", "tea", "matcha", "chocolat chaud", "hot chocolate"]
        .contains(where: { foodNameMatches(foodName, $0) })
        || foodName.lowercased().contains("thé") {
        return (1, .tasse)
    }
    return (250, .millilitre)
}

/// Vrai si l'aliment se sert à la cuillère (poudre, pâte, sauce, liquide gras).
func isSpoonable(_ foodName: String) -> Bool {
    ["huile", "oil", "beurre", "butter", "sucre", "sugar", "farine",
     "flour", "miel", "honey", "confiture", "jam", "marmalade",
     "cacao", "cocoa", "creme", "cream", "fromage blanc", "yaourt",
     "yogurt", "yoghurt", "sauce", "mayonnaise", "ketchup", "moutarde",
     "mustard", "pate a tartiner", "spread", "sel", "salt", "levure",
     "vinaigre", "vinegar", "compote", "puree", "soupe", "soup",
     "bouillon", "broth", "cereales", "cereal", "flocons", "oats",
     "riz", "rice", "semoule", "semolina", "quinoa", "lentilles",
     "lentils", "pois chiches", "chickpeas", "haricots", "beans"]
        .contains { foodNameMatches(foodName, $0) }
        || spoonEntry(for: foodName) != nil
}

/// Vrai si la tasse est une mesure logique (féculents secs, petits fruits).
func isCupFood(_ foodName: String) -> Bool {
    ["riz", "rice", "pates", "pasta", "spaghetti", "penne", "coquillettes",
     "fusilli", "macaroni", "nouilles", "noodles", "cereales", "cereal",
     "flocons", "oats", "quinoa", "semoule", "semolina", "lentilles",
     "lentils", "pois chiches", "chickpeas", "haricots", "beans",
     "myrtille", "blueberry", "blueberries", "framboise", "raspberry",
     "raspberries", "mure", "blackberry", "blackberries", "cerise",
     "cherry", "cherries", "fraise", "strawberry", "strawberries"]
        .contains { foodNameMatches(foodName, $0) }
}

/// Unités logiques proposées pour cet aliment, façon Yazio : l'unité
/// naturelle d'abord (fruit, tranche, pot, verre, cuillère, tasse,
/// portion quand son poids est connu), grammes toujours disponibles.
/// On ne propose ni ml pour un fruit, ni cuillère pour un œuf.
func availableUnits(for foodName: String, portionGrams: Double? = nil) -> [PortionUnit] {
    var units: [PortionUnit] = []
    func add(_ u: PortionUnit) { if !units.contains(u) { units.append(u) } }
    let piece = unitWeight(for: foodName) != nil
    if piece { add(.unite) }
    if portionGrams != nil { add(.portion) }
    if isDrink(foodName) {
        if foodNameMatches(foodName, "sirop") || foodNameMatches(foodName, "syrup") {
            // Un sirop se mesure en ml ou à la cuillère, pas au verre.
            add(.millilitre); add(.cuillereSoupe); add(.cuillereCafe)
        } else {
            if isCannedDrink(foodName) { add(.canette) }
            add(.millilitre); add(.verre)
            if ["lait", "milk", "jus", "juice", "cafe", "coffee", "tea",
                "smoothie", "chocolat chaud", "hot chocolate"]
                .contains(where: { foodNameMatches(foodName, $0) })
                || foodName.lowercased().contains("thé") {
                add(.tasse)
            }
            if ["lait", "milk", "creme", "cream"].contains(where: { foodNameMatches(foodName, $0) }) {
                add(.cuillereSoupe); add(.cuillereCafe)
            }
        }
    } else if isSpoonable(foodName) || isCupFood(foodName) {
        if isCupFood(foodName) { add(.tasse) }
        add(.cuillereSoupe); add(.cuillereCafe)
        if ["huile", "oil", "lait", "milk", "creme", "cream", "vinaigre",
            "vinegar", "sauce", "soupe", "soup", "bouillon", "broth"]
            .contains(where: { foodNameMatches(foodName, $0) }) {
            add(.millilitre)
        }
    }
    // Sinon (viande, poisson, fromage, plat préparé, aliment inconnu) :
    // grammes, plus la portion si son poids est connu. Jamais de
    // cuillère ou de tasse absurdes pour un aliment solide.
    add(.gramme)
    return units
}

/// Libellé d'une unité pour cet aliment et cette quantité
/// (« fruit/fruits », « tranche », « verres », « portions », « g »…).
func unitDisplayLabel(_ unit: PortionUnit, foodName: String, qty: Double = 1) -> String {
    switch unit {
    case .unite: return pieceLabel(for: foodName, qty: qty)
    case .tasse: return qty > 1 ? "tasses" : "tasse"
    case .verre: return qty > 1 ? "verres" : "verre"
    case .canette: return qty > 1 ? "canettes" : "canette"
    case .portion: return qty > 1 ? "portions" : "portion"
    default: return unit.label
    }
}

// MARK: - Formatage

/// Quantité affichée à la française, zéros superflus enlevés
/// (« 2,5 », « 0,25 », « 100 »).
func formatQty(_ q: Double) -> String {
    let q = q.isFinite ? min(max(q, 0), 100000) : 0
    if q == q.rounded() { return "\(Int(q))" }
    var s = String(format: "%.2f", q).replacingOccurrences(of: ".", with: ",")
    while s.hasSuffix("0") { s.removeLast() }
    if s.hasSuffix(",") { s.removeLast() }
    return s
}

/// Détail de la portion affichée et enregistrée, ex. « 2 c. à soupe (27 g) »,
/// « 1 unité (60 g) », « 100 g ».
func portionDetail(qty: Double, unit: PortionUnit, foodName: String,
                   portionGrams: Double? = nil, customLabel: String? = nil) -> String {
    let q = formatQty(qty)
    if unit == .gramme { return "\(q) g" }
    let label = customLabel ?? unitDisplayLabel(unit, foodName: foodName, qty: qty)
    let g = unit == .portion ? portionGrams : gramsPerUnit(unit, foodName: foodName)
    guard let g else { return "\(q) \(label)" }
    return "\(q) \(label) (\(Int(min(max(qty * g, 0), 100000).rounded())) g)"
}








// Relance build : file macos-26 sans runner.

