import SwiftUI
// relance build correctifs 329 (runner macOS non assigne, run 330 annule en file)
import EventKit

/// Envoi d'une liste de courses vers l'app Rappels. Destination :
/// liste choisie dans Réglages → Liste de courses (mémorisée par
/// identifiant), sinon liste « Courses » si elle existe, sinon
/// « Courses assiette » déjà créée, sinon liste par défaut de Rappels.
/// Aucune liste n'est créée sans accord explicite dans les réglages.
/// Utilisé par l'onglet Semaine et par le bouton « Ajouter à la liste
/// de courses » d'une recette.
enum ShoppingList {
    static let chosenIdKey = "shoppingRemindersListId"
    static let chosenTitleKey = "shoppingRemindersListTitle"

    static var chosenTitle: String? {
        UserDefaults.standard.string(forKey: chosenTitleKey)
    }

    /// Listes de rappels modifiables, triées par titre (après autorisation).
    static func availableLists(_ store: EKEventStore) -> [EKCalendar] {
        store.calendars(for: .reminder)
            .filter { $0.allowsContentModifications }
            .sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    static func choose(_ list: EKCalendar) {
        UserDefaults.standard.set(list.calendarIdentifier, forKey: chosenIdKey)
        UserDefaults.standard.set(list.title, forKey: chosenTitleKey)
    }

    /// Résout la liste de destination selon la règle ci-dessus.
    static func destinationList(_ store: EKEventStore) -> EKCalendar? {
        let lists = availableLists(store)
        if let id = UserDefaults.standard.string(forKey: chosenIdKey),
           let chosen = lists.first(where: { $0.calendarIdentifier == id }) {
            return chosen
        }
        if let courses = lists.first(where: {
            $0.title.trimmingCharacters(in: .whitespaces).localizedCaseInsensitiveCompare("Courses") == .orderedSame
        }) { return courses }
        if let legacy = lists.first(where: {
            $0.title.localizedCaseInsensitiveCompare("Courses assiette") == .orderedSame
        }) { return legacy }
        if let def = store.defaultCalendarForNewReminders(),
           def.allowsContentModifications { return def }
        return lists.first
    }

    /// Crée la liste « Courses » — appelé uniquement depuis le bouton
    /// explicite des réglages.
    static func createCoursesList() async -> String {
        let eventStore = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if status == .denied || status == .restricted {
            return String(localized: "Autorisez l'accès aux rappels dans Réglages de l'iPhone.")
        }
        do {
            let granted = try await eventStore.requestFullAccessToReminders()
            guard granted else {
                return String(localized: "Autorisez l'accès aux rappels dans Réglages de l'iPhone.")
            }
            if let existing = availableLists(eventStore).first(where: {
                $0.title.trimmingCharacters(in: .whitespaces).localizedCaseInsensitiveCompare("Courses") == .orderedSame
            }) {
                choose(existing)
                return String(localized: "Liste « Courses » choisie.")
            }
            guard let source = eventStore.defaultCalendarForNewReminders()?.source ?? eventStore.sources.first else {
                return String(localized: "Envoi impossible, réessayez.")
            }
            let cal = EKCalendar(for: .reminder, eventStore: eventStore)
            cal.title = "Courses"
            cal.source = source
            try eventStore.saveCalendar(cal, commit: true)
            choose(cal)
            return String(localized: "Liste « Courses » créée et choisie.")
        } catch {
            return String(localized: "Envoi impossible, réessayez.")
        }
    }

    static func sendToReminders(lines: [String]) async -> (message: String, sent: Bool) {
        guard !lines.isEmpty else { return (String(localized: "Rien à envoyer : la liste est vide."), false) }
        let eventStore = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if status == .denied || status == .restricted {
            return (String(localized: "Autorisez l'accès aux rappels dans Réglages de l'iPhone."), false)
        }
        do {
            let granted = try await eventStore.requestFullAccessToReminders()
            guard granted else { return (String(localized: "Autorisez l'accès aux rappels dans Réglages de l'iPhone."), false) }
            guard let list = destinationList(eventStore) else {
                return (String(localized: "Aucune liste de rappels disponible. Choisissez-en une dans Réglages → Liste de courses."), false)
            }
            for line in lines {
                let reminder = EKReminder(eventStore: eventStore)
                reminder.title = line
                reminder.calendar = list
                try eventStore.save(reminder, commit: false)
            }
            try eventStore.commit()
            return (String(localized: "Liste envoyée dans Rappels (\(lines.count) article)."), true)
        } catch {
            return (String(localized: "Envoi impossible, réessayez."), false)
        }
    }
}

/// Plan de la semaine (lundi-dimanche) : chaque repas actif du plan de
/// repas peut recevoir une recette ou un repas enregistré, avec objectif,
/// planifié et restant par repas, habitudes récurrentes pour le petit
/// déjeuner et la collation, validation « J'ai mangé ça » vers le journal
/// et liste de courses qui en découle.
/// Persisté dans Documents/planner.json (indépendant de assiette.json).
/// Les anciens plans déjeuner/dîner (`days`) sont lus tels quels et
/// restent la base tant qu'aucune exception ne les remplace : aucune
/// donnée existante n'est réécrite ni supprimée par la migration.
struct PlannerSlot: Codable {
    var lunch: UUID?
    var dinner: UUID?
    /// Recette planifiée pour ce repas dans l'ancien format
    /// (nil si l'emplacement est vide, ou repas hors déjeuner/dîner).
    func id(for meal: Meal) -> UUID? {
        switch meal {
        case .lunch: return lunch
        case .dinner: return dinner
        case .breakfast, .snack: return nil
        }
    }
}

/// Nature du contenu planifié pour un repas.
enum PlannedMealKind: String, Codable {
    case recipe
    case savedMeal
    /// Exception explicite « rien ce jour-là » : elle masque l'habitude
    /// et l'ancien plan pour ce seul jour, sans les supprimer.
    case cleared
}

/// Contenu planifié pour un repas : instantané indépendant de la recette
/// ou du repas enregistré d'origine. Modifier la recette de base, le
/// repas enregistré ou un autre jour ne change pas ce contenu, et
/// inversement. `macros` est le total planifié pour ce repas.
struct PlannedMeal: Codable {
    var kind: PlannedMealKind
    var recipeID: UUID?
    var savedMealID: UUID?
    var title: String
    var macros: Macros
    /// Instantané de la recette planifiée (portions et ingrédients
    /// éventuellement modifiés pour ce jour). Nil pour un ancien plan
    /// déjeuner/dîner pas encore matérialisé, ou une recette supprimée.
    var recipeOccurrence: RecipeOccurrence?
    /// Copie des aliments du repas enregistré, déjà mise à l'échelle
    /// par `savedMealFactor`.
    var savedMealItems: [SavedMealItem]?
    /// Facteur appliqué au repas enregistré (1 = tel quel).
    var savedMealFactor: Double?

    var isCleared: Bool { kind == .cleared }

    static var cleared: PlannedMeal {
        PlannedMeal(kind: .cleared, recipeID: nil, savedMealID: nil,
                    title: "", macros: Macros(), recipeOccurrence: nil,
                    savedMealItems: nil, savedMealFactor: nil)
    }

    enum CodingKeys: String, CodingKey {
        case kind, recipeID, savedMealID, title, macros
        case recipeOccurrence, savedMealItems, savedMealFactor
    }

    init(kind: PlannedMealKind, recipeID: UUID? = nil, savedMealID: UUID? = nil,
         title: String, macros: Macros, recipeOccurrence: RecipeOccurrence? = nil,
         savedMealItems: [SavedMealItem]? = nil, savedMealFactor: Double? = nil) {
        self.kind = kind
        self.recipeID = recipeID
        self.savedMealID = savedMealID
        self.title = title
        self.macros = macros
        self.recipeOccurrence = recipeOccurrence
        self.savedMealItems = savedMealItems
        self.savedMealFactor = savedMealFactor
    }

    /// Décodage défensif : chaque champ absent ou illisible retombe sur
    /// une valeur neutre au lieu de faire échouer tout le fichier.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func opt<T: Decodable>(_ type: T.Type, _ key: CodingKeys) -> T? {
            (try? c.decodeIfPresent(type, forKey: key)) ?? nil
        }
        recipeID = opt(UUID.self, .recipeID)
        savedMealID = opt(UUID.self, .savedMealID)
        title = opt(String.self, .title) ?? ""
        macros = opt(Macros.self, .macros) ?? Macros()
        recipeOccurrence = opt(RecipeOccurrence.self, .recipeOccurrence)
        savedMealItems = opt([SavedMealItem].self, .savedMealItems)
        savedMealFactor = opt(Double.self, .savedMealFactor)
        if let k = opt(PlannedMealKind.self, .kind) {
            kind = k
        } else if recipeOccurrence != nil || recipeID != nil {
            kind = .recipe
        } else if savedMealItems != nil || savedMealID != nil {
            kind = .savedMeal
        } else {
            kind = .cleared
        }
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(kind, forKey: .kind)
        try c.encodeIfPresent(recipeID, forKey: .recipeID)
        try c.encodeIfPresent(savedMealID, forKey: .savedMealID)
        try c.encode(title, forKey: .title)
        try c.encode(macros, forKey: .macros)
        try c.encodeIfPresent(recipeOccurrence, forKey: .recipeOccurrence)
        try c.encodeIfPresent(savedMealItems, forKey: .savedMealItems)
        try c.encodeIfPresent(savedMealFactor, forKey: .savedMealFactor)
    }
}

/// Habitude récurrente pour un repas (petit déjeuner ou collation) :
/// un contenu et les jours de semaine où il s'applique (0 = lundi).
struct PlannedTemplate: Codable {
    var content: PlannedMeal
    var weekdays: [Int]

    enum CodingKeys: String, CodingKey { case content, weekdays }

    init(content: PlannedMeal, weekdays: [Int]) {
        self.content = content
        self.weekdays = Self.cleaned(weekdays)
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        content = ((try? c.decodeIfPresent(PlannedMeal.self, forKey: .content)) ?? nil) ?? .cleared
        weekdays = Self.cleaned(((try? c.decodeIfPresent([Int].self, forKey: .weekdays)) ?? nil) ?? [])
    }

    func encode(to encoder: Encoder) throws {
        var c = encoder.container(keyedBy: CodingKeys.self)
        try c.encode(content, forKey: .content)
        try c.encode(weekdays, forKey: .weekdays)
    }

    static func cleaned(_ days: [Int]) -> [Int] {
        Array(Set(days.filter { (0...6).contains($0) })).sorted()
    }
}

struct PlannerData: Codable {
    /// 7 emplacements, index 0 = lundi, 6 = dimanche.
    /// Ancien format déjeuner/dîner, conservé tel quel.
    var days: [PlannerSlot]
    /// Lignes de courses cochées, clé = ingrédient normalisé (minuscules, espaces rognés).
    var checked: [String: Bool]
    /// Mode par emplacement « jour-repas » : true = Restes, false = Je cuisine.
    /// Absent = automatique (voir PlannerStore.isLeftovers).
    var leftovers: [String: Bool] = [:]
    /// Portions à cuisiner par recette (clé = UUID), pour les courses
    /// du déjeuner et du dîner.
    var servings: [String: Int] = [:]
    /// Exceptions explicites par emplacement « jour-meal »
    /// (jour 0 = lundi), y compris les emplacements effacés
    /// (`kind == .cleared`). Une exception prime sur l'habitude et
    /// sur l'ancien plan, pour ce seul jour.
    var planned: [String: PlannedMeal] = [:]
    /// Habitudes récurrentes par repas, clé = meal (« breakfast »…).
    var templates: [String: PlannedTemplate] = [:]
    /// Inclure le petit déjeuner planifié dans les courses.
    /// Désactivé par défaut : la programmation et les objectifs
    /// restent inchangés, seuls les ingrédients sont absents.
    var includeBreakfastShopping: Bool = false
    /// Inclure la collation planifiée dans les courses.
    var includeSnackShopping: Bool = false
    /// Entrées du journal créées par « J'ai mangé ça », par
    /// emplacement « jour-meal » : sert à ne pas ajouter deux fois
    /// le même repas planifié.
    var validatedEntryIDs: [String: [UUID]] = [:]

    init() {
        days = Array(repeating: PlannerSlot(), count: 7)
        checked = [:]
    }

    enum CodingKeys: String, CodingKey {
        case days, checked, leftovers, servings
        case planned, templates
        case includeBreakfastShopping, includeSnackShopping
        case validatedEntryIDs
    }

    /// Lecture défensive : un fichier ancien ou incomplet se charge
    /// quand même, chaque nouveau champ retombant sur son défaut.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        func opt<T: Decodable>(_ type: T.Type, _ key: CodingKeys) -> T? {
            (try? c.decodeIfPresent(type, forKey: key)) ?? nil
        }
        var d = opt([PlannerSlot].self, .days) ?? []
        if d.count < 7 { d += Array(repeating: PlannerSlot(), count: 7 - d.count) }
        if d.count > 7 { d = Array(d.prefix(7)) }
        days = d
        checked = opt([String: Bool].self, .checked) ?? [:]
        leftovers = opt([String: Bool].self, .leftovers) ?? [:]
        servings = opt([String: Int].self, .servings) ?? [:]
        planned = opt([String: PlannedMeal].self, .planned) ?? [:]
        templates = opt([String: PlannedTemplate].self, .templates) ?? [:]
        includeBreakfastShopping = opt(Bool.self, .includeBreakfastShopping) ?? false
        includeSnackShopping = opt(Bool.self, .includeSnackShopping) ?? false
        validatedEntryIDs = opt([String: [UUID]].self, .validatedEntryIDs) ?? [:]
    }
}

final class PlannerStore: ObservableObject {
    @Published var data = PlannerData()
    private static let url = URL.documentsDirectory.appending(path: "planner.json")

    init() { load() }

    func load() {
        guard let d = try? Data(contentsOf: Self.url) else { return }
        if let decoded = try? JSONDecoder().decode(PlannerData.self, from: d) {
            data = decoded
        } else {
            // Fichier illisible : copie de secours avant tout
            // écrasement, jamais de perte silencieuse du plan.
            let backup = URL.documentsDirectory.appending(path: "planner-illisible.json")
            try? d.write(to: backup, options: .atomic)
        }
    }

    func save() {
        // Sauvegarde de la version précédente avant écrasement.
        if let previous = try? Data(contentsOf: Self.url) {
            let backup = URL.documentsDirectory.appending(path: "planner-backup.json")
            try? previous.write(to: backup, options: .atomic)
        }
        if let d = try? JSONEncoder().encode(data) { try? d.write(to: Self.url, options: .atomic) }
    }

    /// Lundi de la semaine en cours.
    static func weekStart() -> Date {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let weekday = cal.component(.weekday, from: today) // 1 = dimanche
        let offset = (weekday + 5) % 7 // lundi = 0
        return cal.date(byAdding: .day, value: -offset, to: today) ?? today
    }

    /// Date du jour `day` (0 = lundi, 6 = dimanche) de la semaine en cours.
    static func date(for day: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: day, to: weekStart()) ?? weekStart()
    }

    static func slotKey(day: Int, meal: Meal) -> String { "\(day)-\(meal.rawValue)" }

    /// Clé de validation datée par semaine (lundi ISO + emplacement) :
    /// la même habitude la semaine suivante n'est pas « déjà ajoutée »
    /// parce que l'entrée de la semaine précédente existe encore.
    static func validatedKey(day: Int, meal: Meal) -> String {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return "\(f.string(from: weekStart()))|\(slotKey(day: day, meal: meal))"
    }

    /// Efface la validation d'un emplacement, clé datée et ancienne
    /// clé non datée (fichiers d'avant ce correctif).
    func clearValidated(day: Int, meal: Meal) {
        data.validatedEntryIDs[Self.validatedKey(day: day, meal: meal)] = nil
        data.validatedEntryIDs[Self.slotKey(day: day, meal: meal)] = nil
    }

    // MARK: Ancien plan déjeuner/dîner (lecture seule ici)

    func recipeID(day: Int, meal: Meal) -> UUID? {
        guard data.days.indices.contains(day) else { return nil }
        return data.days[day].id(for: meal)
    }

    /// Écriture de l'ancien format, conservée pour compatibilité.
    /// Le nouvel écran passe par les exceptions (`setException`),
    /// qui ne touchent pas à l'ancien plan.
    func setRecipe(_ id: UUID?, day: Int, meal: Meal) {
        guard data.days.indices.contains(day) else { return }
        if meal == .lunch { data.days[day].lunch = id }
        else if meal == .dinner { data.days[day].dinner = id }
        save()
    }

    // MARK: Exceptions et habitudes

    /// Exception explicite pour cet emplacement, si elle existe
    /// (y compris une exception effacée).
    func exception(day: Int, meal: Meal) -> PlannedMeal? {
        data.planned[Self.slotKey(day: day, meal: meal)]
    }

    /// Pose une exception pour ce seul jour : le contenu planifié
    /// change, donc une éventuelle validation « J'ai mangé ça »
    /// précédente est réinitialisée pour cet emplacement.
    func setException(_ content: PlannedMeal, day: Int, meal: Meal) {
        let key = Self.slotKey(day: day, meal: meal)
        // Ré-enregistrer le même contenu (ouvrir « Modifier pour ce
        // repas » puis Enregistrer sans changement) ne doit pas faire
        // réapparaître « J'ai mangé ça » et créer un doublon journal.
        let previous = data.planned[key]
            ?? template(for: meal).flatMap { $0.weekdays.contains(day) ? $0.content : nil }
        data.planned[key] = content
        if !Self.sameContent(previous, content) {
            clearValidated(day: day, meal: meal)
            // Nouveau contenu : l'ancien choix Je cuisine/Restes ne
            // doit pas le faire disparaître des courses en silence.
            data.leftovers[key] = nil
        }
        save()
    }

    /// Retire le contenu planifié de ce jour : exception effacée,
    /// l'habitude et l'ancien plan restent intacts pour les autres jours.
    func clearSlot(day: Int, meal: Meal) {
        setException(.cleared, day: day, meal: meal)
    }

    /// Supprime l'exception : l'emplacement retombe sur l'habitude
    /// du jour, sinon sur l'ancien plan déjeuner/dîner.
    func removeException(day: Int, meal: Meal) {
        let key = Self.slotKey(day: day, meal: meal)
        data.planned[key] = nil
        clearValidated(day: day, meal: meal)
        data.leftovers[key] = nil
        save()
    }

    func template(for meal: Meal) -> PlannedTemplate? {
        data.templates[meal.rawValue]
    }

    /// Applique une habitude : elle remplace les exceptions des
    /// seuls jours choisis (ces jours suivent l'habitude), les
    /// exceptions des autres jours sont conservées. Les validations
    /// des emplacements dont le contenu change sont réinitialisées.
    func applyTemplate(_ template: PlannedTemplate, for meal: Meal) {
        let previous = data.templates[meal.rawValue]
        let contentChanged = !Self.sameContent(previous?.content, template.content)
        data.templates[meal.rawValue] = template
        for day in 0..<7 {
            let key = Self.slotKey(day: day, meal: meal)
            if template.weekdays.contains(day) {
                if let exception = data.planned[key] {
                    data.planned[key] = nil
                    if !Self.sameContent(exception, template.content) {
                        clearValidated(day: day, meal: meal)
                        data.leftovers[key] = nil
                    }
                } else if contentChanged || previous == nil
                            || !(previous?.weekdays.contains(day) ?? false) {
                    // Nouveau contenu d'habitude, ou jour qui passe de
                    // « rien / ancien plan » à l'habitude.
                    clearValidated(day: day, meal: meal)
                    data.leftovers[key] = nil
                }
            } else if previous?.weekdays.contains(day) == true, data.planned[key] == nil {
                // Le jour sort de l'habitude : son contenu change.
                clearValidated(day: day, meal: meal)
                data.leftovers[key] = nil
            }
        }
        save()
    }

    /// Égalité de deux contenus planifiés, via leur forme persistée
    /// (les aliments d'un repas enregistré ne sont pas Equatable).
    static func sameContent(_ a: PlannedMeal?, _ b: PlannedMeal?) -> Bool {
        guard let a, let b else { return a == nil && b == nil }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let da = try? encoder.encode(a), let db = try? encoder.encode(b) else { return false }
        return da == db
    }

    /// Signature stable du contenu planifié (forme persistée),
    /// pour distinguer deux occurrences modifiées d'une même recette.
    static func contentSignature(_ content: PlannedMeal) -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        guard let data = try? encoder.encode(content) else { return content.title }
        return data.base64EncodedString()
    }

    /// Retire l'habitude : les exceptions déjà posées restent,
    /// les jours qui suivaient l'habitude redeviennent libres
    /// (ou reviennent à l'ancien plan pour déjeuner/dîner).
    func removeTemplate(for meal: Meal) {
        guard let previous = data.templates[meal.rawValue] else { return }
        data.templates[meal.rawValue] = nil
        for day in previous.weekdays {
            let key = Self.slotKey(day: day, meal: meal)
            if data.planned[key] == nil {
                clearValidated(day: day, meal: meal)
                data.leftovers[key] = nil
            }
        }
        save()
    }

    // MARK: Validation « J'ai mangé ça »

    func validatedIDs(day: Int, meal: Meal) -> [UUID] {
        // Clé datée de la semaine en cours ; repli ancienne clé non
        // datée pour les fichiers existants (isValidated vérifie en
        // plus la date de l'entrée, donc pas de blocage la semaine
        // suivante).
        data.validatedEntryIDs[Self.validatedKey(day: day, meal: meal)]
            ?? data.validatedEntryIDs[Self.slotKey(day: day, meal: meal)]
            ?? []
    }

    func markValidated(day: Int, meal: Meal, entryIDs: [UUID]) {
        data.validatedEntryIDs[Self.validatedKey(day: day, meal: meal)] = entryIDs
        data.validatedEntryIDs[Self.slotKey(day: day, meal: meal)] = nil
        save()
    }

    // MARK: Courses petit déjeuner / collation

    func setIncludeBreakfastShopping(_ on: Bool) {
        data.includeBreakfastShopping = on
        save()
    }

    func setIncludeSnackShopping(_ on: Bool) {
        data.includeSnackShopping = on
        save()
    }

    // MARK: Je cuisine / Restes

    /// Identité du contenu effectif d'un emplacement, pour regrouper
    /// les occurrences d'une même recette ou d'un même repas
    /// enregistré dans la semaine. Nil si rien n'est planifié.
    func contentKey(day: Int, meal: Meal) -> String? {
        func key(of content: PlannedMeal) -> String? {
            if content.isCleared { return nil }
            // Même recette mais occurrence modifiée différemment
            // (saumon au lieu du poulet) = contenu différent pour
            // Je cuisine/Restes et les courses.
            let signature = Self.contentSignature(content)
            if let id = content.recipeID { return "recette-\(id.uuidString)-\(signature)" }
            if let id = content.savedMealID { return "repas-\(id.uuidString)-\(signature)" }
            return content.title.isEmpty ? nil : "titre-\(content.title.lowercased())-\(signature)"
        }
        if let e = exception(day: day, meal: meal) { return key(of: e) }
        if let t = template(for: meal), t.weekdays.contains(day) { return key(of: t.content) }
        if let id = recipeID(day: day, meal: meal) { return "recette-\(id.uuidString)" }
        return nil
    }

    /// Vrai si l'emplacement est en mode Restes : choix manuel, sinon
    /// automatique. Déjeuner/dîner : première occurrence du même
    /// contenu dans la semaine = Je cuisine, suivantes = Restes
    /// (comportement historique). Petit déjeuner/collation : chaque
    /// occurrence est « Je cuisine » par défaut, car le repas est
    /// consommé chaque jour ; bascule manuelle en Restes possible.
    func isLeftovers(day: Int, meal: Meal,
                     activeMeals: [Meal] = [.lunch, .dinner]) -> Bool {
        if let manual = data.leftovers[Self.slotKey(day: day, meal: meal)] { return manual }
        if meal == .breakfast || meal == .snack { return false }
        guard let key = contentKey(day: day, meal: meal) else { return false }
        // Première occurrence du même contenu parmi les repas
        // ACTIFS seulement (un déjeuner désactivé ne met pas le
        // dîner en Restes), en sautant les occurrences mises
        // manuellement en Restes : il reste toujours un
        // « Je cuisine » qui génère les courses.
        for d in 0..<7 {
            for m in [Meal.lunch, Meal.dinner] where activeMeals.contains(m) {
                guard contentKey(day: d, meal: m) == key else { continue }
                if data.leftovers[Self.slotKey(day: d, meal: m)] == true { continue }
                return !(d == day && m == meal)
            }
        }
        return false
    }

    func toggleLeftovers(day: Int, meal: Meal, activeMeals: [Meal] = [.lunch, .dinner]) {
        data.leftovers[Self.slotKey(day: day, meal: meal)] =
            !isLeftovers(day: day, meal: meal, activeMeals: activeMeals)
        save()
    }

    func servings(for recipe: Recipe) -> Int {
        data.servings[recipe.id.uuidString] ?? recipe.servings
    }

    func setServings(_ n: Int, for recipe: Recipe) {
        data.servings[recipe.id.uuidString] = min(max(n, 1), 50)
        save()
    }

    func toggleChecked(_ key: String) {
        data.checked[key] = !(data.checked[key] ?? false)
        save()
    }

    func clearChecked() { data.checked = [:]; save() }
}

/// Emplacement à remplir : un jour (0 = lundi) + un repas.
struct Slot: Identifiable, Hashable {
    let day: Int
    let meal: Meal
    var id: String { "\(day)-\(meal.rawValue)" }
}

/// Choix du contenu d'une habitude pour un repas.
struct HabitSlot: Identifiable {
    let meal: Meal
    var id: String { meal.rawValue }
}

/// Édition de la recette planifiée d'un emplacement : l'éditeur
/// travaille sur une copie indépendante, l'enregistrement pose une
/// exception pour ce seul jour.
struct OccurrenceEdit: Identifiable {
    let day: Int
    let meal: Meal
    let occurrence: RecipeOccurrence
    var id: String { "\(day)-\(meal.rawValue)" }
}

/// Une ligne de la liste de courses : clé normalisée, affichage final
/// (grammes totaux quand ils sont connus), état coché.
struct ShoppingItem {
    let key: String
    let display: String
    let checked: Bool
}


/// État d'un indicateur d'objectif. Jamais porté par la couleur
/// seule : chaque état a son icône, son libellé et son écart chiffré.
/// Jetons de la charte uniquement : dans l'objectif = primary,
/// manque = amber, au-dessus = coral, à compléter = neutre muted.
enum GoalStatusKind {
    case incomplete
    case inGoal
    case missing
    case above

    var token: Color {
        switch self {
        case .incomplete: return Palette.muted
        case .inGoal: return Palette.primary
        case .missing: return Palette.amber
        case .above: return Palette.coral
        }
    }

    var icon: String {
        switch self {
        case .incomplete: return "circle.dashed"
        case .inGoal: return "checkmark.circle.fill"
        case .missing: return "arrow.down.circle.fill"
        case .above: return "arrow.up.circle.fill"
        }
    }
}

/// Verdict chiffré d'un indicateur : état + libellé complet
/// (« Il manque 7 g », « 9 g au-dessus », « Dans l'objectif · écart 30 kcal »).
struct GoalAssessment {
    let kind: GoalStatusKind
    let label: String
}

/// Chip de statut : fond pastel du jeton (14 % sur blanc), texte
/// toujours encre, icône dans le jeton. `identityColor` ajoute une
/// pastille d'identité macro (protéines corail, lipides ambre,
/// glucides sarcelle) sans la confondre avec la couleur de statut.
struct GoalStatusChip: View {
    let assessment: GoalAssessment
    var identityColor: Color? = nil

    var body: some View {
        HStack(spacing: 5) {
            if let identityColor {
                Circle().fill(identityColor).frame(width: 8, height: 8)
            }
            Image(systemName: assessment.kind.icon)
                .font(.inter(.caption, .semibold))
                .foregroundStyle(assessment.kind.token)
            Text(assessment.label)
                .font(.inter(.caption, .semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.85)
        }
        .padding(.horizontal, 10).padding(.vertical, 5)
        .background(assessment.kind.token.opacity(0.14), in: Capsule())
    }
}

/// Mini-chip d'écart compacte : point d'identité macro éventuel,
/// texte court signé (« +63 kcal », « P −6 g »), fond pastel du
/// statut, texte encre. Plusieurs tiennent sur une ligne.
struct MiniDeltaChip: View {
    let kind: GoalStatusKind
    let label: String
    var identityColor: Color? = nil

    var body: some View {
        HStack(spacing: 4) {
            if let identityColor {
                Circle().fill(identityColor).frame(width: 7, height: 7)
            }
            Image(systemName: kind.icon)
                .font(.inter(.caption2, .semibold))
                .foregroundStyle(kind.token)
            Text(label)
                .font(.inter(.caption, .semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(kind.token.opacity(0.14), in: Capsule())
    }
}

/// Petite barre de progression avec zone cible visible : piste
/// encre à 8 %, zone cible primary pastel entre objectif − tolérance
/// et objectif + tolérance, remplissage dans le jeton du statut,
/// marqueur cible net en encre. Aucun texte sur la barre.
struct GoalProgressBar: View {
    let planned: Double
    let goal: Double
    let tolerancePercent: Double
    let kind: GoalStatusKind

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            let upper = max(goal * (1 + tolerancePercent) * 1.15, planned * 1.05, 1)
            // Ratios Double convertis explicitement : CGFloat * Double
            // (variable) n'est pas un opérateur valide.
            let zoneStart = width * CGFloat(min(max(goal * (1 - tolerancePercent) / upper, 0), 1))
            let zoneEnd = width * CGFloat(min(max(goal * (1 + tolerancePercent) / upper, 0), 1))
            let fillEnd = width * CGFloat(min(max(planned / upper, 0), 1))
            let markerX = width * CGFloat(min(max(goal / upper, 0), 1))
            ZStack(alignment: .leading) {
                Capsule().fill(Palette.ink.opacity(0.08)).frame(height: 8)
                Capsule().fill(Palette.primary.opacity(0.16))
                    .frame(width: max(zoneEnd - zoneStart, 0), height: 8)
                    .offset(x: zoneStart)
                Capsule().fill(kind.token.opacity(0.85))
                    .frame(width: max(fillEnd, planned > 0 ? 8 : 0), height: 8)
                Rectangle().fill(Palette.ink)
                    .frame(width: 2, height: 12)
                    .offset(x: min(max(markerX - 1, 0), max(width - 2, 0)))
            }
        }
        .frame(height: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(String(format: String(localized: "Planifié %@ sur un objectif de %@"),
                                   Units.energyText(planned), Units.energyText(goal)))
    }
}

// MARK: - Fabrication des contenus planifiés

/// Ligne macros lisible, grammes toujours : « 650 kcal · P 40 g · L 20 g · G 70 g ».
/// Restant signé objectif − planifié (kcal et macros) : négatif =
/// déjà au-dessus. Macros() borne à zéro, d'où ce texte dédié.
func remainingLineText(goal: Macros, planned: Macros) -> String {
    func signed(_ v: Double) -> String {
        let r = Int(v.rounded())
        return r > 0 ? "+\(r)" : "\(r)"
    }
    let kcal = goal.kcal - planned.kcal
    let kcalText = kcal >= 0 ? Units.energyText(kcal)
        : "-\(Units.energyText(-kcal))"
    return "\(kcalText) · P \(signed(goal.p - planned.p)) g · L \(signed(goal.l - planned.l)) g · G \(signed(goal.g - planned.g)) g"
}

func macroLineText(_ m: Macros) -> String {
    "\(Units.energyText(m.kcal)) · P \(Int(m.p.rounded())) g · L \(Int(m.l.rounded())) g · G \(Int(m.g.rounded())) g"
}

/// Grammes affichés tels quels, jamais convertis en kilos.
func gramsText(_ g: Double) -> String {
    "\(Units.decimal(g, digits: 1)) g"
}

/// Met à l'échelle le nombre en début de détail (« 100 g » × 0,5 → « 50 g »,
/// « 1 portion » × 2 → « 2 portions »). Sans nombre en tête, détail inchangé.
func scaledDetailText(_ detail: String, by ratio: Double) -> String {
    guard ratio != 1, ratio > 0 else { return detail }
    let pattern = #"^(\d+(?:[.,]\d+)?)"#
    guard let regex = try? NSRegularExpression(pattern: pattern),
          let match = regex.firstMatch(in: detail, range: NSRange(detail.startIndex..., in: detail)),
          let range = Range(match.range, in: detail),
          let value = Double(String(detail[range]).replacingOccurrences(of: ",", with: ".")) else {
        return detail
    }
    let scaled = value * ratio
    var rest = String(detail[range.upperBound...])
    if rest.trimmingCharacters(in: .whitespaces) == "portion", scaled != 1 {
        rest = rest.replacingOccurrences(of: "portion", with: "portions")
    } else if rest.trimmingCharacters(in: .whitespaces) == "portions", scaled == 1 {
        rest = rest.replacingOccurrences(of: "portions", with: "portion")
    }
    return Units.decimal(scaled, digits: 1) + rest
}

/// Copie mise à l'échelle des aliments d'un repas enregistré : macros,
/// grammes et détail suivent le facteur, l'original n'est pas touché.
/// Un aliment qui est lui-même une recette voit ses portions ajustées.
func scaledSavedItems(_ items: [SavedMealItem], by ratio: Double) -> [SavedMealItem] {
    guard ratio != 1, ratio > 0 else { return items }
    return items.map { item in
        var copy = item
        copy.m = item.m.scaled(ratio)
        copy.portionGrams = item.portionGrams.map { $0 * ratio }
        copy.detail = scaledDetailText(item.detail, by: ratio)
        if var occurrence = item.recipeOccurrence {
            occurrence.setPortions(occurrence.portions * ratio)
            copy.recipeOccurrence = occurrence
            copy.m = occurrence.totalMacros
        }
        return copy
    }
}

/// Contenu planifié depuis une recette : instantané indépendant créé
/// pour le jour et le repas visés, aux portions choisies.
func plannedMeal(from recipe: Recipe, portions: Double, date: Date, meal: Meal, store: Store) -> PlannedMeal {
    let entry = store.makeRecipeEntry(recipe: recipe, date: date, meal: meal, portions: portions)
    let occurrence = entry.recipeOccurrence
    return PlannedMeal(kind: .recipe, recipeID: recipe.id,
                       title: occurrence?.title ?? recipe.title,
                       macros: occurrence?.totalMacros ?? entry.m,
                       recipeOccurrence: occurrence)
}

/// Contenu planifié depuis un repas enregistré : copie des aliments,
/// mise à l'échelle par le facteur choisi.
func plannedMeal(from savedMeal: SavedMeal, factor: Double) -> PlannedMeal {
    let items = scaledSavedItems(savedMeal.items, by: factor)
    return PlannedMeal(kind: .savedMeal, savedMealID: savedMeal.id,
                       title: savedMeal.name,
                       macros: items.reduce(Macros()) { $0 + $1.m },
                       savedMealItems: items,
                       savedMealFactor: factor)
}

struct PlannerView: View {
    @Environment(Store.self) var store
    @EnvironmentObject private var planner: PlannerStore
    @State private var picking: Slot?
    @State private var pickingHabit: HabitSlot?
    @State private var editingOccurrence: OccurrenceEdit?
    /// Contenu d'habitude choisi mais pas encore appliqué, par repas.
    @State private var habitDraftContent: [Meal: PlannedMeal] = [:]
    /// Jours cochés pour l'habitude en cours d'édition, par repas.
    @State private var habitDraftWeekdays: [Meal: [Int]] = [:]
    @State private var weekDetailsExpanded = false
    @State private var expandedDays: Set<Int> = []
    @State private var sendMessage: String?
    @State private var sending = false
    /// Rafraîchit l'écran quand les repas actifs changent dans Répartition.
    @AppStorage(MealPlan.versionKey) private var mealPlanVersion = 0

    /// Repas affichés : seuls les repas actifs du plan de repas.
    /// Petit déjeuner et collation n'apparaissent que s'ils sont activés.
    var activeMeals: [Meal] {
        _ = mealPlanVersion
        return MealPlan.activeMeals(fasting: store.fasting)
    }

    /// Objectif du repas : part de l'objectif du jour selon la répartition.
    func goal(for meal: Meal) -> Macros {
        store.goal.scaled(meal.share(among: activeMeals))
    }

    /// Contenu effectif d'un emplacement : exception explicite si elle
    /// existe (effacée = rien), sinon habitude si le jour est choisi,
    /// sinon ancien plan déjeuner/dîner lu tel quel.
    func effective(day: Int, meal: Meal) -> PlannedMeal? {
        if let exception = planner.exception(day: day, meal: meal) {
            return exception.isCleared ? nil : exception
        }
        if let template = planner.template(for: meal), template.weekdays.contains(day) {
            return template.content.isCleared ? nil : template.content
        }
        if let id = planner.recipeID(day: day, meal: meal) {
            if let recipe = store.recipes.first(where: { $0.id == id }) {
                return PlannedMeal(kind: .recipe, recipeID: id,
                                   title: recipe.title, macros: recipe.m)
            }
            return PlannedMeal(kind: .recipe, recipeID: id,
                               title: String(localized: "Recette supprimée"),
                               macros: Macros())
        }
        return nil
    }

    /// Instantané de recette d'un contenu planifié, matérialisé à la
    /// demande pour un ancien plan déjeuner/dîner (1 portion).
    func occurrence(for planned: PlannedMeal, day: Int, meal: Meal) -> RecipeOccurrence? {
        if let occurrence = planned.recipeOccurrence { return occurrence }
        guard planned.kind == .recipe, let id = planned.recipeID,
              let recipe = store.recipes.first(where: { $0.id == id }) else { return nil }
        return store.makeRecipeEntry(recipe: recipe, date: PlannerStore.date(for: day),
                                     meal: meal, portions: 1).recipeOccurrence
    }

    func plannedMacros(day: Int) -> Macros {
        activeMeals.reduce(Macros()) { $0 + (effective(day: day, meal: $1)?.macros ?? Macros()) }
    }

    var weekPlannedMacros: Macros {
        (0..<7).reduce(Macros()) { $0 + plannedMacros(day: $1) }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    weekSummarySection
                    if store.recipes.isEmpty && store.savedMeals.isEmpty {
                        card {
                            Text("Ajoutez d’abord des recettes dans l’onglet Recettes ou enregistrez un repas, puis revenez ici planifier votre semaine.")
                                .foregroundStyle(Palette.muted)
                        }
                    }
                    ForEach(0..<7, id: \.self) { day in
                        card(spacing: 8, padding: 16) {
                            dayHeader(day: day)
                            ForEach(activeMeals) { meal in
                                slotRow(day: day, meal: meal)
                            }
                            if expandedDays.contains(day) {
                                dayDetails(day: day)
                            }
                        }
                    }
                    habitsSection
                    shoppingSection
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Palette.cream)
            .navigationTitle("Semaine")
            .sheet(item: $picking) { slot in
                PlannedContentPickerSheet(
                    title: "\(frDate(PlannerStore.date(for: slot.day), "EEEE")) — \(slot.meal.title)",
                    meal: slot.meal,
                    date: PlannerStore.date(for: slot.day),
                    canClear: effective(day: slot.day, meal: slot.meal) != nil,
                    canRevert: planner.exception(day: slot.day, meal: slot.meal) != nil
                        && (planner.recipeID(day: slot.day, meal: slot.meal) != nil
                            || (planner.template(for: slot.meal)?.weekdays.contains(slot.day) ?? false)),
                    revertLabel: planner.recipeID(day: slot.day, meal: slot.meal) != nil
                        ? String(localized: "Revenir au plan d’origine")
                        : String(localized: "Revenir à l’habitude"),
                    onPick: { content in
                        planner.setException(content, day: slot.day, meal: slot.meal)
                    },
                    onClear: { planner.clearSlot(day: slot.day, meal: slot.meal) },
                    onRevert: { planner.removeException(day: slot.day, meal: slot.meal) })
            }
            .sheet(item: $pickingHabit) { habit in
                PlannedContentPickerSheet(
                    title: String(format: String(localized: "Habitude — %@"), habit.meal.title),
                    meal: habit.meal,
                    date: Date(),
                    canClear: false,
                    canRevert: false,
                    revertLabel: String(localized: "Revenir au plan d’origine"),
                    onPick: { content in habitDraftContent[habit.meal] = content },
                    onClear: {},
                    onRevert: {})
            }
            .sheet(item: $editingOccurrence) { edit in
                PlannedRecipeOccurrenceEditorView(occurrence: edit.occurrence) { updated in
                    // Substitution pour ce seul jour : exception, sans
                    // toucher la recette de base, l'habitude ni les autres jours.
                    planner.setException(
                        PlannedMeal(kind: .recipe,
                                    recipeID: updated.recipeID
                                        ?? effective(day: edit.day, meal: edit.meal)?.recipeID,
                                    title: updated.title,
                                    macros: updated.totalMacros,
                                    recipeOccurrence: updated),
                        day: edit.day, meal: edit.meal)
                    editingOccurrence = nil
                }
            }
            .alert("Liste de courses", isPresented: Binding(get: { sendMessage != nil }, set: { if !$0 { sendMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(sendMessage ?? "")
            }
        }
    }

    // MARK: Cartes et indicateurs d'objectif

    /// Carte blanche de la charte : rayon 24, padding 18, ombre très
    /// légère en encre, sur fond crème.
    func card<Content: View>(spacing: CGFloat = 12, padding: CGFloat = 18,
                             @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: spacing) { content() }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(padding)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Palette.ink.opacity(0.05), radius: 8, x: 0, y: 2)
    }

    func cardTitle(_ title: String) -> some View {
        Text(title)
            .font(.inter(.headline, .semibold))
            .foregroundStyle(Palette.ink)
    }

    func cardDivider() -> some View {
        Rectangle().fill(Palette.ink.opacity(0.08)).frame(height: 1)
    }

    /// Pastille d'identité d'un repas : icône dans la teinte du repas
    /// en pastel, jamais en fond plein sous du texte.
    func mealPastille(_ meal: Meal) -> some View {
        Image(systemName: meal.icon)
            .font(.inter(.subheadline, .semibold))
            .foregroundStyle(meal.color)
            .frame(width: 28, height: 28)
            .background(Palette.mealTint(meal).opacity(0.16), in: Circle())
    }

    /// Journée complète : tous les repas actifs sont planifiés.
    /// Tant qu'un repas actif est vide, l'état reste neutre
    /// « À compléter », sans jugement manque/dépassement.
    func isDayComplete(_ day: Int) -> Bool {
        // Contenu présent ET valide : une recette supprimée ou un
        // repas enregistré vide ne rend pas la journée « complète ».
        activeMeals.allSatisfy { meal in
            guard let planned = effective(day: day, meal: meal) else { return false }
            return canValidate(planned)
        }
    }

    var isWeekComplete: Bool {
        (0..<7).allSatisfy { isDayComplete($0) }
    }

    /// Indicateur calories. Tolérances : ±5 % pour une journée et
    /// pour la moyenne de la semaine, ±10 % pour un repas.
    /// Incomplet : état neutre avec le reste à placer chiffré
    /// (`incompleteRemaining` permet le total semaine plutôt que la
    /// moyenne) ; complet : dans l'objectif / il manque / au-dessus,
    /// toujours avec l'écart chiffré.
    func kcalAssessment(planned: Double, goal: Double, tolerancePercent: Double,
                        isComplete: Bool, incompleteVerb: String,
                        incompleteRemaining: Double? = nil) -> GoalAssessment {
        let diff = planned - goal
        if !isComplete {
            let remaining = incompleteRemaining ?? -diff
            if remaining > 0 {
                return GoalAssessment(kind: .incomplete, label: String(
                    format: String(localized: "%@ — reste %@ à placer"),
                    incompleteVerb, Units.energyText(remaining)))
            }
            if remaining < 0 {
                return GoalAssessment(kind: .incomplete, label: String(
                    format: String(localized: "%@ — déjà %@ au-dessus"),
                    incompleteVerb, Units.energyText(-remaining)))
            }
            return GoalAssessment(kind: .incomplete, label: String(
                format: String(localized: "%@ — objectif déjà atteint"), incompleteVerb))
        }
        if abs(diff) <= goal * tolerancePercent {
            return GoalAssessment(kind: .inGoal, label: String(
                format: String(localized: "Dans l’objectif · écart %@"),
                Units.energyText(abs(diff))))
        }
        if diff < 0 {
            return GoalAssessment(kind: .missing, label: String(
                format: String(localized: "Il manque %@"), Units.energyText(-diff)))
        }
        return GoalAssessment(kind: .above, label: String(
            format: String(localized: "%@ au-dessus"), Units.energyText(diff)))
    }

    /// Indicateur d'une macro en grammes. Protéines : objectif
    /// minimum, au-dessus n'est jamais « trop ». Lipides/glucides :
    /// tolérance symétrique. L'écart toléré est le maximum du
    /// pourcentage et du plancher en grammes, pour ne pas alerter
    /// sur de petites cibles.
    func macroAssessment(name: String, planned: Double, goal: Double,
                         tolerancePercent: Double, minimumGrams: Double,
                         isMinimumGoal: Bool) -> GoalAssessment {
        let diff = planned - goal
        let tolerance = max(goal * tolerancePercent, minimumGrams)
        if diff < -tolerance {
            return GoalAssessment(kind: .missing, label: String(
                format: String(localized: "%@ : il manque %lld g"),
                name, Int((-diff).rounded())))
        }
        if !isMinimumGoal, diff > tolerance {
            return GoalAssessment(kind: .above, label: String(
                format: String(localized: "%@ : %lld g au-dessus"),
                name, Int(diff.rounded())))
        }
        if isMinimumGoal, diff >= 0 {
            return GoalAssessment(kind: .inGoal, label: String(
                format: String(localized: "%@ dans l’objectif · +%lld g"),
                name, Int(diff.rounded())))
        }
        return GoalAssessment(kind: .inGoal, label: String(
            format: String(localized: "%@ dans l’objectif · écart %lld g"),
            name, Int(abs(diff).rounded())))
    }

    /// Les trois macros d'une journée (ou d'une moyenne de semaine)
    /// complète, avec pastille d'identité : protéines corail,
    /// lipides ambre, glucides sarcelle. Seuils journée : protéines
    /// manque si écart > max(5 %, 5 g) sous l'objectif minimum ;
    /// lipides/glucides hors tolérance si écart > max(10 %, 5 g).
    func dayMacroAssessments(planned: Macros, goal: Macros)
        -> [(identity: Color, assessment: GoalAssessment)] {
        [
            (Palette.coral, macroAssessment(name: "P", planned: planned.p, goal: goal.p,
                                            tolerancePercent: 0.05, minimumGrams: 5,
                                            isMinimumGoal: true)),
            (Palette.amber, macroAssessment(name: "L", planned: planned.l, goal: goal.l,
                                            tolerancePercent: 0.10, minimumGrams: 5,
                                            isMinimumGoal: false)),
            (Palette.teal, macroAssessment(name: "G", planned: planned.g, goal: goal.g,
                                           tolerancePercent: 0.10, minimumGrams: 5,
                                           isMinimumGoal: false)),
        ]
    }

    /// Macros d'un repas hors tolérance seulement, pour ne pas
    /// surcharger la ligne. Seuils repas : protéines manque si écart
    /// > max(10 %, 5 g) sous l'objectif minimum ; lipides/glucides
    /// hors tolérance si écart > max(15 %, 5 g).
    func mealMacroProblems(planned: Macros, goal: Macros)
        -> [(identity: Color, assessment: GoalAssessment)] {
        let all: [(identity: Color, assessment: GoalAssessment)] = [
            (Palette.coral, macroAssessment(name: "P", planned: planned.p, goal: goal.p,
                                            tolerancePercent: 0.10, minimumGrams: 5,
                                            isMinimumGoal: true)),
            (Palette.amber, macroAssessment(name: "L", planned: planned.l, goal: goal.l,
                                            tolerancePercent: 0.15, minimumGrams: 5,
                                            isMinimumGoal: false)),
            (Palette.teal, macroAssessment(name: "G", planned: planned.g, goal: goal.g,
                                           tolerancePercent: 0.15, minimumGrams: 5,
                                           isMinimumGoal: false)),
        ]
        return all.filter { $0.assessment.kind != .inGoal }
    }

    /// Nombre groupé selon la locale (« 1 308 »), chiffres tabulaires
    /// à l'affichage.
    func groupedNumber(_ value: Double) -> String {
        let f = NumberFormatter()
        f.locale = Locale.current
        f.numberStyle = .decimal
        f.maximumFractionDigits = 0
        f.usesGroupingSeparator = true
        return f.string(from: NSNumber(value: value.rounded())) ?? "\(Int(value.rounded()))"
    }

    /// « 654/592 kcal » (ou kJ selon le réglage d'énergie).
    func energyPairText(planned: Double, goal: Double) -> String {
        "\(groupedNumber(Units.energyValue(planned)))/\(groupedNumber(Units.energyValue(goal))) \(Units.energy)"
    }

    /// Une seule ligne de valeurs : « 654/592 kcal · P 37/43 · L 39/16 · G 36/68 ».
    func compactValuesText(planned: Macros, goal: Macros) -> String {
        "\(energyPairText(planned: planned.kcal, goal: goal.kcal)) · P \(Int(planned.p.rounded()))/\(Int(goal.p.rounded())) · L \(Int(planned.l.rounded()))/\(Int(goal.l.rounded())) · G \(Int(planned.g.rounded()))/\(Int(goal.g.rounded()))"
    }

    /// Ligne objectif d'un repas vide : « Objectif 423 kcal · P 31 · L 12 · G 49 ».
    func objectiveLineText(_ goal: Macros) -> String {
        "\(String(localized: "Objectif")) \(groupedNumber(Units.energyValue(goal.kcal))) \(Units.energy) · P \(Int(goal.p.rounded())) · L \(Int(goal.l.rounded())) · G \(Int(goal.g.rounded()))"
    }

    /// Libellé court d'un statut pour en-tête : l'écart détaillé vit
    /// dans les mini-chips ou les détails dépliés, pas dans l'en-tête.
    func shortAssessment(_ assessment: GoalAssessment) -> GoalAssessment {
        switch assessment.kind {
        case .incomplete:
            return GoalAssessment(kind: .incomplete, label: String(localized: "À compléter"))
        case .inGoal:
            return GoalAssessment(kind: .inGoal, label: String(localized: "Dans l’objectif"))
        case .missing, .above:
            return assessment
        }
    }

    /// Écarts hors cible en mini-chips signées, une ligne qui wrappe :
    /// « +63 kcal · P −6 g · L +23 g · G −32 g ». Tout dans la cible :
    /// une seule mini-chip « Dans l'objectif ». Seuils inchangés :
    /// calories ±tolérance, protéines minimum, lipides/glucides
    /// tolérance symétrique avec plancher en grammes.
    func deltaChips(planned: Macros, goal: Macros, kcalTolerance: Double,
                    proteinTolerance: Double, fatCarbTolerance: Double) -> some View {
        var items: [(identity: Color?, kind: GoalStatusKind, label: String)] = []
        let kcalDiff = planned.kcal - goal.kcal
        if abs(kcalDiff) > goal.kcal * kcalTolerance {
            let sign = kcalDiff > 0 ? "+" : "−"
            items.append((nil, kcalDiff > 0 ? .above : .missing,
                          "\(sign)\(groupedNumber(abs(Units.energyValue(kcalDiff)))) \(Units.energy)"))
        }
        let macros: [(Color, String, Double, Double, Double, Bool)] = [
            (Palette.coral, "P", planned.p, goal.p, proteinTolerance, true),
            (Palette.amber, "L", planned.l, goal.l, fatCarbTolerance, false),
            (Palette.teal, "G", planned.g, goal.g, fatCarbTolerance, false),
        ]
        for (identity, name, value, target, tolerance, isMinimum) in macros {
            let assessment = macroAssessment(name: name, planned: value, goal: target,
                                             tolerancePercent: tolerance, minimumGrams: 5,
                                             isMinimumGoal: isMinimum)
            guard assessment.kind != .inGoal else { continue }
            let diff = Int((value - target).rounded())
            items.append((identity, assessment.kind,
                          "\(name) \(diff > 0 ? "+" : "−")\(abs(diff)) g"))
        }
        return Group {
            if items.isEmpty {
                MiniDeltaChip(kind: .inGoal, label: String(localized: "Dans l’objectif"))
            } else {
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 92), spacing: 6, alignment: .leading)],
                          alignment: .leading, spacing: 6) {
                    ForEach(items.indices, id: \.self) { i in
                        MiniDeltaChip(kind: items[i].kind, label: items[i].label,
                                      identityColor: items[i].identity)
                    }
                }
            }
        }
    }

    // MARK: Résumé de la semaine et totaux du jour

    /// Résumé semaine replié par défaut : une ligne valeurs, petite
    /// barre, chip courte. Moyenne, macros, restant et explication
    /// seulement dans « Détails », dépliable au tap.
    var weekSummarySection: some View {
        let total = weekPlannedMacros
        let average = total.scaled(1.0 / 7.0)
        let weekGoal = store.goal.scaled(7)
        let assessment = kcalAssessment(
            planned: average.kcal, goal: store.goal.kcal, tolerancePercent: 0.05,
            isComplete: isWeekComplete,
            incompleteVerb: String(localized: "À compléter"),
            incompleteRemaining: weekGoal.kcal - total.kcal)
        return card(spacing: 8, padding: 16) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { weekDetailsExpanded.toggle() }
            } label: {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 8) {
                        Text("\(String(localized: "Semaine")) · \(energyPairText(planned: total.kcal, goal: weekGoal.kcal))")
                            .font(.inter(.headline, .semibold).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.75)
                        Spacer(minLength: 4)
                        GoalStatusChip(assessment: shortAssessment(assessment))
                        Image(systemName: weekDetailsExpanded ? "chevron.up" : "chevron.down")
                            .font(.inter(.caption, .semibold))
                            .foregroundStyle(Palette.muted)
                    }
                    GoalProgressBar(planned: total.kcal, goal: weekGoal.kcal,
                                    tolerancePercent: 0.05, kind: assessment.kind)
                    HStack(spacing: 4) {
                        Text("Détails")
                            .font(.inter(.caption, .semibold))
                            .foregroundStyle(Palette.muted)
                        Spacer()
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(String(localized: "Résumé de la semaine"))
            .accessibilityValue(weekDetailsExpanded ? String(localized: "Détails") : shortAssessment(assessment).label)
            if weekDetailsExpanded {
                cardDivider()
                summaryRow(label: String(localized: "Total planifié"), macros: total)
                summaryRow(label: String(localized: "Moyenne par jour"), macros: average)
                summaryRow(label: String(localized: "Objectif de la semaine"), macros: weekGoal)
                Text(String(format: String(localized: "Restant : %@"),
                            remainingLineText(goal: weekGoal, planned: total)))
                    .font(.inter(.caption).monospacedDigit())
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.8)
                if isWeekComplete {
                    deltaChips(planned: average, goal: store.goal, kcalTolerance: 0.05,
                               proteinTolerance: 0.05, fatCarbTolerance: 0.10)
                }
                Text("Le planifié ne compte dans le journal qu’après « J’ai mangé ça ».")
                    .font(.inter(.caption)).foregroundStyle(Palette.muted)
            }
        }
    }

    /// Ligne de détail empilée : libellé muted au-dessus, valeurs en
    /// une ligne tabulaire, aucun retour ligne disgracieux.
    func summaryRow(label: String, macros: Macros) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.inter(.caption, .medium))
                .foregroundStyle(Palette.muted)
            Text(macroLineText(macros))
                .font(.inter(.footnote, .semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
        }
    }

    /// En-tête jour compact : date, « 654 / 1 690 kcal », un seul
    /// chip statut. Tap = détails du jour (valeurs, restant, écarts).
    func dayHeader(day: Int) -> some View {
        let planned = plannedMacros(day: day)
        let dayGoal = activeMeals.reduce(Macros()) { $0 + goal(for: $1) }
        let assessment = kcalAssessment(
            planned: planned.kcal, goal: dayGoal.kcal, tolerancePercent: 0.05,
            isComplete: isDayComplete(day),
            incompleteVerb: String(localized: "À compléter"))
        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                if expandedDays.contains(day) { expandedDays.remove(day) }
                else { expandedDays.insert(day) }
            }
        } label: {
            HStack(spacing: 8) {
                Text("\(frDate(PlannerStore.date(for: day), "EEEE")) \(frDate(PlannerStore.date(for: day), "d MMM"))")
                    .font(.inter(.headline, .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                Spacer(minLength: 4)
                Text(energyPairText(planned: planned.kcal, goal: dayGoal.kcal))
                    .font(.inter(.subheadline, .semibold).monospacedDigit())
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).minimumScaleFactor(0.8)
                GoalStatusChip(assessment: shortAssessment(assessment))
                Image(systemName: expandedDays.contains(day) ? "chevron.up" : "chevron.down")
                    .font(.inter(.caption, .semibold))
                    .foregroundStyle(Palette.muted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Détails du jour dépliés : une ligne valeurs, restant, écarts
    /// en mini-chips si la journée est complète.
    func dayDetails(day: Int) -> some View {
        let planned = plannedMacros(day: day)
        let dayGoal = activeMeals.reduce(Macros()) { $0 + goal(for: $1) }
        return VStack(alignment: .leading, spacing: 6) {
            cardDivider()
            Text(compactValuesText(planned: planned, goal: dayGoal))
                .font(.inter(.footnote, .semibold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.8)
            Text(String(format: String(localized: "Restant : %@"),
                        remainingLineText(goal: dayGoal, planned: planned)))
                .font(.inter(.caption).monospacedDigit())
                .foregroundStyle(Palette.muted)
                .lineLimit(1).minimumScaleFactor(0.8)
            if isDayComplete(day) {
                deltaChips(planned: planned, goal: dayGoal, kcalTolerance: 0.05,
                           proteinTolerance: 0.05, fatCarbTolerance: 0.10)
            }
        }
    }

    // MARK: Ligne d'un repas planifié

    @ViewBuilder
    func slotRow(day: Int, meal: Meal) -> some View {
        let planned = effective(day: day, meal: meal)
        let mealGoal = goal(for: meal)
        let plannedMacros = planned?.macros ?? Macros()
        VStack(alignment: .leading, spacing: 4) {
            Button { picking = Slot(day: day, meal: meal) } label: {
                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        mealPastille(meal)
                        Text(meal.title)
                            .font(.inter(.body, .medium))
                            .foregroundStyle(Palette.ink)
                            .lineLimit(1).minimumScaleFactor(0.85)
                        Spacer(minLength: 4)
                        if planned == nil {
                            Text("Choisir").foregroundStyle(Palette.muted)
                        }
                        Image(systemName: "chevron.right")
                            .font(.inter(.caption, .semibold))
                            .foregroundStyle(Palette.muted)
                    }
                    if let planned {
                        Text(planned.title)
                            .font(.inter(.subheadline, .semibold))
                            .foregroundStyle(planned.recipeOccurrence == nil
                                             && planned.kind == .recipe
                                             && planned.macros.kcal == 0
                                             && store.recipes.first(where: { $0.id == planned.recipeID }) == nil
                                             ? Palette.coral : Palette.ink)
                            .lineLimit(1).truncationMode(.tail)
                            .padding(.leading, 36)
                        Text(compactValuesText(planned: plannedMacros, goal: mealGoal))
                            .font(.inter(.footnote).monospacedDigit())
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.8)
                            .padding(.leading, 36)
                    } else {
                        Text(objectiveLineText(mealGoal))
                            .font(.inter(.footnote).monospacedDigit())
                            .foregroundStyle(Palette.muted)
                            .lineLimit(1).minimumScaleFactor(0.8)
                            .padding(.leading, 36)
                    }
                }
                .contentShape(Rectangle())
            }.buttonStyle(.plain)
            if planned != nil {
                deltaChips(planned: plannedMacros, goal: mealGoal, kcalTolerance: 0.10,
                           proteinTolerance: 0.10, fatCarbTolerance: 0.15)
                    .padding(.leading, 36)
                slotActions(day: day, meal: meal, planned: planned!)
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    func slotActions(day: Int, meal: Meal, planned: PlannedMeal) -> some View {
        let leftovers = planner.isLeftovers(day: day, meal: meal, activeMeals: activeMeals)
        HStack(spacing: 6) {
            Button { planner.toggleLeftovers(day: day, meal: meal, activeMeals: activeMeals) } label: {
                Text(leftovers ? "Restes" : "Je cuisine")
                    .font(.inter(.caption, .semibold))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .padding(.horizontal, 10).frame(minHeight: 32)
                    .background((leftovers ? Palette.lavender : Palette.primary).opacity(0.14), in: Capsule())
                    .foregroundStyle(Palette.ink)
            }.buttonStyle(.plain)
            if planned.kind == .recipe, canValidate(planned) {
                Button {
                    if let occ = occurrence(for: planned, day: day, meal: meal) {
                        editingOccurrence = OccurrenceEdit(day: day, meal: meal, occurrence: occ)
                    }
                } label: {
                    Text("Modifier")
                        .font(.inter(.caption, .semibold))
                        .lineLimit(1).minimumScaleFactor(0.8)
                        .padding(.horizontal, 10).frame(minHeight: 32)
                        .background(Palette.muted.opacity(0.12), in: Capsule())
                        .foregroundStyle(Palette.ink)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Modifier pour ce repas")
            }
            if planned.kind == .savedMeal {
                HStack(spacing: 4) {
                    Text("×\(portionLabel(planned.savedMealFactor ?? 1))")
                        .font(.inter(.caption, .semibold).monospacedDigit())
                        .foregroundStyle(Palette.muted)
                    Stepper("", value: Binding(
                        get: { planned.savedMealFactor ?? 1 },
                        set: { changeSavedFactor(day: day, meal: meal, planned: planned, to: $0) }),
                            in: 0.5...5, step: 0.5)
                        .labelsHidden()
                }
            }
            Spacer()
            validationButton(day: day, meal: meal, planned: planned)
        }
    }

    /// Ajuste le facteur d'un repas enregistré planifié, pour ce seul
    /// jour (exception) : aliments et macros sont remis à l'échelle.
    func changeSavedFactor(day: Int, meal: Meal, planned: PlannedMeal, to newFactor: Double) {
        let oldFactor = planned.savedMealFactor ?? 1
        guard newFactor != oldFactor, oldFactor > 0, let items = planned.savedMealItems else { return }
        var updated = planned
        updated.savedMealItems = scaledSavedItems(items, by: newFactor / oldFactor)
        updated.macros = (updated.savedMealItems ?? []).reduce(Macros()) { $0 + $1.m }
        updated.savedMealFactor = newFactor
        planner.setException(updated, day: day, meal: meal)
    }

    // MARK: Validation « J'ai mangé ça »

    /// Vrai si les entrées créées par la validation existent encore
    /// dans le journal. Supprimées du journal, la revalidation
    /// redevient possible.
    func isValidated(day: Int, meal: Meal) -> Bool {
        let ids = planner.validatedIDs(day: day, meal: meal)
        guard !ids.isEmpty else { return false }
        // L'entrée doit exister ET dater du jour planifié de cette
        // semaine : une validation de la semaine précédente (ancienne
        // clé non datée) ne bloque pas la nouvelle semaine.
        let target = PlannerStore.date(for: day)
        return ids.contains { id in
            store.entries.contains {
                $0.id == id && $0.meal == meal
                    && Calendar.current.isDate($0.date, inSameDayAs: target)
            }
        }
    }

    @ViewBuilder
    func validationButton(day: Int, meal: Meal, planned: PlannedMeal) -> some View {
        if isValidated(day: day, meal: meal) {
            HStack(spacing: 5) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.inter(.caption, .semibold))
                    .foregroundStyle(Palette.primary)
                Text("Ajouté au journal")
                    .font(.inter(.caption, .semibold))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .foregroundStyle(Palette.ink)
            }
            .padding(.horizontal, 10).frame(minHeight: 32)
            .background(Palette.primary.opacity(0.14), in: Capsule())
        } else {
            Button { validate(day: day, meal: meal, planned: planned) } label: {
                Text("J’ai mangé ça")
                    .font(.inter(.caption, .semibold))
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .padding(.horizontal, 10).frame(minHeight: 32)
                    .background(Palette.primary.opacity(0.14), in: Capsule())
                    .foregroundStyle(Palette.ink)
            }
            .buttonStyle(.plain)
            .disabled(!canValidate(planned))
            .opacity(canValidate(planned) ? 1 : 0.4)
        }
    }

    func canValidate(_ planned: PlannedMeal) -> Bool {
        switch planned.kind {
        case .recipe:
            return planned.recipeOccurrence != nil
                || store.recipes.contains { $0.id == planned.recipeID }
        case .savedMeal:
            return !(planned.savedMealItems?.isEmpty ?? true)
        case .cleared:
            return false
        }
    }

    /// Ajoute le contenu planifié au journal, au bon jour et au bon
    /// repas : une entrée avec instantané pour une recette, une
    /// entrée par aliment pour un repas enregistré. Aucun doublon
    /// tant que les entrées créées existent encore.
    func validate(day: Int, meal: Meal, planned: PlannedMeal) {
        guard !isValidated(day: day, meal: meal), canValidate(planned) else { return }
        let base = PlannerStore.date(for: day)
        let date = Calendar.current.date(byAdding: .minute,
                                         value: Int((meal.typicalHour * 60).rounded()),
                                         to: base) ?? base
        var entryIDs: [UUID] = []
        switch planned.kind {
        case .recipe:
            let entry: Entry
            if let occurrence = planned.recipeOccurrence {
                entry = Entry(date: date, meal: meal, name: occurrence.title,
                              detail: occurrence.portions == 1
                                  ? String(localized: "1 portion")
                                  : String(format: String(localized: "%@ portions"),
                                           portionLabel(occurrence.portions)),
                              m: occurrence.totalMacros, source: "Recette",
                              categories: [occurrence.category == "Desserts"
                                           ? "assiette:dessert" : "assiette:preparedMeal"],
                              recipeOccurrence: occurrence)
            } else if let id = planned.recipeID,
                      let recipe = store.recipes.first(where: { $0.id == id }) {
                entry = store.makeRecipeEntry(recipe: recipe, date: date, meal: meal, portions: 1)
            } else {
                return
            }
            store.add(entry)
            entryIDs = [entry.id]
        case .savedMeal:
            guard let items = planned.savedMealItems, !items.isEmpty else { return }
            for item in items {
                let entry = Entry(date: date, meal: meal, name: item.name,
                                  detail: item.detail, m: item.m, source: item.source,
                                  brand: item.brand, categories: item.categories,
                                  portionGrams: item.portionGrams, info: item.info,
                                  recipeOccurrence: item.recipeOccurrence)
                store.add(entry)
                entryIDs.append(entry.id)
            }
        case .cleared:
            return
        }
        planner.markValidated(day: day, meal: meal, entryIDs: entryIDs)
    }

    // MARK: Habitudes petit déjeuner / collation

    @ViewBuilder
    var habitsSection: some View {
        let habitMeals = [Meal.breakfast, Meal.snack].filter { activeMeals.contains($0) }
        if !habitMeals.isEmpty {
            card {
                cardTitle(String(localized: "Habitudes"))
                ForEach(habitMeals) { meal in
                    habitRow(meal: meal)
                }
                Text("Une habitude remplit les jours choisis. Choisir autre chose, modifier ou retirer un jour précis crée une exception pour ce jour seulement, sans changer l’habitude ni les autres jours.")
                    .font(.inter(.caption)).foregroundStyle(Palette.muted)
            }
        }
    }

    func habitWeekdays(for meal: Meal) -> [Int] {
        habitDraftWeekdays[meal] ?? planner.template(for: meal)?.weekdays ?? [0, 1, 2, 3, 4]
    }

    func toggleHabitWeekday(_ day: Int, for meal: Meal) {
        var days = habitWeekdays(for: meal)
        if days.contains(day) {
            days.removeAll { $0 == day }
        } else {
            days.append(day)
        }
        habitDraftWeekdays[meal] = days.sorted()
    }

    @ViewBuilder
    func habitRow(meal: Meal) -> some View {
        let template = planner.template(for: meal)
        let draft = habitDraftContent[meal]
        let content = draft ?? template?.content
        let weekdays = habitWeekdays(for: meal)
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                mealPastille(meal)
                Text(meal.title)
                    .font(.inter(.body, .medium))
                    .foregroundStyle(Palette.ink)
                if draft != nil {
                    Text("À appliquer")
                        .font(.inter(.caption, .semibold))
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Palette.amber.opacity(0.16), in: Capsule())
                        .foregroundStyle(Palette.ink)
                }
                Spacer()
                if content == nil {
                    Text("Aucune habitude").foregroundStyle(Palette.muted)
                }
            }
            if let content {
                Text(content.title)
                    .font(.inter(.subheadline, .semibold))
                    .foregroundStyle(Palette.ink)
                    .lineLimit(1).truncationMode(.tail)
                    .padding(.leading, 36)
                Text(macroLineText(content.macros))
                    .font(.inter(.caption).monospacedDigit())
                    .foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.8)
                    .padding(.leading, 36)
            }
            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { day in
                    let selected = weekdays.contains(day)
                    Button { toggleHabitWeekday(day, for: meal) } label: {
                        Text(frDate(PlannerStore.date(for: day), "EEEEE"))
                            .font(.inter(.caption, .semibold))
                            .foregroundStyle(Palette.ink)
                            .frame(width: 34, height: 30)
                            .background(selected ? Palette.primary.opacity(0.16)
                                                 : Palette.muted.opacity(0.12),
                                        in: Capsule())
                            .overlay(Capsule().stroke(selected ? Palette.primary
                                                               : Palette.ink.opacity(0.08),
                                                      lineWidth: selected ? 1.5 : 1))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(frDate(PlannerStore.date(for: day), "EEEE"))
                    .accessibilityAddTraits(selected ? .isSelected : [])
                }
            }
            HStack(spacing: 12) {
                Button { pickingHabit = HabitSlot(meal: meal) } label: {
                    Text(content == nil ? "Choisir" : "Modifier l’habitude")
                }
                .font(.inter(.subheadline, .semibold))
                .buttonStyle(.plain)
                .foregroundStyle(Palette.ink)
                Button("Appliquer") { applyHabit(meal: meal) }
                    .font(.inter(.subheadline, .semibold))
                    .buttonStyle(.plain)
                    .foregroundStyle(Palette.ink)
                    .disabled(content == nil || weekdays.isEmpty)
                    .opacity(content == nil || weekdays.isEmpty ? 0.4 : 1)
                Spacer()
                if template != nil || draft != nil {
                    Button { removeHabit(meal: meal) } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "trash").foregroundStyle(Palette.coral)
                            Text("Retirer l’habitude").foregroundStyle(Palette.ink)
                        }
                    }
                    .font(.inter(.subheadline))
                    .buttonStyle(.plain)
                }
            }
            Text("Appliquer remplace les exceptions des jours choisis seulement.")
                .font(.inter(.caption)).foregroundStyle(Palette.muted)
        }
        .padding(.vertical, 2)
    }

    func applyHabit(meal: Meal) {
        guard let content = habitDraftContent[meal] ?? planner.template(for: meal)?.content,
              !habitWeekdays(for: meal).isEmpty else { return }
        planner.applyTemplate(PlannedTemplate(content: content, weekdays: habitWeekdays(for: meal)),
                              for: meal)
        habitDraftContent[meal] = nil
        habitDraftWeekdays[meal] = nil
    }

    func removeHabit(meal: Meal) {
        planner.removeTemplate(for: meal)
        habitDraftContent[meal] = nil
        habitDraftWeekdays[meal] = nil
    }

    // MARK: Liste de courses

    /// Le repas entre-t-il dans les courses ? Déjeuner et dîner
    /// toujours (s'ils sont actifs) ; petit déjeuner et collation
    /// seulement si l'interrupteur correspondant est activé.
    func includedInShopping(_ meal: Meal) -> Bool {
        switch meal {
        case .lunch, .dinner: return true
        case .breakfast: return planner.data.includeBreakfastShopping
        case .snack: return planner.data.includeSnackShopping
        }
    }

    func hasPlanned(_ meal: Meal) -> Bool {
        (0..<7).contains { effective(day: $0, meal: meal) != nil }
    }

    var hasAnyPlanned: Bool {
        activeMeals.contains { hasPlanned($0) }
    }

    /// Occurrences à cuisiner : contenu planifié, repas inclus dans
    /// les courses, mode « Je cuisine ». Les Restes ne génèrent pas
    /// de courses.
    var cookOccurrences: [(day: Int, meal: Meal, planned: PlannedMeal)] {
        var out: [(day: Int, meal: Meal, planned: PlannedMeal)] = []
        for day in 0..<7 {
            for meal in activeMeals where includedInShopping(meal) {
                guard let planned = effective(day: day, meal: meal),
                      !planner.isLeftovers(day: day, meal: meal, activeMeals: activeMeals) else { continue }
                out.append((day: day, meal: meal, planned: planned))
            }
        }
        return out
    }

    /// Recettes du déjeuner/dîner à cuisiner cette semaine, une fois
    /// chacune : portions à cuisiner réglables pour les courses.
    var cookRecipes: [Recipe] {
        var seen = Set<UUID>()
        var out: [Recipe] = []
        for occurrence in cookOccurrences where occurrence.meal == .lunch || occurrence.meal == .dinner {
            guard occurrence.planned.kind == .recipe,
                  let id = occurrence.planned.recipeID, !seen.contains(id),
                  let recipe = store.recipes.first(where: { $0.id == id }) else { continue }
            seen.insert(id)
            out.append(recipe)
        }
        return out
    }

    /// Ingrédients agrégés des repas à cuisiner. Les grammes connus
    /// sont additionnés par ingrédient (même petit déjeuner 5 jours
    /// = quantité × 5, affichée en grammes totaux) ; sans grammes
    /// connus, la ligne d'origine est regroupée avec un compteur.
    /// Déjeuner/dîner : une recette à cuisiner ne compte qu'une fois,
    /// aux portions à cuisiner. Petit déjeuner/collation : chaque
    /// occurrence compte, aux quantités planifiées telles quelles.
    var shoppingList: [ShoppingItem] {
        struct Bucket {
            var name: String
            var grams: Double?
            var count: Int
            var savedCount: Int
            var fallback: String?
        }
        var buckets: [String: Bucket] = [:]
        var order: [String] = []

        func normalized(_ text: String) -> String {
            text.lowercased()
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .components(separatedBy: .whitespacesAndNewlines)
                .filter { !$0.isEmpty }
                .joined(separator: " ")
        }
        func add(name: String, grams: Double?, fallback: String, isSavedItem: Bool = false) {
            let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
            let cleanFallback = fallback.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanName.isEmpty || !cleanFallback.isEmpty else { return }
            let key: String
            if grams != nil, !cleanName.isEmpty {
                key = "g-\(normalized(cleanName))"
            } else {
                key = "t-\(normalized(cleanFallback.isEmpty ? cleanName : cleanFallback))"
            }
            if var bucket = buckets[key] {
                if let grams {
                    bucket.grams = (bucket.grams ?? 0) + grams
                }
                bucket.count += 1
                if isSavedItem { bucket.savedCount += 1 }
                buckets[key] = bucket
            } else {
                buckets[key] = Bucket(name: cleanName, grams: grams, count: 1,
                                      savedCount: isSavedItem ? 1 : 0,
                                      fallback: cleanFallback)
                order.append(key)
            }
        }
        func addLine(_ line: String) {
            if let parsed = Self.parseGramsLine(line) {
                add(name: parsed.name, grams: parsed.grams, fallback: line)
            } else {
                add(name: "", grams: nil, fallback: line)
            }
        }
        func addSnapshot(_ snapshot: RecipeOccurrence, factor: Double, cookServings: Int?) {
            for ingredient in snapshot.ingredients {
                let fallback: String
                if factor != 1, let original = ingredient.originalLine, let cookServings {
                    fallback = scaledIngredient(original, from: snapshot.baseServings, to: cookServings)
                } else if ingredient.quantityText.isEmpty {
                    fallback = ingredient.name
                } else if ingredient.quantityText.lowercased().contains(ingredient.name.lowercased()) {
                    fallback = ingredient.quantityText
                } else {
                    fallback = "\(ingredient.name) \(ingredient.quantityText)"
                }
                add(name: ingredient.name,
                    grams: ingredient.grams.map { $0 * factor },
                    fallback: fallback)
            }
        }

        var seenLunchDinnerRecipes = Set<String>()
        for occurrence in cookOccurrences {
            let planned = occurrence.planned
            switch planned.kind {
            case .recipe:
                let isLunchDinner = occurrence.meal == .lunch || occurrence.meal == .dinner
                if isLunchDinner {
                    // Même recette deux fois en « Je cuisine » avec
                    // des occurrences modifiées différentes : les deux
                    // comptent. Contenu strictement identique : une fois.
                    let dedupKey = (planned.recipeID?.uuidString ?? planned.title.lowercased())
                        + "-" + PlannerStore.contentSignature(planned)
                    guard !seenLunchDinnerRecipes.contains(dedupKey) else { continue }
                    seenLunchDinnerRecipes.insert(dedupKey)
                }
                let recipe = planned.recipeID.flatMap { id in
                    store.recipes.first(where: { $0.id == id })
                }
                if let snapshot = planned.recipeOccurrence {
                    if isLunchDinner, let recipe {
                        let cookServings = planner.servings(for: recipe)
                        let factor = Double(cookServings) / max(snapshot.portions, 0.01)
                        addSnapshot(snapshot, factor: factor, cookServings: cookServings)
                    } else {
                        // Petit déjeuner/collation : quantités planifiées telles quelles.
                        addSnapshot(snapshot, factor: 1, cookServings: nil)
                    }
                } else if let recipe {
                    // Ancien plan déjeuner/dîner : lignes d'origine,
                    // mises à l'échelle des portions à cuisiner.
                    let target = isLunchDinner ? planner.servings(for: recipe) : 1
                    for line in recipe.ingredients {
                        addLine(scaledIngredient(line, from: recipe.servings, to: target))
                    }
                }
            case .savedMeal:
                for item in planned.savedMealItems ?? [] {
                    if let snapshot = item.recipeOccurrence {
                        addSnapshot(snapshot, factor: 1, cookServings: nil)
                    } else {
                        let grams = item.portionGrams ?? Self.parseDetailGrams(item.detail)
                        add(name: item.name, grams: grams,
                            fallback: item.detail.isEmpty ? item.name : "\(item.name) (\(item.detail))",
                            isSavedItem: true)
                    }
                }
            case .cleared:
                continue
            }
        }

        return order.map { key in
            let bucket = buckets[key]!
            let display: String
            if let grams = bucket.grams {
                // Grammes déjà agrégés sur toutes les occurrences :
                // pas de « ×N » en plus, il laisserait croire que le
                // total affiché est celui d'une seule occurrence.
                display = "\(bucket.name) : \(gramsText(grams))"
            } else {
                let base = bucket.fallback ?? bucket.name
                display = bucket.count > 1 ? "\(base) ×\(bucket.count)" : base
            }
            return ShoppingItem(key: key, display: display,
                                checked: planner.data.checked[key] ?? false)
        }
    }

    /// « 200 g de riz basmati » → (« riz basmati », 200). Nil si la
    /// ligne ne commence pas par une quantité en grammes.
    static func parseGramsLine(_ line: String) -> (name: String, grams: Double)? {
        let pattern = #"^(\d+(?:[.,]\d+)?)\s*g(?:\s+de\s+|\s+d['’]\s*|\s+)(.+)$"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: line, range: NSRange(line.startIndex..., in: line)),
              let gramsRange = Range(match.range(at: 1), in: line),
              let nameRange = Range(match.range(at: 2), in: line),
              let grams = Double(String(line[gramsRange]).replacingOccurrences(of: ",", with: ".")) else {
            return nil
        }
        let name = String(line[nameRange]).trimmingCharacters(in: .whitespacesAndNewlines)
        return name.isEmpty ? nil : (name: name, grams: grams)
    }

    /// Grammes en tête d'un détail d'aliment (« 100 g », « 100 g · … »).
    static func parseDetailGrams(_ detail: String) -> Double? {
        let pattern = #"^(\d+(?:[.,]\d+)?)\s*g\b"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]),
              let match = regex.firstMatch(in: detail, range: NSRange(detail.startIndex..., in: detail)),
              let range = Range(match.range(at: 1), in: detail) else {
            return nil
        }
        return Double(String(detail[range]).replacingOccurrences(of: ",", with: "."))
    }

    var shoppingSection: some View {
        card {
            cardTitle(String(localized: "Liste de courses"))
            if activeMeals.contains(.breakfast) {
                Toggle("Inclure le petit déjeuner", isOn: Binding(
                    get: { planner.data.includeBreakfastShopping },
                    set: { planner.setIncludeBreakfastShopping($0) }))
                    .font(.inter(.body)).foregroundStyle(Palette.ink)
                    .tint(Palette.primary)
            }
            if activeMeals.contains(.snack) {
                Toggle("Inclure la collation", isOn: Binding(
                    get: { planner.data.includeSnackShopping },
                    set: { planner.setIncludeSnackShopping($0) }))
                    .font(.inter(.body)).foregroundStyle(Palette.ink)
                    .tint(Palette.primary)
            }
            if shoppingList.isEmpty {
                Text(hasAnyPlanned
                     ? "Rien à acheter pour les repas inclus dans les courses."
                     : "Planifiez des recettes pour générer votre liste de courses.")
                    .foregroundStyle(Palette.muted)
            } else {
                ForEach(cookRecipes) { r in
                    Stepper(value: Binding(get: { planner.servings(for: r) },
                                           set: { planner.setServings($0, for: r) }), in: 1...50) {
                        Text("\(r.title) : \(planner.servings(for: r)) portions")
                            .font(.inter(.subheadline).monospacedDigit())
                            .foregroundStyle(Palette.ink)
                    }
                }
                ForEach(shoppingList, id: \.key) { item in
                    Button { planner.toggleChecked(item.key) } label: {
                        HStack {
                            Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(item.checked ? Palette.primary : Palette.muted)
                            Text(item.display)
                                .strikethrough(item.checked)
                                .foregroundStyle(item.checked ? Palette.muted : Palette.ink)
                        }
                    }.buttonStyle(.plain)
                }
                Text("Coché = déjà acheté, non envoyé dans Rappels.")
                    .font(.inter(.caption)).foregroundStyle(Palette.muted)
                if shoppingList.contains(where: { $0.checked }) {
                    Button("Tout décocher") { planner.clearChecked() }
                        .font(.inter(.subheadline, .semibold))
                        .foregroundStyle(Palette.ink)
                }
                Button { Task { await sendToReminders() } } label: {
                    HStack(spacing: 8) {
                        if sending { ProgressView().tint(Palette.primary) }
                        Image(systemName: "list.bullet").foregroundStyle(Palette.primary)
                        Text("Envoyer dans Rappels")
                            .font(.inter(.body, .semibold))
                            .foregroundStyle(Palette.ink)
                    }
                }
                .buttonStyle(.plain)
                .disabled(sending)
            }
        }
    }

    /// Envoie les lignes affichées non cochées dans Rappels,
    /// destination inchangée.
    func sendToReminders() async {
        sending = true
        defer { sending = false }
        let items = shoppingList.filter { !$0.checked }
        guard !items.isEmpty else {
            sendMessage = "Rien à envoyer : la liste est vide ou tout est déjà coché."
            return
        }
        let result = await ShoppingList.sendToReminders(lines: items.map { $0.display })
        sendMessage = result.message
        if result.sent {
            // Lignes envoyées cochées : un second tap ne recrée pas
            // les mêmes rappels. Décocher réautorise un renvoi.
            for item in items where !item.checked {
                planner.toggleChecked(item.key)
            }
        }
    }
}

/// Feuille de choix du contenu planifié : recettes et repas
/// enregistrés, aux portions choisies. Le contenu retenu est un
/// instantané indépendant de l'original.
struct PlannedContentPickerSheet: View {
    let title: String
    let meal: Meal
    let date: Date
    let canClear: Bool
    let canRevert: Bool
    let revertLabel: String
    let onPick: (PlannedMeal) -> Void
    let onClear: () -> Void
    let onRevert: () -> Void
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var portions = 1.0
    @State private var modifyingRecipe: Recipe?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Portions", selection: $portions) {
                        ForEach([0.5, 1.0, 1.5, 2.0], id: \.self) { n in
                            Text(portionLabel(n)).tag(n)
                        }
                    }
                    .pickerStyle(.segmented)
                    Stepper(value: $portions, in: 0.5...10, step: 0.5) {
                        Text(String(format: String(localized: "Portions : %@"),
                                    portionLabel(portions)))
                            .font(.inter(.subheadline))
                    }
                } header: {
                    Text("Portions")
                } footer: {
                    Text("Le contenu choisi est copié pour ce jour : modifier ensuite la recette ou le repas d’origine ne le changera pas.")
                }
                if canClear || canRevert {
                    Section {
                        if canClear {
                            Button {
                                onClear()
                                dismiss()
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "trash").foregroundStyle(Palette.coral)
                                    Text("Retirer ce repas").foregroundStyle(Palette.ink)
                                }
                            }
                        }
                        if canRevert {
                            Button {
                                onRevert()
                                dismiss()
                            } label: { Label(revertLabel, systemImage: "arrow.uturn.backward") }
                        }
                    }
                }
                Section("Recettes") {
                    if store.recipes.isEmpty {
                        Text("Aucune recette pour le moment.")
                            .foregroundStyle(Palette.muted)
                    } else {
                        ForEach(store.recipes.sorted { $0.created > $1.created }) { r in
                            HStack(spacing: 8) {
                            Button {
                                onPick(plannedMeal(from: r, portions: portions,
                                                   date: date, meal: meal, store: store))
                                dismiss()
                            } label: {
                                HStack {
                                    Text(r.title).foregroundStyle(Palette.ink)
                                    Spacer()
                                    Text(String(format: String(localized: "%lld pers. · %@"),
                                                r.servings,
                                                Units.energyText(r.m.scaled(portions).kcal)))
                                        .font(.inter(.caption)).foregroundStyle(Palette.muted)
                                }
                            }
                            Button { modifyingRecipe = r } label: {
                                Label("Modifier pour ce repas", systemImage: "pencil")
                                    .labelStyle(.iconOnly).frame(minWidth: 44, minHeight: 44)
                            }
                            .buttonStyle(.plain).foregroundStyle(Palette.primary)
                            .accessibilityLabel("Modifier pour ce repas")
                            }
                        }
                    }
                }
                Section("Repas enregistrés") {
                    if store.savedMeals.isEmpty {
                        Text("Aucun repas enregistré pour le moment.")
                            .foregroundStyle(Palette.muted)
                    } else {
                        ForEach(store.savedMeals) { savedMeal in
                            Button {
                                onPick(plannedMeal(from: savedMeal, factor: portions))
                                dismiss()
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(savedMeal.name).foregroundStyle(Palette.ink)
                                        Text(String(localized: "\(savedMeal.items.count) aliment"))
                                            .font(.inter(.caption)).foregroundStyle(Palette.muted)
                                    }
                                    Spacer()
                                    Text(Units.energyText(savedMeal.totalKcal * portions))
                                        .font(.inter(.caption)).foregroundStyle(Palette.muted)
                                }
                            }
                        }
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .sheet(item: $modifyingRecipe) { r in
                if let occurrence = store.makeRecipeEntry(recipe: r, date: date, meal: meal, portions: portions).recipeOccurrence {
                    PlannedRecipeOccurrenceEditorView(occurrence: occurrence) { updated in
                        onPick(PlannedMeal(kind: .recipe, recipeID: r.id,
                                           title: updated.title,
                                           macros: updated.totalMacros,
                                           recipeOccurrence: updated))
                        dismiss()
                    }
                }
            }
            .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
        }
    }
}
