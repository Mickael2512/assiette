import SwiftUI

/// Quantité relue depuis le détail d'une entrée du journal, pour pouvoir
/// l'éditer : « 100 g », « Andros · 100 g », « 2 c. à soupe (27 g) »,
/// « 3 unités (180 g) », « 1 portion »… Le préfixe marque (« Andros · »)
/// est conservé tel quel dans le détail reconstruit.
struct EntryQuantity {
    enum Mode { case grams, unit, portions }
    var mode: Mode
    /// Préfixe à conserver (« Andros · »), chaîne vide sinon.
    var prefix: String
    /// Libellé de l'unité en mode unité (« c. à soupe », « unités », « ml »…).
    var unitLabel: String
    /// Grammes par unité quand le détail les donne (« (27 g) »), sinon nil.
    var gramsPerUnit: Double?
    /// Quantité d'origine (grammes, unités ou portions).
    var initialQuantity: Double

    /// Pas du stepper selon le mode et l'unité.
    var step: Double {
        switch mode {
        case .grams: return 5
        case .portions: return 0.25
        case .unit:
            switch unitLabel {
            case "c. à café", "c. à soupe": return 0.5
            case "tasse", "tasses": return 0.25
            case "ml": return 10
            default: return 1
            }
        }
    }

    /// Plage raisonnable du stepper selon le mode et l'unité.
    var range: ClosedRange<Double> {
        switch mode {
        case .grams: return 1...2000
        case .portions: return 0.25...10
        case .unit:
            switch unitLabel {
            case "c. à café": return 0.5...50
            case "c. à soupe": return 0.5...30
            case "tasse", "tasses": return 0.25...8
            case "unité", "unités": return 1...20
            case "ml": return 10...2000
            default: return 1...50
            }
        }
    }

    init(detail: String) {
        let s = detail.trimmingCharacters(in: .whitespacesAndNewlines)
        // Essai direct, puis après le dernier « · » (préfixe marque).
        var candidates: [(text: String, prefix: String)] = [(s, "")]
        if let r = s.range(of: " · ", options: .backwards) {
            let head = String(s[..<r.lowerBound]).trimmingCharacters(in: .whitespaces)
            let tail = String(s[r.upperBound...]).trimmingCharacters(in: .whitespaces)
            candidates.append((tail, head + " · "))
        }
        for c in candidates {
            if let q = Self.parse(c.text, prefix: c.prefix) { self = q; return }
        }
        // Texte libre (photo IA…) : édition en portions, texte conservé en préfixe.
        self.mode = .portions
        self.prefix = s.isEmpty ? "" : s + " · "
        self.unitLabel = ""
        self.gramsPerUnit = nil
        self.initialQuantity = 1
    }

    private init(mode: Mode, prefix: String, unitLabel: String, gramsPerUnit: Double?, initialQuantity: Double) {
        self.mode = mode; self.prefix = prefix; self.unitLabel = unitLabel
        self.gramsPerUnit = gramsPerUnit; self.initialQuantity = initialQuantity
    }

    private static func parse(_ text: String, prefix: String) -> EntryQuantity? {
        let num = #"(\d+(?:[.,]\d+)?)"#
        func value(_ s: String) -> Double { Double(s.replacingOccurrences(of: ",", with: ".")) ?? 0 }
        func groups(_ pattern: String) -> [String]? {
            guard let re = try? NSRegularExpression(pattern: pattern),
                  let m = re.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)) else { return nil }
            return (0..<m.numberOfRanges).map { i in
                guard let r = Range(m.range(at: i), in: text) else { return "" }
                return String(text[r])
            }
        }
        if let g = groups("^\(num)\\s*portions?$") {
            return EntryQuantity(mode: .portions, prefix: prefix, unitLabel: "",
                                 gramsPerUnit: nil, initialQuantity: value(g[1]))
        }
        if let g = groups("^\(num)\\s+(.+?)\\s*\\((\\d+(?:[.,]\\d+)?)\\s*g\\)$") {
            let q = value(g[1]), grams = value(g[3])
            guard q > 0 else { return nil }
            return EntryQuantity(mode: .unit, prefix: prefix,
                                 unitLabel: g[2].trimmingCharacters(in: .whitespaces),
                                 gramsPerUnit: grams / q, initialQuantity: q)
        }
        if let g = groups("^\(num)\\s+(c\\. à café|c\\. à soupe|tasses?|verres?|canettes?|portions?|unités?|fruits?|tranches?|pots?|gousses?|biscuits?|pièces?|parts?|bols?|doses?|barres?|tablettes?|carrés?|ml)$") {
            return EntryQuantity(mode: .unit, prefix: prefix, unitLabel: g[2],
                                 gramsPerUnit: nil, initialQuantity: value(g[1]))
        }
        if let g = groups("^\(num)\\s*g$") {
            return EntryQuantity(mode: .grams, prefix: prefix, unitLabel: "g",
                                 gramsPerUnit: nil, initialQuantity: value(g[1]))
        }
        return nil
    }

    /// Facteur à appliquer aux macros d'origine pour la nouvelle quantité.
    func factor(qty: Double) -> Double {
        initialQuantity > 0 ? qty / initialQuantity : 1
    }

    /// Libellé de l'unité accordé à la quantité (« tasse » / « tasses »…).
    func label(qty: Double) -> String {
        switch unitLabel {
        case "tasse", "tasses": return qty > 1 ? "tasses" : "tasse"
        case "unité", "unités": return qty > 1 ? "unités" : "unité"
        default: return unitLabel
        }
    }

    /// Détail reconstruit dans le même format que l'original.
    func detail(qty: Double) -> String {
        switch mode {
        case .grams:
            return "\(prefix)\(Int(qty.rounded())) g"
        case .portions:
            return "\(prefix)\(formatQty(qty)) \(qty > 1 ? "portions" : "portion")"
        case .unit:
            if let g = gramsPerUnit {
                return "\(prefix)\(formatQty(qty)) \(label(qty: qty)) (\(Int((qty * g).rounded())) g)"
            }
            return "\(prefix)\(formatQty(qty)) \(label(qty: qty))"
        }
    }
}

/// Édition de la quantité d'un aliment déjà au journal (tap sur la ligne
/// dans Aujourd'hui). Choix d'unité logique selon l'aliment (fruit,
/// tranche, verre, cuillères, tasse, portion, grammes toujours
/// disponibles) : changer d'unité convertit à poids constant, les
/// macros sont recalculées en direct.
struct EditEntryView: View {
    let entry: Entry
    private let parsed: EntryQuantity
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var qty: Double
    @State private var unit: PortionUnit
    /// Quantité tapée au clavier, synchronisée avec `qty`.
    @State private var qtyText: String

    init(entry: Entry) {
        self.entry = entry
        let p = EntryQuantity(detail: entry.detail)
        self.parsed = p
        let u = Self.unit(for: p)
        let start = min(max(p.initialQuantity, u.range.lowerBound), u.range.upperBound)
        _unit = State(initialValue: u)
        _qty = State(initialValue: start)
        _qtyText = State(initialValue: formatQty(start))
    }

    /// Unité d'origine relue depuis le détail (« 1 fruit (2 g) » → pièce,
    /// « 100 g » → grammes, « 1 portion » → portion…).
    static func unit(for p: EntryQuantity) -> PortionUnit {
        switch p.mode {
        case .grams: return .gramme
        case .portions: return .portion
        case .unit:
            switch p.unitLabel {
            case "g": return .gramme
            case "ml": return .millilitre
            case "c. à café": return .cuillereCafe
            case "c. à soupe": return .cuillereSoupe
            case "tasse", "tasses": return .tasse
            case "verre", "verres": return .verre
            case "canette", "canettes": return .canette
            case "bouteille", "bouteilles": return .bouteille
            case "portion", "portions": return .portion
            default: return .unite
            }
        }
    }

    var initialUnit: PortionUnit { Self.unit(for: parsed) }

    /// Marque relue dans le préfixe du détail (« Monster Energy · 100 g ») :
    /// elle reclasse les boissons de marque en édition comme à l'ajout
    /// (« RedBull Orange » ne redevient pas un fruit).
    var entryBrand: String {
        if let brand = entry.brand, !brand.isEmpty { return brand }
        return parsed.prefix.replacingOccurrences(of: " · ", with: "")
            .trimmingCharacters(in: .whitespaces)
    }

    /// Catégories de l'entrée, complétées par déduction pour les
    /// anciennes entrées sans métadonnées : mêmes unités logiques
    /// qu'à l'ajout, dans toutes les familles.
    var entryCategories: [String] {
        mergedFoodCategories(entry.categories ?? [], name: entry.name,
                             brand: entryBrand)
    }

    /// Grammes par unité, en gardant la valeur exacte du détail quand
    /// l'unité est celle d'origine (« 1 fruit (2 g) » : 2 g, pas l'estimation).
    func gpu(for u: PortionUnit) -> Double? {
        if u == initialUnit, let g = parsed.gramsPerUnit { return g }
        if u == .portion {
            // Portion produit connue : conversion exacte, sinon le
            // poids lu dans le détail (« 1 portion (258 g) »).
            // Sans aucun poids, conversion impossible sans inventer.
            return entry.portionGrams ?? parsed.gramsPerUnit
        }
        if u == .unite, initialUnit == .unite, let g = parsed.gramsPerUnit { return g }
        return gramsPerUnit(u, foodName: entry.name, brand: entryBrand,
                            categories: entryCategories)
    }

    /// Poids total d'origine en grammes, quand il est connu.
    var initialGrams: Double? {
        switch parsed.mode {
        case .grams: return parsed.initialQuantity
        case .portions:
            return entry.portionGrams.map { parsed.initialQuantity * $0 }
        case .unit:
            if let g = parsed.gramsPerUnit { return parsed.initialQuantity * g }
            if let g = gpu(for: initialUnit) { return parsed.initialQuantity * g }
            return nil
        }
    }

    /// Poids total actuel en grammes, quand il est connu.
    var currentGrams: Double? {
        if unit == .gramme { return qty }
        guard let g = gpu(for: unit) else { return nil }
        return qty * g
    }

    /// Unités proposées : logiques pour cet aliment, plus celle d'origine
    /// même si elle n'est plus dans la liste logique. Grammes toujours
    /// là, sauf portion sans poids connu (conversion impossible).
    var units: [PortionUnit] {
        if parsed.mode == .portions, entry.portionGrams == nil {
            return [.portion]
        }
        var list = availableUnits(for: entry.name,
                                  portionGrams: entry.portionGrams,
                                  brand: entryBrand,
                                  categories: entryCategories)
        if !list.contains(initialUnit) { list.insert(initialUnit, at: 0) }
        return list
    }

    var factor: Double {
        if let a = initialGrams, let b = currentGrams, a > 0 { return b / a }
        // Changement d'unité sans poids connu des deux côtés : le
        // rapport des quantités brutes n'a aucun sens (250 ml →
        // 1 portion donnait un facteur 1/250, macros à 0 au journal,
        // capture 18/12). Macros inchangées plutôt qu'écrasées.
        guard unit == initialUnit else { return 1 }
        return parsed.factor(qty: qty)
    }

    var newMacros: Macros { entry.m.scaled(factor) }

    var quantityLabel: String {
        "\(formatQty(qty)) \(unitDisplayLabel(unit, foodName: entry.name, qty: qty, brand: entryBrand, categories: entryCategories))"
    }

    var body: some View {
        // Entrée venue d'une recette : copie modifiable (portions,
        // ingrédients remplaçables) plutôt que simple quantité.
        // Les anciennes entrées sans copie gardent l'éditeur
        // quantité ci-dessous, inchangé.
        if let occurrence = entry.recipeOccurrence {
            RecipeOccurrenceEditorView(
                occurrence: occurrence,
                subtitle: entry.meal.title,
                variantStore: store) { updated in
                store.update(Entry(
                    id: entry.id, date: entry.date, meal: entry.meal,
                    name: updated.title,
                    detail: updated.portions == 1 ? String(localized: "1 portion")
                        : String(format: String(localized: "%@ portions"), portionLabel(updated.portions)),
                    m: updated.totalMacros, source: entry.source,
                    brand: entry.brand, categories: entry.categories,
                    portionGrams: entry.portionGrams, info: entry.info,
                    recipeOccurrence: updated))
            }
        } else {
            quantityEditor
        }
    }

    var quantityEditor: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).font(.inter(.headline))
                        Text("\(entry.detail) · \(entry.meal.title)")
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    }
                }
                Section("Quantité") {
                    HStack {
                        Text("Unité")
                        Spacer()
                        Menu {
                            Picker("Unité", selection: Binding(get: { unit }, set: { switchUnit(to: $0) })) {
                                ForEach(units) { u in
                                    Text(unitDisplayLabel(u, foodName: entry.name, brand: entryBrand, categories: entryCategories)).tag(u)
                                }
                            }
                        } label: {
                            Label(unitDisplayLabel(unit, foodName: entry.name, qty: qty, brand: entryBrand, categories: entryCategories),
                                  systemImage: "chevron.up.chevron.down")
                                .foregroundStyle(Palette.primary)
                        }
                    }
                    HStack(spacing: 8) {
                        TextField("Quantité", text: $qtyText)
                            .keyboardType(.decimalPad)
                            .font(.inter(.title3, .semibold))
                            .frame(width: 90)
                        Text(unitDisplayLabel(unit, foodName: entry.name, qty: qty, brand: entryBrand, categories: entryCategories))
                            .foregroundStyle(Palette.muted)
                        Spacer()
                        Stepper("", value: $qty, in: unit.range, step: unit.step)
                            .labelsHidden()
                    }
                    if unit != .gramme, let g = currentGrams {
                        Text(String(format: String(localized: "soit %@"), Units.portion == "oz" ? "\(Units.portionText(g)) · \(Int(g.rounded())) g" : "\(Int(g.rounded())) g"))
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    }
                    HStack(spacing: 10) {
                        ForEach([0.5, 1.5, 2.0], id: \.self) { f in
                            Button("× \(formatQty(f))") { setQty(qty * f) }
                                .buttonStyle(.bordered)
                                .tint(Palette.primary)
                        }
                        Spacer()
                    }
                }
                if let g = initialGrams, g > 0 {
                    Section("Infos aliment") {
                        FoodInfoView(per100: entry.m.scaled(100 / g),
                                     info: entry.info,
                                     isDrink: isDrink(entry.name, brand: entryBrand,
                                                      categories: entryCategories))
                    }
                }
                Section("Valeurs") {
                    macroLine(String(localized: "Calories"), Units.energyText(newMacros.kcal))
                    macroLine(String(localized: "Protéines"), "\(fr1(newMacros.p)) g")
                    macroLine(String(localized: "Glucides"), "\(fr1(newMacros.g)) g")
                    macroLine(String(localized: "Lipides"), "\(fr1(newMacros.l)) g")
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .keyboardDismissToolbar()
            .navigationTitle("Modifier la quantité")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Annuler") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") { save() }
                }
            }
            .onChange(of: qty) { _, new in
                let text = formatQty(new)
                if qtyText != text { qtyText = text }
            }
            .onChange(of: qtyText) { _, new in
                if let v = Double(new.replacingOccurrences(of: ",", with: ".")), v > 0 {
                    let clamped = min(max(v, unit.range.lowerBound), unit.range.upperBound)
                    if qty != clamped { qty = clamped }
                }
            }
        }
    }

    /// Changer d'unité convertit la quantité à poids constant
    /// (1 fruit de 2 g → 2 g, → 0,13 c. à soupe…).
    func switchUnit(to newUnit: PortionUnit) {
        guard newUnit != unit else { return }
        // Conversion impossible sans poids connu (portion sans
        // grammes) : on reste sur l'unité actuelle plutôt que de
        // perdre les valeurs.
        guard currentGrams != nil, gpu(for: newUnit) != nil else { return }
        if let grams = currentGrams, let g = gpu(for: newUnit), g > 0 {
            unit = newUnit
            setQty(grams / g)
        } else {
            unit = newUnit
            setQty(newUnit == .gramme || newUnit == .millilitre ? 100 : 1)
        }
    }

    func setQty(_ v: Double) {
        qty = min(max(v, unit.range.lowerBound), unit.range.upperBound)
    }

    func macroLine(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(value).font(.inter(.body).monospacedDigit()).foregroundStyle(Palette.muted)
        }
    }

    /// Une décimale à la française (« 45,2 »).
    func fr1(_ v: Double) -> String {
        // Une décimale, séparateur de la langue de l'appareil.
        Macros.decimal1(v)
    }

    func save() {
        // Libellé d'origine conservé si l'unité n'a pas changé et que le
        // libellé logique différerait (« part » reste « part »).
        var custom: String? = nil
        if unit == initialUnit, parsed.mode == .unit,
           parsed.unitLabel != unitDisplayLabel(unit, foodName: entry.name, qty: qty, brand: entryBrand, categories: entryCategories) {
            custom = parsed.label(qty: qty)
        }
        let detail = parsed.prefix + portionDetail(qty: qty, unit: unit,
                                                   foodName: entry.name,
                                                   portionGrams: gpu(for: .portion),
                                                   customLabel: custom, brand: entryBrand,
                                                   categories: entryCategories)
        store.update(Entry(id: entry.id, date: entry.date, meal: entry.meal,
                           name: entry.name, detail: detail,
                           m: newMacros, source: entry.source,
                           brand: entry.brand, categories: entryCategories,
                           portionGrams: entry.portionGrams, info: entry.info,
                           recipeOccurrence: entry.recipeOccurrence))
        dismiss()
    }
}






