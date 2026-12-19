import SwiftUI

// MARK: - Suggérer une correction (V1, 19/12/2026)
//
// Une fiche fausse (valeurs périmées, portion absente…) se corrige
// depuis sa fiche dépliée. La correction s'applique immédiatement
// et durablement sur ce téléphone (recherche, scan, favoris,
// fréquents), sans jamais réécrire le journal déjà saisi. L'envoi
// anonyme pour vérification est optionnel et explicite : rien ne
// part si l'utilisateur ne l'active pas dans le formulaire.
// Même file et même modération pour un nouvel aliment
// personnalisé (payload v2 « new_food », 19/12/2026) : l'aliment
// reste d'abord local, l'envoi anonyme ne part que sur activation
// explicite à la création ou depuis sa fiche « Mes aliments ».
//
// Coche : une correction locale non modérée ne reçoit JAMAIS la
// coche orange « Produit vérifié » (elle ne promet que des fiches
// contrôlées par nos soins). À la place, un marqueur discret
// distinct : crayon vert « Valeurs corrigées par toi ».

/// État d'envoi d'une correction, affiché tel quel à l'utilisateur.
enum CorrectionSendState: String, Codable {
    /// Appliquée sur ce téléphone, pas envoyée.
    case localOnly
    /// Envoi demandé, en attente (hors-ligne, relais injoignable…).
    case pending
    /// Envoyée pour vérification.
    case sent
    /// Envoi refusé définitivement (requête invalide) : la
    /// correction locale est conservée, aucun nouvel essai.
    case rejected
}

/// Correction locale d'une fiche produit (valeurs pour 100 g/ml).
struct FoodCorrection: Codable, Identifiable, Hashable {
    var id = UUID()
    /// Identité stable : code-barres si connu, sinon nom + marque
    /// normalisés. `nameKey` sert de repli quand un des deux côtés
    /// (fiche ou correction) ne connaît pas le code-barres.
    var key: String
    var nameKey: String
    var barcode: String?
    var name: String
    var brand: String
    /// « 100g » ou « 100ml » selon la catégorie (boisson ou non).
    var base: String
    /// Valeurs corrigées pour 100 g/ml.
    var per100: Macros
    /// Valeurs d'origine de la fiche, pour restaurer à la
    /// suppression et pour le champ `old` de l'envoi anonyme.
    var originalName: String
    var originalBrand: String
    var originalPer100: Macros
    var originalPortionGrams: Double?
    var portionLabel: String?
    var portionGrams: Double?
    var sendState: CorrectionSendState = .localOnly
    var updatedAt = Date()
}

/// Nutriments du payload d'envoi, pour 100 g/ml. Valeur inconnue =
/// `null` explicite dans le JSON (jamais un faux zéro).
struct CorrectionNutrients: Codable, Hashable {
    var kcal: Double?
    var protein: Double?
    var carbs: Double?
    var sugars: Double?
    var fat: Double?
    var saturated: Double?
    var fiber: Double?
    var salt: Double?

    init(_ m: Macros) {
        kcal = m.kcal; protein = m.p; carbs = m.g; sugars = m.sugars
        fat = m.l; saturated = m.saturatedFat; fiber = m.fibers
        salt = m.salt
    }

    private enum CodingKeys: String, CodingKey {
        case kcal, protein, carbs, sugars, fat, saturated, fiber, salt
    }

    // Encodage manuel : les champs inconnus sortent en `null`,
    // l'encodage synthétisé les omettrait.
    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(kcal, forKey: .kcal)
        try c.encode(protein, forKey: .protein)
        try c.encode(carbs, forKey: .carbs)
        try c.encode(sugars, forKey: .sugars)
        try c.encode(fat, forKey: .fat)
        try c.encode(saturated, forKey: .saturated)
        try c.encode(fiber, forKey: .fiber)
        try c.encode(salt, forKey: .salt)
    }
}

struct CorrectionPortion: Codable, Hashable {
    var label: String
    var grams: Double
}

/// Payload v1 exact de l'envoi anonyme : rien d'autre. Aucune
/// identité, aucun identifiant d'appareil, aucun compte. Les
/// champs optionnels absents sont omis du JSON ; les nutriments
/// inconnus sont `null` (voir CorrectionNutrients).
struct CorrectionPayload: Codable, Hashable {
    var v = 1
    var barcode: String?
    var name: String
    var brand: String?
    var base: String
    var old: CorrectionNutrients
    var new: CorrectionNutrients
    var portion: CorrectionPortion?
    var locale: String
    var country: String?
    var appVersion: String
}

/// Payload v2 d'un nouvel aliment personnalisé envoyé de façon
/// anonyme : aucun code-barres, aucune ancienne valeur, aucun
/// identifiant. `kind` distingue l'ajout d'une correction dans
/// la même file de modération du relais.
struct NewFoodPayload: Codable, Hashable {
    var v = 2
    var kind = "new_food"
    var name: String
    var brand: String?
    var base = "100g"
    var new: CorrectionNutrients
    var portion: CorrectionPortion?
    var categories: [String]?
    var locale: String
    var country: String?
    var appVersion: String
}

/// Envoi anonyme en file : correction v1 ou nouvel aliment v2.
/// Le décodage accepte aussi l'ancien format de file (payload de
/// correction seul), pour ne perdre aucun envoi déjà en attente.
enum AnonymousSubmissionPayload: Codable, Hashable {
    case correction(CorrectionPayload)
    case newFood(NewFoodPayload)

    private struct Probe: Decodable {
        var v: Int
        var kind: String?
    }

    init(from decoder: Decoder) throws {
        let probe = try Probe(from: decoder)
        if probe.v == 2 {
            self = .newFood(try NewFoodPayload(from: decoder))
        } else {
            self = .correction(try CorrectionPayload(from: decoder))
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.singleValueContainer()
        switch self {
        case .correction(let payload): try c.encode(payload)
        case .newFood(let payload): try c.encode(payload)
        }
    }
}

/// État local d'envoi d'un aliment personnalisé. L'identifiant de
/// l'aliment ne sert qu'à retrouver son état sur ce téléphone :
/// il n'est jamais transmis.
struct CustomFoodSubmission: Codable, Identifiable, Hashable {
    var id = UUID()
    var customFoodID: UUID
    var name: String
    var brand: String
    var sendState: CorrectionSendState = .pending
    var updatedAt = Date()
}

/// Un envoi en attente dans la file locale persistante. L'`id` et
/// la clé locale restent sur l'appareil : seul `payload` est
/// transmis.
private struct QueuedCorrection: Codable {
    var id = UUID()
    var correctionKey: String
    var payload: AnonymousSubmissionPayload
    var queuedAt = Date()
    var attempts = 0
}

/// Corrections locales + file d'envoi, persistées en UserDefaults
/// (JSON), séparées du journal : supprimer une correction ne
/// touche ni au journal ni aux favoris déjà enregistrés.
@Observable final class CorrectionStore {
    static let shared = CorrectionStore()

    var corrections: [FoodCorrection] = []
    var customFoodSubmissions: [CustomFoodSubmission] = []
    private var queue: [QueuedCorrection] = []
    private var flushing = false

    private static let correctionsKey = "foodCorrections.v1"
    private static let customFoodSubmissionsKey =
        "customFoodSubmissions.v1"
    private static let queueKey = "correctionSendQueue.v1"
    /// Dernier choix d'envoi anonyme, proposé tel quel au prochain
    /// formulaire (désactivé la première fois : rien ne part sans
    /// un geste explicite, le choix reste visible et modifiable).
    static let sendChoiceKey = "correctionSendAnonymousChoice"

    /// Même base que les appels relais actuels de l'app.
    static let endpoint = URL(
        string: "https://assiette-relais.mickael-civet440.workers.dev/corrections")!

    private init() {
        let d = UserDefaults.standard
        if let data = d.data(forKey: Self.correctionsKey),
           let list = try? JSONDecoder().decode(
               [FoodCorrection].self, from: data) {
            corrections = list
        }
        if let data = d.data(forKey: Self.customFoodSubmissionsKey),
           let list = try? JSONDecoder().decode(
               [CustomFoodSubmission].self, from: data) {
            customFoodSubmissions = list
        }
        if let data = d.data(forKey: Self.queueKey),
           let list = try? JSONDecoder().decode(
               [QueuedCorrection].self, from: data) {
            queue = list
        }
    }

    private func persist() {
        let d = UserDefaults.standard
        if let data = try? JSONEncoder().encode(corrections) {
            d.set(data, forKey: Self.correctionsKey)
        }
        if let data = try? JSONEncoder().encode(
            customFoodSubmissions) {
            d.set(data, forKey: Self.customFoodSubmissionsKey)
        }
        if let data = try? JSONEncoder().encode(queue) {
            d.set(data, forKey: Self.queueKey)
        }
    }

    var pendingCount: Int { queue.count }

    // MARK: Identité et application locale

    static func nameKey(name: String, brand: String) -> String {
        normalizeFoodName(name).trimmingCharacters(in: .whitespaces)
            + "|" + normalizeFoodName(brand)
                .trimmingCharacters(in: .whitespaces)
    }

    static func identityKey(barcode: String, name: String,
                            brand: String) -> String {
        let digits = barcode.filter { $0.isNumber }
        return digits.isEmpty
            ? "name:" + nameKey(name: name, brand: brand)
            : "barcode:" + digits
    }

    /// Correction applicable à une fiche, s'il y en a une. Le
    /// code-barres prime ; le nom + marque ne sert de repli que si
    /// un des deux côtés ignore le code (sinon deux variantes de
    /// même nom se contamineraient).
    func correction(for result: OFFResult) -> FoodCorrection? {
        let base = result.restoringPreCorrection()
        let digits = base.barcode.filter { $0.isNumber }
        if !digits.isEmpty,
           let hit = corrections.first(where: { $0.barcode == digits }) {
            return hit
        }
        let nk = Self.nameKey(name: base.name, brand: base.brand)
        return corrections.first {
            $0.nameKey == nk && ($0.barcode == nil || digits.isEmpty)
        }
    }

    /// Correction applicable à un nom + marque (favoris, fréquents,
    /// qui n'ont pas toujours de code-barres).
    func correction(name: String, brand: String) -> FoodCorrection? {
        let nk = Self.nameKey(name: name, brand: brand)
        return corrections.first { $0.nameKey == nk }
    }

    /// Fiche affichée : valeurs d'origine restaurées, puis
    /// correction locale appliquée si elle existe. Idempotent, et
    /// la suppression d'une correction redonne la fiche d'origine.
    /// La coche orange est retirée : jamais sur du non modéré.
    func applying(to result: OFFResult) -> OFFResult {
        var r = result.restoringPreCorrection()
        guard let c = correction(for: r) else { return r }
        r.preCorrection = PreCorrection(
            name: r.name, brand: r.brand, per100: r.per100,
            portionGrams: r.portionGrams, verified: r.verified)
        r.name = c.name
        r.brand = c.brand
        r.per100 = c.per100
        if let g = c.portionGrams, g > 0 { r.portionGrams = g }
        r.verified = false
        r.isUserCorrected = true
        return r
    }

    func applying(to results: [OFFResult]) -> [OFFResult] {
        results.map { applying(to: $0) }
    }

    // MARK: Enregistrement, suppression, envoi

    /// Enregistre (ou remplace) la correction locale. Si `send`
    /// est vrai, le payload part dans la file persistante et un
    /// envoi immédiat est tenté ; l'échec laisse la correction
    /// appliquée localement, en attente, sans harceler.
    @discardableResult
    func save(_ correction: FoodCorrection, send: Bool) async
        -> CorrectionSendState {
        var c = correction
        c.updatedAt = Date()
        // Contrat v1 : le serveur exige au moins une valeur
        // nutritionnelle différente. Une correction nom/marque/
        // portion seule reste locale, sans envoi voué au refus.
        let send = send && Self.nutrientsDiffer(
            c.originalPer100, c.per100)
        if send {
            c.sendState = .pending
            let item = QueuedCorrection(
                correctionKey: c.key,
                payload: .correction(Self.payload(for: c)))
            // Un nouvel envoi pour la même fiche remplace l'ancien
            // encore en file : seule la dernière version part.
            queue.removeAll { $0.correctionKey == c.key }
            queue.append(item)
        } else if c.sendState == .pending || c.sendState == .rejected {
            // Envoi désactivé à la réédition : on retire la file.
            queue.removeAll { $0.correctionKey == c.key }
            c.sendState = .localOnly
        }
        if let i = corrections.firstIndex(where: { $0.key == c.key }) {
            corrections[i] = c
        } else {
            corrections.append(c)
        }
        persist()
        if send { await flushQueue() }
        return corrections.first(where: { $0.key == c.key })?.sendState
            ?? c.sendState
    }

    func remove(_ correction: FoodCorrection) {
        corrections.removeAll { $0.key == correction.key }
        queue.removeAll { $0.correctionKey == correction.key }
        persist()
    }

    // MARK: Nouvel aliment personnalisé

    private static func customFoodKey(_ id: UUID) -> String {
        "custom:" + id.uuidString
    }

    func submission(forCustomFood id: UUID)
        -> CustomFoodSubmission? {
        customFoodSubmissions.first { $0.customFoodID == id }
    }

    /// Bornes du contrat relais v2. Hors bornes, l'aliment reste
    /// local : on n'envoie jamais une valeur tronquée ou fausse.
    static func canSubmitCustomFood(_ food: CustomFood) -> Bool {
        let name = food.name.trimmingCharacters(
            in: .whitespacesAndNewlines)
        let brand = (food.brand ?? "").trimmingCharacters(
            in: .whitespacesAndNewlines)
        let m = food.per100
        guard (1...120).contains(name.count), brand.count <= 80,
              m.kcal.isFinite, m.kcal > 0, m.kcal <= 1000,
              [m.p, m.l, m.g].allSatisfy({
                  $0.isFinite && $0 >= 0 && $0 <= 100
              }) else { return false }
        if let grams = food.portionGrams {
            guard grams.isFinite, grams >= 1, grams <= 5000
            else { return false }
        }
        return true
    }

    static func payload(for food: CustomFood) -> NewFoodPayload {
        let short = Bundle.main.infoDictionary?[
            "CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?[
            "CFBundleVersion"] as? String ?? "1"
        let brand = (food.brand ?? "").trimmingCharacters(
            in: .whitespacesAndNewlines)
        // Seules nos catégories internes partent, bornées : pas de
        // texte libre supplémentaire dans l'envoi.
        var seen = Set<String>()
        let categories = (food.categories ?? []).filter {
            $0.hasPrefix("assiette:") && $0.count <= 80
                && seen.insert($0).inserted
        }.prefix(8)
        return NewFoodPayload(
            name: food.name.trimmingCharacters(
                in: .whitespacesAndNewlines),
            brand: brand.isEmpty ? nil : brand,
            new: CorrectionNutrients(food.per100),
            portion: food.portionGrams.flatMap { grams in
                grams >= 1 && grams <= 5000
                    ? CorrectionPortion(
                        label: "1 portion", grams: grams) : nil
            },
            categories: categories.isEmpty
                ? nil : Array(categories),
            locale: Locale.current.identifier,
            country: Locale.current.region?.identifier,
            appVersion: "\(short) (\(build))")
    }

    /// Met l'aliment en file d'envoi anonyme et tente l'envoi.
    /// L'aliment personnalisé lui-même est déjà enregistré en
    /// local par l'appelant et le reste dans tous les cas.
    @discardableResult
    func submitCustomFood(_ food: CustomFood) async
        -> CorrectionSendState {
        let key = Self.customFoodKey(food.id)
        let eligible = Self.canSubmitCustomFood(food)
        var record = submission(forCustomFood: food.id)
            ?? CustomFoodSubmission(
                customFoodID: food.id, name: food.name,
                brand: food.brand ?? "")
        record.name = food.name
        record.brand = food.brand ?? ""
        record.updatedAt = Date()
        record.sendState = eligible ? .pending : .rejected
        if let i = customFoodSubmissions.firstIndex(
            where: { $0.customFoodID == food.id }) {
            customFoodSubmissions[i] = record
        } else {
            customFoodSubmissions.append(record)
        }
        queue.removeAll { $0.correctionKey == key }
        if eligible {
            queue.append(QueuedCorrection(
                correctionKey: key,
                payload: .newFood(Self.payload(for: food))))
        }
        persist()
        if eligible { await flushQueue() }
        return submission(forCustomFood: food.id)?.sendState
            ?? record.sendState
    }

    /// Suppression de l'aliment : l'envoi encore en file part
    /// avec lui. Un envoi déjà transmis, anonyme, ne peut pas
    /// être retiré ; seul son état local disparaît.
    func removeCustomFoodSubmission(_ id: UUID) {
        customFoodSubmissions.removeAll { $0.customFoodID == id }
        queue.removeAll {
            $0.correctionKey == Self.customFoodKey(id)
        }
        persist()
    }

    static func payload(for c: FoodCorrection) -> CorrectionPayload {
        let short = Bundle.main.infoDictionary?[
            "CFBundleShortVersionString"] as? String ?? "1.0"
        let build = Bundle.main.infoDictionary?[
            "CFBundleVersion"] as? String ?? "1"
        return CorrectionPayload(
            barcode: c.barcode,
            name: c.name,
            brand: c.brand.isEmpty ? nil : c.brand,
            base: c.base,
            old: CorrectionNutrients(c.originalPer100),
            new: CorrectionNutrients(c.per100),
            portion: c.portionGrams.flatMap { g in
                g > 0 ? CorrectionPortion(
                    label: (c.portionLabel ?? "").isEmpty
                        ? "1 portion" : c.portionLabel!,
                    grams: g) : nil
            },
            locale: Locale.current.identifier,
            country: Locale.current.region?.identifier,
            appVersion: "\(short) (\(build))")
    }

    /// Au moins une valeur nutritionnelle diffère (un détaillé
    /// inconnu devenu connu compte, l'inverse non : le formulaire
    /// ne vide jamais un champ connu).
    static func nutrientsDiffer(_ a: Macros, _ b: Macros) -> Bool {
        func diff(_ x: Double?, _ y: Double?) -> Bool {
            switch (x, y) {
            case let (x?, y?): return abs(x - y) > 0.0001
            case (nil, _?): return true
            default: return false
            }
        }
        return diff(a.kcal, b.kcal) || diff(a.p, b.p)
            || diff(a.g, b.g) || diff(a.sugars, b.sugars)
            || diff(a.l, b.l) || diff(a.saturatedFat, b.saturatedFat)
            || diff(a.fibers, b.fibers) || diff(a.salt, b.salt)
    }

    /// Vide la file en opportuniste (enregistrement, lancement,
    /// retour au premier plan). 429/503/réseau : en attente, on
    /// réessaiera plus tard. 400/401/413 : refus définitif, on
    /// sort de la file sans boucle, correction locale conservée.
    func flushQueue() async {
        guard !flushing, !queue.isEmpty else { return }
        flushing = true
        defer { flushing = false }
        while let item = queue.first {
            switch await Self.post(item.payload) {
            case .accepted:
                queue.removeAll { $0.id == item.id }
                setSendState(.sent, forKey: item.correctionKey)
                persist()
            case .rejected:
                queue.removeAll { $0.id == item.id }
                setSendState(.rejected, forKey: item.correctionKey)
                persist()
            case .retryLater:
                if let i = queue.firstIndex(where: { $0.id == item.id }) {
                    queue[i].attempts += 1
                }
                persist()
                return
            }
        }
    }

    private func setSendState(_ state: CorrectionSendState,
                              forKey key: String) {
        if let i = corrections.firstIndex(
            where: { $0.key == key }) {
            corrections[i].sendState = state
        }
        if key.hasPrefix("custom:"),
           let id = UUID(uuidString: String(key.dropFirst(7))),
           let i = customFoodSubmissions.firstIndex(
               where: { $0.customFoodID == id }) {
            customFoodSubmissions[i].sendState = state
            customFoodSubmissions[i].updatedAt = Date()
        }
    }

    private enum PostOutcome { case accepted, rejected, retryLater }

    private static func post(
        _ payload: AnonymousSubmissionPayload) async
        -> PostOutcome {
        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.timeoutInterval = 10
        // Même en-tête d'app que les appels relais existants.
        req.setValue(AI.appToken, forHTTPHeaderField: "x-app-token")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        guard let body = try? JSONEncoder().encode(payload) else {
            return .rejected
        }
        req.httpBody = body
        guard let (_, response) = try? await URLSession.shared.data(
            for: req),
              let http = response as? HTTPURLResponse else {
            return .retryLater
        }
        switch http.statusCode {
        case 200..<300: return .accepted
        case 429, 503: return .retryLater
        case 400..<500: return .rejected
        default: return .retryLater
        }
    }
}

// MARK: - Formulaire « Suggérer une correction »

/// Une page, préremplie avec les valeurs de la fiche. Champs
/// vides = inchangés, virgule ou point acceptés, incohérence
/// énergie/macros signalée sans bloquer.
struct CorrectionFormView: View {
    /// Fiche d'origine (non corrigée) et correction existante.
    let original: OFFResult
    let existing: FoodCorrection?
    /// Appelé après enregistrement/suppression avec la fiche à
    /// réafficher (corrigée ou restaurée).
    var onChange: (OFFResult) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var correctionStore = CorrectionStore.shared

    @State private var kcal = ""
    @State private var protein = ""
    @State private var carbs = ""
    @State private var sugars = ""
    @State private var fat = ""
    @State private var saturated = ""
    @State private var fiber = ""
    @State private var salt = ""
    @State private var name = ""
    @State private var brand = ""
    @State private var portionLabel = ""
    @State private var portionGrams = ""
    @State private var sendAnonymous = false
    @State private var saving = false
    @State private var savedState: CorrectionSendState?
    @State private var sendSkippedNameOnly = false

    private var isDrinkProduct: Bool {
        isDrink(original.name, brand: original.brand,
                categories: original.categories)
    }
    private var base: String { isDrinkProduct ? "100ml" : "100g" }

    private func parse(_ s: String) -> Double? {
        let t = s.trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard !t.isEmpty, let v = Double(t), v.isFinite, v >= 0,
              v <= 100000 else { return nil }
        return v
    }

    /// Valeurs résultantes : champ vide ou illisible = inchangé.
    private var newPer100: Macros {
        var m = existing?.per100 ?? original.per100
        if let v = parse(kcal) { m.kcal = v }
        if let v = parse(protein) { m.p = v }
        if let v = parse(carbs) { m.g = v }
        if let v = parse(sugars) { m.sugars = v }
        if let v = parse(fat) { m.l = v }
        if let v = parse(saturated) { m.saturatedFat = v }
        if let v = parse(fiber) { m.fibers = v }
        if let v = parse(salt) { m.salt = v }
        return m
    }

    /// L'envoi anonyme exige au moins une valeur nutritionnelle
    /// différente de la fiche d'origine (contrat serveur v1).
    private var hasNutrientChange: Bool {
        CorrectionStore.nutrientsDiffer(
            existing?.originalPer100 ?? original.per100, newPer100)
    }

    private var hasInvalidField: Bool {
        [kcal, protein, carbs, sugars, fat, saturated, fiber, salt,
         portionGrams].contains {
            !$0.trimmingCharacters(in: .whitespaces).isEmpty
                && parse($0) == nil
        }
    }

    /// Avertissement doux, jamais bloquant.
    private var softWarning: String? {
        let m = newPer100
        if !FoodDB.energyCoherent(m) {
            return String(localized: "L'énergie ne correspond pas tout à fait aux protéines, glucides et lipides. Vérifie l'emballage — tu peux quand même enregistrer.")
        }
        if let s = m.sugars, s > m.g + 0.05 {
            return String(localized: "Les sucres dépassent les glucides totaux. Vérifie l'emballage — tu peux quand même enregistrer.")
        }
        if let s = m.saturatedFat, s > m.l + 0.05 {
            return String(localized: "Les graisses saturées dépassent les lipides totaux. Vérifie l'emballage — tu peux quand même enregistrer.")
        }
        return nil
    }

    private func field(_ label: String, text: Binding<String>)
        -> some View {
        HStack {
            Text(LocalizedStringKey(label))
            Spacer()
            TextField("", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 110)
        }
    }

    var body: some View {
        NavigationStack {
            Form {
                if let savedState {
                    confirmationSection(savedState)
                } else {
                    formSections
                }
            }
            .scrollContentBackground(.hidden).background(Palette.cream)
            .navigationTitle("Suggérer une correction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(savedState == nil
                           ? LocalizedStringKey("Annuler")
                           : LocalizedStringKey("Terminé")) {
                        dismiss()
                    }
                }
                if savedState == nil {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Enregistrer") { save() }
                            .disabled(saving)
                    }
                }
            }
            .onAppear(perform: prefill)
        }
        .keyboardDismissToolbar()
    }

    @ViewBuilder private var formSections: some View {
        Section {
            Text(String(localized: "Corrige les valeurs d'après l'emballage. Ta correction s'appliquera tout de suite sur ton téléphone, sans changer ton journal déjà saisi."))
                .font(.inter(.footnote)).foregroundStyle(Palette.muted)
        }
        Section {
            // (contenu ci-dessous, titre en en-tête localisé)
            field("Énergie (kcal)", text: $kcal)
            field("Protéines (g)", text: $protein)
            field("Glucides (g)", text: $carbs)
            field("dont sucres (g)", text: $sugars)
            field("Lipides (g)", text: $fat)
            field("dont saturés (g)", text: $saturated)
            field("Fibres (g)", text: $fiber)
            field("Sel (g)", text: $salt)
            if hasInvalidField {
                Text("Un champ illisible sera laissé inchangé.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.coral)
            }
            if let softWarning {
                Label(softWarning, systemImage: "exclamationmark.triangle")
                    .font(.inter(.footnote)).foregroundStyle(Palette.coral)
            }
        } header: {
            Text(isDrinkProduct
                 ? LocalizedStringKey("Valeurs pour 100 ml")
                 : LocalizedStringKey("Valeurs pour 100 g"))
        }
        Section("Nom et marque (optionnel)") {
            TextField("Nom du produit", text: $name)
            TextField("Marque (optionnel)", text: $brand)
        }
        Section("Portion (optionnel)") {
            TextField("Portion, ex. 1 pot, 1 tranche", text: $portionLabel)
            field(isDrinkProduct ? "Portion (ml)" : "Portion (g)",
                  text: $portionGrams)
        }
        Section {
            Toggle("Envoyer aussi cette correction de façon anonyme",
                   isOn: $sendAnonymous)
            Text("Si tu l'envoies, nous la vérifierons avant de l'intégrer pour tout le monde. L'envoi ne contient que le produit et ses valeurs : aucun compte, aucun identifiant, rien qui permette de te reconnaître.")
                .font(.inter(.footnote)).foregroundStyle(Palette.muted)
            if sendAnonymous && !hasNutrientChange {
                Text("Seul le nom, la marque ou la portion change : l'envoi ne concerne que les valeurs nutritionnelles, ta correction restera donc sur ton téléphone.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.coral)
            }
        }
        if existing != nil {
            Section {
                Button(role: .destructive) { deleteCorrection() } label: {
                    Text("Supprimer ma correction")
                }
            }
        }
    }

    @ViewBuilder private func confirmationSection(
        _ state: CorrectionSendState) -> some View {
        Section {
            Label("Merci, ta correction s'applique sur ton téléphone.",
                  systemImage: "checkmark.circle.fill")
                .foregroundStyle(Palette.primary)
            switch state {
            case .sent:
                Text("Elle a été envoyée de façon anonyme pour vérification. Si elle est validée, elle profitera à tout le monde.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
            case .pending:
                Text("L'envoi anonyme est en attente : il partira tout seul dès que la connexion le permettra. Ta correction est déjà appliquée ici.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
            case .localOnly:
                Text(sendSkippedNameOnly
                     ? LocalizedStringKey("Elle n'a pas été envoyée : l'envoi ne concerne que les valeurs nutritionnelles, et seul le nom, la marque ou la portion a changé.")
                     : LocalizedStringKey("Elle reste sur ton téléphone et n'a pas été envoyée."))
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
            case .rejected:
                Text("L'envoi n'a pas été accepté, mais ta correction reste appliquée sur ton téléphone.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
            }
            Button("Terminé") { dismiss() }
        }
    }

    private func formatted(_ v: Double?) -> String {
        guard let v else { return "" }
        let f = NumberFormatter()
        f.numberStyle = .decimal
        f.maximumFractionDigits = 2
        f.locale = Locale.current
        return f.string(from: NSNumber(value: v)) ?? ""
    }

    private func prefill() {
        guard kcal.isEmpty, name.isEmpty else { return }
        let m = existing?.per100 ?? original.per100
        kcal = formatted(m.kcal); protein = formatted(m.p)
        carbs = formatted(m.g); sugars = formatted(m.sugars)
        fat = formatted(m.l); saturated = formatted(m.saturatedFat)
        fiber = formatted(m.fibers); salt = formatted(m.salt)
        name = existing?.name ?? original.name
        brand = existing?.brand ?? original.brand
        portionLabel = existing?.portionLabel ?? ""
        portionGrams = formatted(existing?.portionGrams
                                 ?? original.portionGrams)
        sendAnonymous = UserDefaults.standard.bool(
            forKey: CorrectionStore.sendChoiceKey)
    }

    private func save() {
        saving = true
        UserDefaults.standard.set(
            sendAnonymous, forKey: CorrectionStore.sendChoiceKey)
        let digits = original.barcode.filter { $0.isNumber }
        let cleanName = name.trimmingCharacters(in: .whitespaces)
        let cleanBrand = brand.trimmingCharacters(in: .whitespaces)
        let grams = parse(portionGrams)
        let correction = FoodCorrection(
            key: existing?.key ?? CorrectionStore.identityKey(
                barcode: digits, name: original.name,
                brand: original.brand),
            nameKey: CorrectionStore.nameKey(
                name: original.name, brand: original.brand),
            barcode: digits.isEmpty ? existing?.barcode : digits,
            name: cleanName.isEmpty ? original.name : cleanName,
            brand: cleanBrand,
            base: base,
            per100: newPer100,
            originalName: existing?.originalName ?? original.name,
            originalBrand: existing?.originalBrand ?? original.brand,
            originalPer100: existing?.originalPer100 ?? original.per100,
            originalPortionGrams: existing?.originalPortionGrams
                ?? original.portionGrams,
            portionLabel: portionLabel
                .trimmingCharacters(in: .whitespaces).isEmpty
                ? existing?.portionLabel
                : portionLabel.trimmingCharacters(in: .whitespaces),
            portionGrams: grams ?? existing?.portionGrams
                ?? original.portionGrams,
            sendState: existing?.sendState ?? .localOnly)
        sendSkippedNameOnly = sendAnonymous && !hasNutrientChange
        Task { @MainActor in
            let state = await correctionStore.save(
                correction, send: sendAnonymous)
            onChange(correctionStore.applying(to: original))
            saving = false
            savedState = state
        }
    }

    private func deleteCorrection() {
        if let existing { correctionStore.remove(existing) }
        onChange(original)
        dismiss()
    }
}

// MARK: - Réglages : mes corrections

/// Liste des corrections locales et des aliments personnalisés
/// envoyés, leur état d'envoi, suppression au swipe. Trouvable
/// aussi depuis chaque fiche corrigée ou « Mes aliments ».
struct CorrectionsSettingsView: View {
    @State private var correctionStore = CorrectionStore.shared

    var body: some View {
        Form {
            if correctionStore.corrections.isEmpty
                && correctionStore.customFoodSubmissions.isEmpty {
                Section {
                    Text("Aucune correction pour l'instant. Si une fiche produit est fausse, ouvre-la et touche « Suggérer une correction » en bas de la fiche.")
                        .font(.inter(.footnote))
                        .foregroundStyle(Palette.muted)
                }
            }
            if !correctionStore.corrections.isEmpty {
                Section {
                    ForEach(correctionStore.corrections
                        .sorted { $0.updatedAt > $1.updatedAt }) { c in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(c.brand.isEmpty
                                 ? c.name : "\(c.name) · \(c.brand)")
                                .font(.inter(.body, .medium))
                            Text("\(Int(c.per100.kcal.rounded())) kcal · \(stateText(c.sendState))")
                                .font(.inter(.caption))
                                .foregroundStyle(Palette.muted)
                        }
                    }
                    .onDelete { offsets in
                        let sorted = correctionStore.corrections
                            .sorted { $0.updatedAt > $1.updatedAt }
                        offsets.map { sorted[$0] }
                            .forEach { correctionStore.remove($0) }
                    }
                } footer: {
                    Text("Ces corrections s'appliquent sur ton téléphone. Glisse une ligne pour la supprimer et revenir aux valeurs d'origine.")
                }
            }
            if !correctionStore.customFoodSubmissions.isEmpty {
                Section("Aliments envoyés") {
                    ForEach(correctionStore.customFoodSubmissions
                        .sorted { $0.updatedAt > $1.updatedAt }) { s in
                        VStack(alignment: .leading, spacing: 3) {
                            Text(s.brand.isEmpty
                                 ? s.name : "\(s.name) · \(s.brand)")
                                .font(.inter(.body, .medium))
                            Text(customFoodStateText(s.sendState))
                                .font(.inter(.caption))
                                .foregroundStyle(Palette.muted)
                        }
                    }
                }
            }
        }
        .scrollContentBackground(.hidden).background(Palette.cream)
        .navigationTitle("Corrections et envois")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func customFoodStateText(
        _ state: CorrectionSendState) -> String {
        switch state {
        case .localOnly:
            return String(localized: "sur ton téléphone")
        case .pending:
            return String(localized: "envoi anonyme en attente")
        case .sent:
            return String(localized: "envoyé de façon anonyme pour vérification")
        case .rejected:
            return String(localized: "envoi refusé, aliment conservé sur ton téléphone")
        }
    }

    private func stateText(_ state: CorrectionSendState) -> String {
        switch state {
        case .localOnly:
            return String(localized: "appliquée sur ton téléphone")
        case .pending:
            return String(localized: "envoi en attente")
        case .sent:
            return String(localized: "envoyée pour vérification")
        case .rejected:
            return String(localized: "envoi refusé, appliquée sur ton téléphone")
        }
    }
}
