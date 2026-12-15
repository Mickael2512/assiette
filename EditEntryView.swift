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
        if let g = groups("^\(num)\\s+(c\\. à café|c\\. à soupe|tasses?|unités?|ml)$") {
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
/// dans Aujourd'hui). Les macros sont recalculées proportionnellement,
/// en direct.
struct EditEntryView: View {
    let entry: Entry
    private let parsed: EntryQuantity
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var qty: Double
    /// Champ grammes tapé au clavier (mode grammes uniquement).
    @State private var gramsText: String

    init(entry: Entry) {
        self.entry = entry
        let p = EntryQuantity(detail: entry.detail)
        self.parsed = p
        let start = min(max(p.initialQuantity, p.range.lowerBound), p.range.upperBound)
        _qty = State(initialValue: start)
        _gramsText = State(initialValue: "\(Int(start.rounded()))")
    }

    var newMacros: Macros { entry.m.scaled(parsed.factor(qty: qty)) }

    var quantityLabel: String {
        switch parsed.mode {
        case .grams: return "\(Int(qty.rounded())) g"
        case .portions: return "\(formatQty(qty)) \(qty > 1 ? "portions" : "portion")"
        case .unit: return "\(formatQty(qty)) \(parsed.label(qty: qty))"
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(entry.name).font(.inter(.headline))
                        Text("\(entry.detail) · \(entry.meal.title)")
                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                    }
                }
                Section("Quantité") {
                    if parsed.mode == .grams {
                        HStack {
                            TextField("Grammes", text: $gramsText)
                                .keyboardType(.numberPad)
                                .multilineTextAlignment(.trailing)
                                .frame(width: 90)
                            Text("g").foregroundStyle(.secondary)
                            Spacer()
                            Stepper("", value: $qty, in: parsed.range, step: parsed.step)
                                .labelsHidden()
                        }
                    } else {
                        Stepper(value: $qty, in: parsed.range, step: parsed.step) {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(quantityLabel).font(.inter(.body, .medium))
                                if let g = parsed.gramsPerUnit {
                                    Text("soit \(Int((qty * g).rounded())) g")
                                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                                }
                            }
                        }
                    }
                    HStack(spacing: 10) {
                        ForEach([0.5, 1.5, 2.0], id: \.self) { f in
                            Button("× \(formatQty(f))") { setQty(qty * f) }
                                .buttonStyle(.bordered)
                        }
                        Spacer()
                    }
                }
                Section("Valeurs") {
                    macroLine("Calories", "\(Int(newMacros.kcal.rounded())) kcal")
                    macroLine("Protéines", "\(fr1(newMacros.p)) g")
                    macroLine("Glucides", "\(fr1(newMacros.g)) g")
                    macroLine("Lipides", "\(fr1(newMacros.l)) g")
                }
            }
            .scrollDismissesKeyboard(.interactively)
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
                let text = "\(Int(new.rounded()))"
                if gramsText != text { gramsText = text }
            }
            .onChange(of: gramsText) { _, new in
                if let v = Double(new.replacingOccurrences(of: ",", with: ".")), v > 0 {
                    let clamped = min(max(v, parsed.range.lowerBound), parsed.range.upperBound)
                    if qty != clamped { qty = clamped }
                }
            }
        }
    }

    func setQty(_ v: Double) {
        qty = min(max(v, parsed.range.lowerBound), parsed.range.upperBound)
    }

    func macroLine(_ name: String, _ value: String) -> some View {
        HStack {
            Text(name)
            Spacer()
            Text(value).font(.inter(.body).monospacedDigit()).foregroundStyle(.secondary)
        }
    }

    /// Une décimale à la française (« 45,2 »).
    func fr1(_ v: Double) -> String {
        String(format: "%.1f", v).replacingOccurrences(of: ".", with: ",")
    }

    func save() {
        store.update(Entry(id: entry.id, date: entry.date, meal: entry.meal,
                           name: entry.name, detail: parsed.detail(qty: qty),
                           m: newMacros, source: entry.source))
        dismiss()
    }
}


