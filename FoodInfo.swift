import SwiftUI

/// Informations produit connues de la fiche (scores, allergènes,
/// additifs, labels) : uniquement ce que la source donne réellement.
/// Un champ absent reste nil et ne s'affiche pas — jamais de score,
/// d'allergène ou de label inventé. Les anciennes entrées sans ce
/// champ se chargent telles quelles.
struct FoodInfo: Codable, Hashable {
    var nutriscore: String? = nil   // « a »…« e »
    var nova: Int? = nil            // 1…4
    var ecoscore: String? = nil     // « a »…« f »
    var allergens: [String]? = nil  // tags canoniques (« en:milk »)
    var traces: [String]? = nil
    var additives: [String]? = nil  // tags (« en:e322 »)
    var labels: [String]? = nil
    var analysis: [String]? = nil   // vegan, huile de palme…

    var isEmpty: Bool {
        nutriscore == nil && nova == nil && ecoscore == nil
            && (allergens ?? []).isEmpty && (traces ?? []).isEmpty
            && (additives ?? []).isEmpty && (labels ?? []).isEmpty
            && (analysis ?? []).isEmpty
    }

    /// Fusion déduplication : la fiche la plus complète gagne, l'autre
    /// complète les champs manquants (même produit, deux fiches).
    func merged(with other: FoodInfo?) -> FoodInfo {
        guard let other else { return self }
        func list(_ a: [String]?, _ b: [String]?) -> [String]? {
            let all = (a ?? []) + (b ?? [])
            var seen = Set<String>()
            let unique = all.filter { seen.insert($0).inserted }
            return unique.isEmpty ? nil : unique
        }
        return FoodInfo(nutriscore: nutriscore ?? other.nutriscore,
                        nova: nova ?? other.nova,
                        ecoscore: ecoscore ?? other.ecoscore,
                        allergens: list(allergens, other.allergens),
                        traces: list(traces, other.traces),
                        additives: list(additives, other.additives),
                        labels: list(labels, other.labels),
                        analysis: list(analysis, other.analysis))
    }
}

/// Niveau d'un nutriment à limiter, seuils « feux tricolores »
/// officiels britanniques (FSA) pour 100 g (solides) ou 100 ml
/// (boissons) : vert faible, orange moyen, rouge élevé. Ce sont des
/// repères de comparaison, pas un avis médical.
enum NutrientLevel {
    case low, moderate, high
    var label: String {
        switch self {
        case .low: return String(localized: "faible")
        case .moderate: return String(localized: "moyen")
        case .high: return String(localized: "élevé")
        }
    }
    var color: Color {
        switch self {
        case .low: return Palette.primary
        case .moderate: return Palette.amber
        case .high: return Palette.coral
        }
    }
}

/// Seuils FSA : (faible ≤, élevé >) pour 100 g, et pour 100 ml.
enum FoodThresholds {
    static func level(_ value: Double?, solid: (Double, Double),
                      drink: (Double, Double), isDrink: Bool) -> NutrientLevel? {
        guard let value, value.isFinite, value >= 0 else { return nil }
        let (low, high) = isDrink ? drink : solid
        if value <= low { return .low }
        if value > high { return .high }
        return .moderate
    }
    static func sugars(_ m: Macros, isDrink: Bool) -> NutrientLevel? {
        level(m.sugars, solid: (5, 22.5), drink: (2.5, 11.25), isDrink: isDrink)
    }
    static func salt(_ m: Macros, isDrink: Bool) -> NutrientLevel? {
        // Sel connu, sinon sodium connu converti (sel = sodium × 2,5) :
        // conversion réglementaire, pas une valeur inventée.
        let salt = m.salt ?? m.sodium.map { $0 / 1000 * 2.5 }
        return level(salt, solid: (0.3, 1.5), drink: (0.3, 0.75), isDrink: isDrink)
    }
    static func saturatedFat(_ m: Macros, isDrink: Bool) -> NutrientLevel? {
        level(m.saturatedFat, solid: (1.5, 5), drink: (0.75, 2.5), isDrink: isDrink)
    }
    static func fat(_ m: Macros, isDrink: Bool) -> NutrientLevel? {
        level(m.l, solid: (3, 17.5), drink: (1.5, 8.75), isDrink: isDrink)
    }

    /// Points forts, seuils des allégations nutritionnelles UE
    /// (règlement 1924/2006) : source de fibres ≥ 3 g/100 g ou
    /// ≥ 1,5 g/100 kcal, riche en fibres ≥ 6 g/100 g ou ≥ 3 g/100 kcal ;
    /// source de protéines ≥ 12 % de l'énergie, riche ≥ 20 %.
    static func strengths(_ m: Macros) -> [String] {
        var out: [String] = []
        if let f = m.fibers {
            let perKcal = m.kcal > 0 ? f / m.kcal * 100 : 0
            if f >= 6 || perKcal >= 3 { out.append(String(localized: "Riche en fibres")) }
            else if f >= 3 || perKcal >= 1.5 { out.append(String(localized: "Source de fibres")) }
        }
        if m.kcal > 0 {
            let share = m.p * 4 / m.kcal
            if share >= 0.20 { out.append(String(localized: "Riche en protéines")) }
            else if share >= 0.12 { out.append(String(localized: "Source de protéines")) }
        }
        return out
    }
}

/// Libellés lisibles des tags produit. Seuls les tags connus sont
/// affichés : un tag inconnu n'est pas traduit au hasard.
enum FoodTags {
    static func bare(_ tag: String) -> String {
        let t = tag.lowercased()
        if t.count > 3, t[t.index(t.startIndex, offsetBy: 2)] == ":" {
            return String(t.dropFirst(3))
        }
        return t
    }

    static var allergenNames: [String: String] { [
        "gluten": String(localized: "Gluten"), "milk": String(localized: "Lait"),
        "eggs": String(localized: "Œufs"),
        "nuts": String(localized: "Fruits à coque"),
        "peanuts": String(localized: "Arachides"),
        "soybeans": String(localized: "Soja"), "fish": String(localized: "Poisson"),
        "crustaceans": String(localized: "Crustacés"),
        "molluscs": String(localized: "Mollusques"),
        "celery": String(localized: "Céleri"),
        "mustard": String(localized: "Moutarde"),
        "sesame-seeds": String(localized: "Sésame"),
        "lupin": String(localized: "Lupin"),
        "sulphur-dioxide-and-sulphites": String(localized: "Sulfites"),
    ] }
    static func allergens(_ tags: [String]?) -> [String] {
        var seen = Set<String>()
        return (tags ?? []).compactMap { allergenNames[bare($0)] }
            .filter { seen.insert($0).inserted }
    }

    static var labelNames: [String: String] { [
        "organic": String(localized: "Bio"),
        "eu-organic": String(localized: "Bio UE"),
        "fr-bio-01": String(localized: "Bio"),
        "ab-agriculture-biologique": String(localized: "Bio AB"),
        "vegan": String(localized: "Végane"),
        "vegetarian": String(localized: "Végétarien"),
        "no-gluten": String(localized: "Sans gluten"),
        "gluten-free": String(localized: "Sans gluten"),
        "fair-trade": String(localized: "Commerce équitable"),
        "sustainable-palm-oil": String(localized: "Huile de palme durable"),
        "roundtable-on-sustainable-palm-oil": String(localized: "Huile de palme durable"),
        // Noms propres de labels français : inchangés dans toutes les langues.
        "label-rouge": "Label Rouge", "aop": "AOP", "aoc": "AOC",
        "igp": "IGP", "bleu-blanc-coeur": "Bleu-Blanc-Cœur",
        "high-environmental-value": String(localized: "Haute Valeur Environnementale"),
    ] }
    static func labels(_ tags: [String]?) -> [String] {
        var seen = Set<String>()
        return (tags ?? []).compactMap { labelNames[bare($0)] }
            .filter { seen.insert($0).inserted }
    }

    /// Additifs en codes lisibles (« E322 »), dédupliqués, triés.
    static func additives(_ tags: [String]?) -> [String] {
        var seen = Set<String>()
        return (tags ?? []).map { bare($0).uppercased() }
            .filter { $0.hasPrefix("E") && seen.insert($0).inserted }
            .sorted()
    }

    /// Analyse ingrédients affichable : vegan/végétarien confirmés,
    /// huile de palme présente. Les statuts inconnus ou négatifs
    /// (« non-vegan », « may-contain ») ne sont pas affichés.
    static func analysis(_ tags: [String]?) -> [(String, Bool)] {
        let bareTags = Set((tags ?? []).map(bare))
        var out: [(String, Bool)] = []
        if bareTags.contains("vegan") { out.append((String(localized: "Végane"), true)) }
        else if bareTags.contains("vegetarian") { out.append((String(localized: "Végétarien"), true)) }
        if bareTags.contains("palm-oil") {
            out.append((String(localized: "Huile de palme"), false))
        }
        return out
    }
}

/// Détail sympa d'un aliment : scores connus en échelle colorée,
/// niveaux sucres/sel/saturées/lipides pour 100 g (ou 100 ml),
/// points forts fibres/protéines, allergènes, additifs et labels.
/// Rien n'est affiché pour une donnée inconnue ; si tout est inconnu
/// et aucun niveau calculable, la vue est vide.
struct FoodInfoView: View {
    let per100: Macros
    var info: FoodInfo? = nil
    var isDrink: Bool = false

    private var levels: [(String, NutrientLevel, String)] {
        var out: [(String, NutrientLevel, String)] = []
        func add(_ name: String, _ level: NutrientLevel?, _ value: Double?) {
            if let level, let value {
                out.append((name, level, Self.fr(value) + " g"))
            }
        }
        add(String(localized: "Sucres"), FoodThresholds.sugars(per100, isDrink: isDrink), per100.sugars)
        add(String(localized: "Sel"), FoodThresholds.salt(per100, isDrink: isDrink),
            per100.salt ?? per100.sodium.map { $0 / 1000 * 2.5 })
        add(String(localized: "Graisses saturées"),
            FoodThresholds.saturatedFat(per100, isDrink: isDrink), per100.saturatedFat)
        add(String(localized: "Lipides"), FoodThresholds.fat(per100, isDrink: isDrink), per100.l)
        return out
    }

    private var hasScores: Bool {
        info?.nutriscore != nil || info?.nova != nil || info?.ecoscore != nil
    }
    private var allergenList: [String] { FoodTags.allergens(info?.allergens) }
    private var traceList: [String] { FoodTags.allergens(info?.traces) }
    private var additiveList: [String] { FoodTags.additives(info?.additives) }
    private var labelList: [String] { FoodTags.labels(info?.labels) }
    private var analysisList: [(String, Bool)] { FoodTags.analysis(info?.analysis) }
    private var strengthList: [String] { FoodThresholds.strengths(per100) }

    var isEmpty: Bool {
        !hasScores && levels.isEmpty && strengthList.isEmpty
            && allergenList.isEmpty && traceList.isEmpty
            && additiveList.isEmpty && labelList.isEmpty && analysisList.isEmpty
    }

    var body: some View {
        if !isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                if hasScores {
                    HStack(alignment: .center, spacing: 18) {
                        if let g = info?.nutriscore {
                            nutriScoreLogo(g)
                        }
                        if info?.nova != nil || info?.ecoscore != nil {
                            VStack(alignment: .leading, spacing: 10) {
                                if let n = info?.nova {
                                    novaBadge(n)
                                }
                                if let g = info?.ecoscore {
                                    scoreBadge(title: String(localized: "Éco-score"), grade: g,
                                               scale: ["a", "b", "c", "d", "e", "f"])
                                }
                            }
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                }
                if !levels.isEmpty {
                    VStack(alignment: .leading, spacing: 5) {
                        Text(isDrink ? String(localized: "Pour 100 ml")
                                     : String(localized: "Pour 100 g"))
                            .font(.inter(.caption, .semibold))
                            .foregroundStyle(Palette.muted)
                        ForEach(levels, id: \.0) { name, level, value in
                            HStack(spacing: 8) {
                                Circle().fill(level.color)
                                    .frame(width: 10, height: 10)
                                Text(name).font(.inter(.subheadline))
                                Spacer()
                                Text("\(value) · \(level.label)")
                                    .font(.inter(.subheadline, .medium))
                                    .foregroundStyle(level.color)
                            }
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                if !strengthList.isEmpty || !labelList.isEmpty || !analysisList.isEmpty {
                    chipFlow(
                        strengthList.map { ($0, true) }
                            + labelList.map { ($0, true) }
                            + analysisList)
                }
                if !allergenList.isEmpty {
                    infoLine(icon: "exclamationmark.triangle.fill",
                             title: String(localized: "Allergènes"),
                             text: allergenList.joined(separator: ", "),
                             color: Palette.coral)
                }
                if !traceList.isEmpty {
                    infoLine(icon: "exclamationmark.circle",
                             title: String(localized: "Traces possibles"),
                             text: traceList.joined(separator: ", "),
                             color: Palette.amber)
                }
                if !additiveList.isEmpty {
                    infoLine(icon: "flask",
                             title: String(localized: "Additifs"),
                             text: additiveList.joined(separator: ", "),
                             color: Palette.muted)
                }
            }
            .padding(.vertical, 4)
        }
    }

    /// Logo Nutri-Score officiel, module horizontal cerné (fond clair
    /// de l'app), proportions d'origine conservées. Largeur 128 pt,
    /// soit environ 45 mm sur iPhone : au-dessus du minimum charte.
    /// Repli échelle maison uniquement si le grade est inconnu.
    @ViewBuilder
    func nutriScoreLogo(_ grade: String) -> some View {
        if let image = NutriScoreLogo.image(grade: grade) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                // 128 x 72 pt fixes (proportions officielles
                // 512 x 287) : sans taille fixe, le HStack de
                // l'accordéon compressait le logo en minuscule
                // (capture jambon 18/12).
                .frame(width: 128, height: 72)
                .fixedSize()
                .layoutPriority(1)
                .accessibilityLabel("Nutri-Score \(grade.uppercased())")
        } else {
            scoreBadge(title: "Nutri-Score", grade: grade,
                       scale: ["a", "b", "c", "d", "e"])
        }
    }

    /// Échelle A–F en pastilles, lettre du produit en avant
    /// (Éco-score, et repli Nutri-Score si grade inconnu).
    @ViewBuilder
    func scoreBadge(title: String, grade: String, scale: [String]) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.inter(.caption, .semibold))
                .foregroundStyle(Palette.muted)
            HStack(spacing: 2) {
                ForEach(scale, id: \.self) { letter in
                    let active = letter == grade.lowercased()
                    Text(letter.uppercased())
                        .font(.inter(active ? .subheadline : .caption2, .bold))
                        .foregroundStyle(.white)
                        .frame(width: active ? 26 : 16, height: active ? 26 : 16)
                        .background(Self.gradeColor(letter),
                                    in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .opacity(active ? 1 : 0.35)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) \(grade.uppercased())")
    }

    @ViewBuilder
    func novaBadge(_ n: Int) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text("NOVA").font(.inter(.caption, .semibold))
                .foregroundStyle(Palette.muted)
            HStack(spacing: 2) {
                ForEach(1...4, id: \.self) { i in
                    let active = i == n
                    Text("\(i)")
                        .font(.inter(active ? .subheadline : .caption2, .bold))
                        .foregroundStyle(.white)
                        .frame(width: active ? 26 : 16, height: active ? 26 : 16)
                        .background(Self.novaColor(i),
                                    in: RoundedRectangle(cornerRadius: 5, style: .continuous))
                        .opacity(active ? 1 : 0.35)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("NOVA \(n)")
    }

    static func gradeColor(_ letter: String) -> Color {
        switch letter {
        case "a": return Color(red: 0.0, green: 0.45, blue: 0.25)
        case "b": return Color(red: 0.35, green: 0.65, blue: 0.25)
        case "c": return Color(red: 0.95, green: 0.75, blue: 0.1)
        case "d": return Color(red: 0.95, green: 0.5, blue: 0.1)
        case "e": return Color(red: 0.85, green: 0.25, blue: 0.1)
        default: return Color(red: 0.55, green: 0.1, blue: 0.1)
        }
    }
    static func novaColor(_ n: Int) -> Color {
        switch n {
        case 1: return Color(red: 0.0, green: 0.45, blue: 0.25)
        case 2: return Color(red: 0.95, green: 0.75, blue: 0.1)
        case 3: return Color(red: 0.95, green: 0.5, blue: 0.1)
        default: return Color(red: 0.85, green: 0.25, blue: 0.1)
        }
    }

    /// Chips positives (vert) ou de vigilance (corail), en flux.
    @ViewBuilder
    func chipFlow(_ chips: [(String, Bool)]) -> some View {
        FlowLayout(spacing: 6) {
            ForEach(Array(chips.enumerated()), id: \.offset) { _, chip in
                HStack(spacing: 4) {
                    Image(systemName: chip.1 ? "checkmark.circle.fill"
                                             : "exclamationmark.circle.fill")
                        .font(.inter(.caption))
                    Text(chip.0).font(.inter(.caption, .medium))
                }
                .foregroundStyle(chip.1 ? Palette.primary : Palette.coral)
                .padding(.horizontal, 9).padding(.vertical, 5)
                .background((chip.1 ? Palette.primary : Palette.coral).opacity(0.12),
                            in: Capsule())
            }
        }
    }

    @ViewBuilder
    func infoLine(icon: String, title: String, text: String, color: Color) -> some View {
        HStack(alignment: .top, spacing: 7) {
            Image(systemName: icon).font(.inter(.caption))
                .foregroundStyle(color).padding(.top, 2)
            Text("\(title) : \(text)")
                .font(.inter(.footnote))
                .foregroundStyle(Palette.ink)
            Spacer()
        }
        .accessibilityElement(children: .combine)
    }

    /// Valeur du détail, séparateur décimal de la langue de
    /// l'appareil (virgule FR, point EN) : deux décimales sous
    /// 1 g (sel 0,09), une au-delà (sucres 3,4).
    static func fr(_ v: Double) -> String {
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.minimumFractionDigits = v < 1 ? 2 : 1
        f.maximumFractionDigits = v < 1 ? 2 : 1
        f.locale = Locale.current
        return f.string(from: NSNumber(value: v)) ?? "0"
    }
}

/// Flux simple de chips qui passent à la ligne (pas de grille fixe,
/// lisible aux grandes tailles de texte).
struct FlowLayout: Layout {
    var spacing: CGFloat = 6
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews,
                      cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 320
        var x: CGFloat = 0, y: CGFloat = 0, rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0; y += rowHeight + spacing; rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }
    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize,
                       subviews: Subviews, cache: inout ()) {
        var x = bounds.minX, y = bounds.minY, rowHeight: CGFloat = 0
        for sub in subviews {
            let size = sub.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX, x > bounds.minX {
                x = bounds.minX; y += rowHeight + spacing; rowHeight = 0
            }
            sub.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}



