import SwiftUI
import EventKit

/// Envoi d'une liste de courses vers l'app Rappels (liste « Courses
/// Assiette », créée si besoin). Utilisé par l'onglet Semaine et par le
/// bouton « Ajouter à la liste de courses » d'une recette.
enum ShoppingList {
    static func sendToReminders(lines: [String]) async -> String {
        guard !lines.isEmpty else { return "Rien à envoyer : la liste est vide." }
        let eventStore = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if status == .denied || status == .restricted {
            return "Autorisez l'accès aux rappels dans Réglages de l'iPhone."
        }
        do {
            let granted = try await eventStore.requestFullAccessToReminders()
            guard granted else { return "Autorisez l'accès aux rappels dans Réglages de l'iPhone." }
            var list = eventStore.calendars(for: .reminder).first { $0.title == "Courses assiette" || $0.title == "Courses Assiette" }
            if list == nil {
                guard let source = eventStore.defaultCalendarForNewReminders()?.source ?? eventStore.sources.first else {
                    return "Envoi impossible, réessayez."
                }
                let cal = EKCalendar(for: .reminder, eventStore: eventStore)
                cal.title = "Courses assiette"
                cal.source = source
                try eventStore.saveCalendar(cal, commit: true)
                list = cal
            }
            guard let list else { return "Envoi impossible, réessayez." }
            for line in lines {
                let reminder = EKReminder(eventStore: eventStore)
                reminder.title = line
                reminder.calendar = list
                try eventStore.save(reminder, commit: false)
            }
            try eventStore.commit()
            return "Liste envoyée dans Rappels (\(lines.count) article\(lines.count > 1 ? "s" : ""))."
        } catch {
            return "Envoi impossible, réessayez."
        }
    }
}

/// Plan de la semaine (lundi-dimanche) : une recette au déjeuner et au dîner
/// par jour, plus la liste de courses qui en découle.
/// Persisté dans Documents/planner.json (indépendant de assiette.json).
struct PlannerSlot: Codable {
    var lunch: UUID?
    var dinner: UUID?
    /// Recette planifiée pour ce repas (nil si l’emplacement est vide).
    func id(for meal: Meal) -> UUID? { meal == .lunch ? lunch : dinner }
}

struct PlannerData: Codable {
    /// 7 emplacements, index 0 = lundi, 6 = dimanche.
    var days: [PlannerSlot]
    /// Lignes de courses cochées, clé = ingrédient normalisé (minuscules, espaces rognés).
    var checked: [String: Bool]

    init() {
        days = Array(repeating: PlannerSlot(), count: 7)
        checked = [:]
    }

    enum CodingKeys: String, CodingKey { case days, checked }

    /// Lecture défensive : un fichier ancien ou incomplet se charge quand même.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        var d = try c.decodeIfPresent([PlannerSlot].self, forKey: .days) ?? []
        if d.count < 7 { d += Array(repeating: PlannerSlot(), count: 7 - d.count) }
        if d.count > 7 { d = Array(d.prefix(7)) }
        days = d
        checked = try c.decodeIfPresent([String: Bool].self, forKey: .checked) ?? [:]
    }
}

final class PlannerStore: ObservableObject {
    @Published var data = PlannerData()
    private static let url = URL.documentsDirectory.appending(path: "planner.json")

    init() { load() }

    func load() {
        guard let d = try? Data(contentsOf: Self.url),
              let decoded = try? JSONDecoder().decode(PlannerData.self, from: d) else { return }
        data = decoded
    }

    func save() {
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

    func recipeID(day: Int, meal: Meal) -> UUID? {
        guard data.days.indices.contains(day) else { return nil }
        return data.days[day].id(for: meal)
    }

    func setRecipe(_ id: UUID?, day: Int, meal: Meal) {
        guard data.days.indices.contains(day) else { return }
        if meal == .lunch { data.days[day].lunch = id }
        else if meal == .dinner { data.days[day].dinner = id }
        save()
    }

    func toggleChecked(_ key: String) {
        data.checked[key] = !(data.checked[key] ?? false)
        save()
    }

    func clearChecked() { data.checked = [:]; save() }
}

/// Emplacement à remplir : un jour (0 = lundi) + un repas (déjeuner ou dîner).
struct Slot: Identifiable, Hashable {
    let day: Int
    let meal: Meal
    var id: String { "\(day)-\(meal.rawValue)" }
}

/// Une ligne de la liste de courses : ingrédient normalisé, affichage, nombre
/// de recettes qui l’utilisent, état coché.
struct ShoppingItem {
    let key: String
    let display: String
    let count: Int
    let checked: Bool
}

struct PlannerView: View {
    @Environment(Store.self) var store
    @StateObject private var planner = PlannerStore()
    @State private var picking: Slot?
    @State private var sendMessage: String?
    @State private var sending = false

    /// Ingrédients agrégés des recettes planifiées : les chaînes identiques
    /// (après normalisation minuscules + espaces rognés) sont regroupées avec
    /// un compteur. L’ordre suit la première apparition.
    var shoppingList: [ShoppingItem] {
        var dict: [String: (display: String, count: Int)] = [:]
        var order: [String] = []
        for day in planner.data.days {
            for id in [day.lunch, day.dinner].compactMap({ $0 }) {
                guard let r = store.recipes.first(where: { $0.id == id }) else { continue }
                for ing in r.ingredients {
                    let key = ing.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !key.isEmpty else { continue }
                    if dict[key] == nil {
                        dict[key] = (ing.trimmingCharacters(in: .whitespacesAndNewlines), 0)
                        order.append(key)
                    }
                    dict[key]!.count += 1
                }
            }
        }
        return order.map { ShoppingItem(key: $0, display: dict[$0]!.display, count: dict[$0]!.count, checked: planner.data.checked[$0] ?? false) }
    }

    var body: some View {
        NavigationStack {
            List {
                if store.recipes.isEmpty {
                    Section {
                        Text("Ajoutez d’abord des recettes dans l’onglet Recettes, puis revenez ici planifier votre semaine.")
                            .foregroundStyle(.secondary)
                    }
                }
                ForEach(0..<7, id: \.self) { day in
                    Section("\(frDate(PlannerStore.date(for: day), "EEEE")) \(frDate(PlannerStore.date(for: day), "d MMM"))") {
                        slotRow(day: day, meal: .lunch)
                        slotRow(day: day, meal: .dinner)
                    }
                }
                Section("Liste de courses") {
                    if shoppingList.isEmpty {
                        Text("Planifiez des recettes pour générer votre liste de courses.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(shoppingList, id: \.key) { item in
                            Button { planner.toggleChecked(item.key) } label: {
                                HStack {
                                    Image(systemName: item.checked ? "checkmark.circle.fill" : "circle")
                                        .foregroundStyle(item.checked ? Palette.primary : .secondary)
                                    Text(item.count > 1 ? "\(item.display) ×\(item.count)" : item.display)
                                        .strikethrough(item.checked)
                                        .foregroundStyle(item.checked ? .secondary : .primary)
                                }
                            }.buttonStyle(.plain)
                        }
                        if shoppingList.contains(where: { $0.checked }) {
                            Button("Tout décocher") { planner.clearChecked() }
                        }
                        Button { Task { await sendToReminders() } } label: {
                            HStack {
                                if sending { ProgressView() }
                                Label("Envoyer dans Rappels", systemImage: "list.bullet")
                            }
                        }.disabled(sending)
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollContentBackground(.hidden).background(Palette.cream)
            .navigationTitle("Semaine")
            .sheet(item: $picking) { slot in
                RecipePickerSheet(slot: slot, planner: planner)
            }
            .alert("Liste de courses", isPresented: Binding(get: { sendMessage != nil }, set: { if !$0 { sendMessage = nil } })) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(sendMessage ?? "")
            }
        }
    }

    @ViewBuilder
    func slotRow(day: Int, meal: Meal) -> some View {
        Button { picking = Slot(day: day, meal: meal) } label: {
            HStack {
                Image(systemName: meal.icon).foregroundStyle(meal.color)
                Text(meal.title).foregroundStyle(.primary)
                Spacer()
                if let id = planner.recipeID(day: day, meal: meal) {
                    if let r = store.recipes.first(where: { $0.id == id }) {
                        Text(r.title).foregroundStyle(.secondary).lineLimit(1)
                    } else {
                        Text("Recette supprimée").foregroundStyle(.red)
                    }
                } else {
                    Text("Choisir").foregroundStyle(.secondary)
                }
            }
        }.buttonStyle(.plain)
    }

    /// Envoie les ingrédients non cochés dans Rappels.
    func sendToReminders() async {
        sending = true
        defer { sending = false }
        let items = shoppingList.filter { !$0.checked }
        guard !items.isEmpty else {
            sendMessage = "Rien à envoyer : la liste est vide ou tout est déjà coché."
            return
        }
        sendMessage = await ShoppingList.sendToReminders(
            lines: items.map { $0.count > 1 ? "\($0.display) ×\($0.count)" : $0.display })
    }
}

/// Feuille de choix d’une recette pour un emplacement du planning.
struct RecipePickerSheet: View {
    let slot: Slot
    @ObservedObject var planner: PlannerStore
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss

    var title: String { "\(frDate(PlannerStore.date(for: slot.day), "EEEE")) — \(slot.meal.title)" }

    var body: some View {
        NavigationStack {
            if store.recipes.isEmpty {
                ContentUnavailableView("Aucune recette", systemImage: "book.closed", description: Text("Ajoutez des recettes dans l’onglet Recettes, puis revenez planifier votre semaine."))
                    .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            } else {
                List {
                    if planner.recipeID(day: slot.day, meal: slot.meal) != nil {
                        Button(role: .destructive) {
                            planner.setRecipe(nil, day: slot.day, meal: slot.meal)
                            dismiss()
                        } label: { Label("Retirer la recette", systemImage: "trash") }
                    }
                    ForEach(store.recipes.sorted { $0.created > $1.created }) { r in
                        Button {
                            planner.setRecipe(r.id, day: slot.day, meal: slot.meal)
                            dismiss()
                        } label: {
                            HStack {
                                Text(r.title).foregroundStyle(.primary)
                                Spacer()
                                Text("\(r.servings) pers. · \(Int(r.m.kcal)) kcal").font(.inter(.caption)).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .navigationTitle(title).navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Fermer") { dismiss() } } }
            }
        }
    }
}






