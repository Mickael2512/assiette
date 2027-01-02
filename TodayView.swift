import SwiftUI
import PhotosUI

/// Palette Assiette (inspiration Pinterest, lisibilité d'abord) :
/// fond crème, texte noir doux, une couleur d'identité par repas.
enum Palette {
    static let cream = Color(red: 1.0, green: 0.973, blue: 0.925)
    static let ink = Color(red: 0.10, green: 0.10, blue: 0.10)
    /// Texte secondaire lisible sur crème (#5F5A52), remplace .secondary.
    static let muted = Color(red: 0.373, green: 0.353, blue: 0.322)
    static let citron = Color(red: 0.42, green: 0.65, blue: 0.10)
    static let soleil = Color(red: 1.0, green: 0.79, blue: 0.23)
    static let primary = Color(red: 0.38, green: 0.62, blue: 0.32)   // vert citron doux
    static let coral = Color(red: 0.93, green: 0.42, blue: 0.30)     // corail (protéines, dépassement)
    static let amber = Color(red: 0.91, green: 0.63, blue: 0.23)     // ambre (lipides)
    static let teal = Color(red: 0.16, green: 0.62, blue: 0.56)      // sarcelle (glucides, eau)
    static let lavender = Color(red: 0.61, green: 0.56, blue: 0.77)  // lavande douce
    static func mealTint(_ m: Meal) -> Color {
        switch m {
        case .breakfast: return Color(red: 0.95, green: 0.76, blue: 0.31)
        case .lunch: return Color(red: 0.50, green: 0.69, blue: 0.41)
        case .dinner: return Color(red: 0.61, green: 0.56, blue: 0.77)
        case .snack: return Color(red: 0.93, green: 0.42, blue: 0.30)
        }
    }
}

struct Ring: View {
    let value: Double, goal: Double
    var lineWidth: CGFloat = 14
    var body: some View {
        ZStack {
            Circle().stroke(Color.primary.opacity(0.08), lineWidth: lineWidth)
            Circle().trim(from: 0, to: min(1, value / max(goal, 1)))
                .stroke(value > goal ? Palette.coral : Palette.primary, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
                .rotationEffect(.degrees(-90)).animation(.spring, value: value)
        }
    }
}

struct MacroBar: View {
    let name: String, v: Double, goal: Double, color: Color
    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(name).font(.inter(.subheadline, .medium)); Spacer()
                Text("\(Int(v)) / \(Int(goal)) g").font(.inter(.footnote, .semibold).monospacedDigit()).foregroundStyle(Palette.ink).foregroundStyle(Palette.muted)
            }
            ProgressView(value: min(v, goal), total: max(goal, 1)).tint(color).padding(.horizontal, 10)
        }
    }
}

struct TodayView: View {
    /// Repas demandé par le widget raccourci, via RootView.
    @Binding var pendingAddMeal: Meal?
    @Environment(Store.self) var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var day = Date()
    @State private var adding: Meal?
    @State private var pickingRecipe: Meal?
    @State private var modifyingRecipe: Recipe?
    @State private var pickingSavedMeal: Meal?
    @State private var savingMeal: Meal?
    @State private var savedMealName = ""
    @State private var showCopyYesterday = false
    @State private var editingEntry: Entry?
    @State private var macroMeal: Meal?
    @State private var creatingRecipeFromMeal: Meal?
    @State private var creatingRecipeFromSavedMeal: SavedMeal?
    @State private var showRecipePaywall = false
    @State private var showDayMacros = false
    /// Repas dépliés sur l'accueil (façon Yazio : repliés par défaut,
    /// tap sur la carte pour voir le détail des aliments).
    @State private var expandedMeals: Set<Meal> = []
    @State private var analysisMeal: Meal?
    @State private var showDayAnalysis = false
    @AppStorage(MealPlan.versionKey) private var mealPlanVersion = 0
    @AppStorage("waterVisible") private var waterVisible = true
    @AppStorage("glassMl") private var glassMlPref = 250
    @AppStorage("unitEnergy") private var unitEnergy = Units.defaultEnergy
    @AppStorage("healthSyncEnabled") private var healthSync = false
    /// Déduire les calories brûlées du budget : désactivé par défaut,
    /// le niveau d'activité du profil les compte déjà en partie
    /// (déduire aussi compterait double).
    @AppStorage("healthActivityDeduct") private var healthActivityDeduct = false
    /// Objectif de pas du jour, réglable dans Réglages → Apple Santé.
    @AppStorage("healthStepsGoal") private var healthStepsGoal = 8000
    /// Carte activité en bas d'accueil : masquable dans
    /// Réglages → Apple Santé, choix persistant.
    @AppStorage("healthActivityVisible") private var healthActivityVisible = true
    @State private var activity = HealthKitManager.ActivitySummary()
    /// Calories d'activité déduites du budget du jour (0 si réglage off,
    /// synchro off, ou jour affiché différent d'aujourd'hui).
    var activityBudgetKcal: Double {
        guard healthSync, healthActivityDeduct,
              Calendar.current.isDateInToday(day) else { return 0 }
        return activity.activeKcal
    }
    /// Repas affichés : plan de Répartition (proposition du jeûne
    /// incluse), repas déjà remplis toujours visibles.
    var visibleMeals: [Meal] {
        _ = mealPlanVersion
        return Meal.visible(fasting: store.fasting) { !store.list(day, $0).isEmpty }
    }

    /// Ouvre l'ajout d'aliment du repas demandé par le widget,
    /// sur aujourd'hui (le widget affiche les repas du jour).
    func consumePendingAddMeal() {
        guard let meal = pendingAddMeal else { return }
        pendingAddMeal = nil
        day = Date()
        adding = meal
    }

    /// Bandeau de dates horizontal, jour courant en pilule noire.
    var dateStrip: some View {
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        return ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(-3...3, id: \.self) { offset in
                    let d = cal.date(byAdding: .day, value: offset, to: today) ?? today
                    let selected = cal.isDate(d, inSameDayAs: day)
                    Button { day = d } label: {
                        VStack(spacing: 2) {
                            Text(frDate(d, "EEE")).font(.inter(.caption, .semibold))
                            Text(frDate(d, "d")).font(.inter(.headline))
                        }
                        .padding(.horizontal, 6)
                        .frame(minWidth: 48, minHeight: 58)
                        .background(selected ? Palette.ink : Color.white, in: Capsule())
                        .foregroundStyle(selected ? .white : Palette.ink)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.vertical, 2)
        }
    }

    func shift(_ n: Int) { day = Calendar.current.date(byAdding: .day, value: n, to: day) ?? day }

    /// Entrées d'hier (par rapport au jour affiché, qui est aujourd'hui).
    var yesterdayEntries: [Entry] {
        let y = Calendar.current.date(byAdding: .day, value: -1, to: day) ?? day
        return store.entries.filter { Calendar.current.isDate($0.date, inSameDayAs: y) }
    }
    /// Proposer de reprendre hier seulement si aujourd'hui est vide et hier non vide.
    var canCopyYesterday: Bool {
        Calendar.current.isDateInToday(day)
            && !store.entries.contains { Calendar.current.isDate($0.date, inSameDayAs: day) }
            && !yesterdayEntries.isEmpty
    }
    func copyYesterday() {
        for e in yesterdayEntries {
            store.add(Entry(date: day, meal: e.meal, name: e.name, detail: e.detail, m: e.m, source: e.source, brand: e.brand, categories: e.categories, portionGrams: e.portionGrams, info: e.info, recipeOccurrence: e.recipeOccurrence))
        }
    }

    /// Limite gratuite des recettes, même règle que l'onglet
    /// Recettes : au-delà de 10 recettes, paywall doux.
    var atRecipeFreeLimit: Bool {
        !PremiumAccess.effective && store.recipes.count >= 10
    }

    @ViewBuilder var summary: some View {
        let t = store.total(day), g = store.goal
        let budget = g.kcal + activityBudgetKcal
        VStack(spacing: 16) {
            ZStack {
                Ring(value: t.kcal, goal: budget, lineWidth: 16)
                    .frame(width: 168, height: 168)
                VStack(spacing: 2) {
                    Text("\(Int(Units.energyValue(abs(budget - t.kcal)).rounded()))")
                        .lineLimit(1).minimumScaleFactor(0.6)
                        .font(.inter(size: 48, weight: .bold)).foregroundStyle(Palette.ink)
                        .contentTransition(.numericText())
                    Text(String(format: budget >= t.kcal ? String(localized: "%@ restantes") : String(localized: "%@ en trop"), unitEnergy))
                        .font(.inter(.caption)).foregroundStyle(Palette.muted)
                    Text("\(Int(Units.energyValue(t.kcal).rounded())) / \(Int(Units.energyValue(budget).rounded())) \(unitEnergy)")
                        .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                }
            }
            // Aux tailles d'accessibilité, les trois macros passent en
            // colonne plutôt que de s'écraser sur une ligne.
            let macroLayout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(spacing: 10))
                : AnyLayout(HStackLayout(spacing: 10))
            macroLayout {
                macroPill("Protéines", t.p, g.p, Palette.coral)
                macroPill("Lipides", t.l, g.l, Palette.amber)
                macroPill("Glucides", t.g, g.g, Palette.teal)
            }
            .accessibilityElement(children: .combine)
            .accessibilityLabel(String(format: String(localized: "Macros du jour : protéines %lld sur %lld grammes, lipides %lld sur %lld grammes, glucides %lld sur %lld grammes"), Int(t.p), Int(g.p), Int(t.l), Int(g.l), Int(t.g), Int(g.g)))
            Button { showDayAnalysis = true } label: {
                Label("Analyser ma journée", systemImage: "sparkles")
                    .font(.inter(.subheadline, .semibold))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Palette.ink, in: Capsule())
            }
            .buttonStyle(.plain)
            .foregroundStyle(.white)
        }
        .padding(20)
        .frame(maxWidth: 680)
        .card(24)
        .frame(maxWidth: .infinity, alignment: .center)
        .overlay(alignment: .topTrailing) {
            Image(systemName: "chevron.right")
                .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
                .padding(10)
        }
        .contentShape(Rectangle())
        .onTapGesture { showDayMacros = true }
        .accessibilityElement(children: .contain)
            .accessibilityLabel(String(format: budget >= t.kcal ? String(localized: "Budget du jour : %lld calories consommées sur %lld, %lld restantes") : String(localized: "Budget du jour : %lld calories consommées sur %lld, %lld en trop"), Int(t.kcal), Int(budget), Int(abs(budget - t.kcal))))
    }

    func macroPill(_ name: LocalizedStringKey, _ v: Double, _ goal: Double, _ color: Color) -> some View {
        VStack(spacing: 4) {
            Text(name).font(.inter(.caption, .semibold)).foregroundStyle(color)
            Text("\(Int(v)) / \(Int(goal)) g").font(.inter(.footnote, .semibold).monospacedDigit()).foregroundStyle(Palette.ink)
            ProgressView(value: min(v, goal), total: max(goal, 1)).tint(color).padding(.horizontal, 10)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.20), in: RoundedRectangle(cornerRadius: 16))
    }

    /// Résumé des aliments d'un repas, façon Yazio (« Myrtille, Skyr… »).
    func mealSummary(_ items: [Entry]) -> String {
        let names = items.map { String($0.name.split(separator: ",").first ?? "") }
        let shown = names.prefix(3).joined(separator: ", ")
        return names.count > 3 ? shown + "…" : shown
    }

    /// Carte repas repliée façon Yazio : anneau de progression, titre,
    /// calories consommées / suggérées, résumé des aliments, bouton +.
    /// Tap sur la carte : déplie le détail.
    func mealCardRow(_ m: Meal) -> some View {
        let items = store.list(day, m)
        let eaten = store.total(day, m).kcal
        let suggested = m.suggestedKcal(dailyGoal: store.goal.kcal, among: visibleMeals)
        let expanded = expandedMeals.contains(m)
        let inTarget = !items.isEmpty && eaten >= Double(suggested) * 0.7 && eaten <= Double(suggested) * 1.1
        return HStack(spacing: 14) {
            ZStack {
                Ring(value: eaten, goal: Double(suggested), lineWidth: 5)
                    .frame(width: 54, height: 54)
                Image(systemName: m.icon).foregroundStyle(m.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(m.title).font(.inter(.headline))
                Text("\(Int(Units.energyValue(eaten).rounded())) / \(Int(Units.energyValue(Double(suggested)).rounded())) \(unitEnergy)")
                    .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
                if !items.isEmpty {
                    Text(mealSummary(items)).font(.inter(.caption)).foregroundStyle(Palette.muted)
                        .lineLimit(2)
                }
            }
            Spacer()
            Button { adding = m } label: {
                Image(systemName: "plus.circle.fill").font(.inter(.title)).foregroundStyle(Palette.ink)
                    .frame(minWidth: 44, minHeight: 44)
            }
            .buttonStyle(.plain).accessibilityLabel("Ajouter un aliment au \(m.title)")
            Image(systemName: expanded ? "chevron.up" : "chevron.down")
                .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
        }
        .padding(.vertical, 4)
        .listRowBackground(Palette.mealTint(m).opacity(inTarget ? 0.55 : 0.35))
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation {
                if expanded { expandedMeals.remove(m) } else { expandedMeals.insert(m) }
            }
        }
    }

    /// Carte de la répartition suggérée des calories par repas
    /// (25 % / 35 % / 30 % / 10 % de l'objectif du jour).
    @ViewBuilder var suggestedSplitCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Répartition suggérée", systemImage: "chart.pie.fill").font(.inter(.headline))
            ForEach(visibleMeals) { m in
                HStack {
                    Label(m.title, systemImage: m.icon).foregroundStyle(m.color)
                    Spacer()
                    Text("\(Units.energyText(Double(m.suggestedKcal(dailyGoal: store.goal.kcal, among: visibleMeals)))) · \(Int((m.share(among: visibleMeals) * 100).rounded())) %")
                        .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
                }
                .font(.inter(.subheadline))
            }
        }
        .padding(18)
        .card(24)
    }

    func entryRow(_ e: Entry) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle().fill(e.meal.color.opacity(0.15)).frame(width: 40, height: 40)
                Image(systemName: e.source == "Recette" ? "book.closed.fill" : "fork.knife")
                    .font(.inter(.footnote)).foregroundStyle(e.meal.color)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(e.name).font(.inter(.body, .medium))
                // Entrée aux valeurs toutes à zéro : inconnues, pas
                // un vrai 0 kcal. Historique non réécrit, à corriger
                // par l'utilisateur (tap sur la ligne) ou à supprimer.
                if e.m.kcal == 0, e.m.p == 0, e.m.l == 0, e.m.g == 0 {
                    Text(e.detail + "  " + String(localized: "valeurs inconnues"))
                        .font(.inter(.footnote)).foregroundStyle(Palette.amber)
                } else {
                    Text(e.detail + "  " + e.m.line).font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                }
            }
            Spacer()
            Text(e.m.kcal == 0 && e.m.p == 0 && e.m.l == 0 && e.m.g == 0
                 ? "—" : Units.energyText(e.m.kcal))
                .font(.inter(.subheadline).monospacedDigit().weight(.semibold))
                .layoutPriority(1)
        }
    }

    /// Lignes d'un repas : carte repliée, puis détail si déplié.
    @ViewBuilder func mealRows(_ m: Meal) -> some View {
        let items: [Entry] = store.list(day, m)
        mealCardRow(m)
        if expandedMeals.contains(m) {
            ForEach(items) { e in
                Button { editingEntry = e } label: { entryRow(e) }
                    .buttonStyle(.plain)
                    .swipeActions(edge: .leading) {
                        Button {
                            store.add(Entry(date: day, meal: e.meal, name: e.name, detail: e.detail, m: e.m, source: e.source, brand: e.brand, categories: e.categories, portionGrams: e.portionGrams, info: e.info, recipeOccurrence: e.recipeOccurrence))
                        } label: { Label("Dupliquer", systemImage: "plus.square.on.square") }
                        .tint(Palette.primary)
                    }
            }
            .onDelete { offsets in store.remove(offsets.map { items[$0].id }) }
            Menu {
                Button { adding = m } label: { Label("Aliment…", systemImage: "carrot.fill") }
                Button { pickingRecipe = m } label: { Label("Recette…", systemImage: "book.pages.fill") }
                Button { pickingSavedMeal = m } label: { Label("Repas type…", systemImage: "fork.knife") }
            } label: {
                Label(items.isEmpty ? "Ajouter un aliment" : "Ajouter", systemImage: "plus.circle.fill")
            }
            if !items.isEmpty {
                Button { savedMealName = m.title; savingMeal = m } label: {
                    Label("Enregistrer ce repas", systemImage: "square.and.arrow.down")
                }
                .font(.inter(.subheadline))
                .alert("Enregistrer ce repas", isPresented: Binding(
                    get: { savingMeal != nil },
                    set: { if !$0 { savingMeal = nil } }
                ), presenting: savingMeal) { meal in
                    TextField("Nom du repas", text: $savedMealName)
                    Button("Enregistrer") {
                        let name = savedMealName.trimmingCharacters(in: .whitespacesAndNewlines)
                        store.saveMeal(name: name.isEmpty ? meal.title : name, from: store.list(day, meal))
                        savedMealName = ""
                        savingMeal = nil
                    }
                    Button("Annuler", role: .cancel) { savedMealName = ""; savingMeal = nil }
                } message: { _ in
                    Text("Vous pourrez ensuite le réajouter en un tap dans n'importe quel créneau.")
                }
                Button {
                    if atRecipeFreeLimit { showRecipePaywall = true }
                    else { creatingRecipeFromMeal = m }
                } label: {
                    Label("Transformer en recette", systemImage: "book.pages.fill")
                }
                .font(.inter(.subheadline))
                Button { macroMeal = m } label: {
                    Label("Détail des macros", systemImage: "chart.bar.fill")
                }
                .font(.inter(.subheadline))
                Button { analysisMeal = m } label: {
                    Label("Analyser ce repas", systemImage: "sparkles")
                }
                .font(.inter(.subheadline))
            }
        }
    }


    // MARK: - Analyse IA

    func entriesText(_ items: [Entry]) -> String {
        items.map { "- \($0.name) (\($0.detail)) : \(Int($0.m.kcal)) kcal, P \(Int($0.m.p)) g, L \(Int($0.m.l)) g, G \(Int($0.m.g)) g" }
            .joined(separator: "\n")
    }

    func dayAnalysisPrompt() -> String {
        let t = store.total(day), g = store.goal
        var repas = ""
        for m in Meal.allCases {
            let items = store.list(day, m)
            if !items.isEmpty { repas += "\n\(m.title) :\n" + entriesText(items) }
        }
        let profil = store.profile.map { "Objectif : \($0.goal.rawValue). " } ?? ""
        return """
        Tu es un coach nutrition bienveillant et factuel, jamais culpabilisant. Analyse la journée alimentaire ci-dessous.
        \(profil)Objectif du jour : \(Int(g.kcal)) kcal, protéines \(Int(g.p)) g, lipides \(Int(g.l)) g, glucides \(Int(g.g)) g.
        Consommé jusqu'ici : \(Int(t.kcal)) kcal, protéines \(Int(t.p)) g, lipides \(Int(t.l)) g, glucides \(Int(t.g)) g.
        Repas :\(repas.isEmpty ? " aucun aliment enregistré." : repas)
        Réponds uniquement en JSON : {"points_forts": ["..."], "desequilibres": ["..."], "conseils": ["..."]}
        2 à 3 éléments courts par liste. Les conseils doivent dire concrètement comment rééquilibrer le reste de la journée, avec des quantités chiffrées basées sur ce qu'il reste à consommer. Si la journée est déjà équilibrée, dis-le simplement.
        """
    }

    func mealAnalysisPrompt(_ m: Meal) -> String {
        let items = store.list(day, m)
        let t = store.total(day, m)
        let suggested = m.suggestedKcal(dailyGoal: store.goal.kcal)
        return """
        Tu es un coach nutrition bienveillant et factuel, jamais culpabilisant. Analyse ce repas.
        Repas : \(m.title), \(Int(t.kcal)) kcal (suggéré pour ce créneau : environ \(suggested) kcal), protéines \(Int(t.p)) g, lipides \(Int(t.l)) g, glucides \(Int(t.g)) g.
        Aliments :
        \(entriesText(items))
        Réponds uniquement en JSON : {"points_forts": ["..."], "desequilibres": ["..."], "conseils": ["..."]}
        2 éléments courts par liste. Les conseils portent sur ce repas et, si utile, sur l'ajustement du repas suivant.
        """
    }

    /// Choix d'une recette à ajouter (1 portion) dans le créneau.
    @ViewBuilder func recipePicker(_ m: Meal) -> some View {
        NavigationStack {
            List {
                if store.recipes.isEmpty {
                    Text("Aucune recette pour l'instant. Créez-en une dans l'onglet Recettes.")
                        .foregroundStyle(Palette.muted)
                }
                ForEach(store.recipes) { r in
                    HStack(spacing: 8) {
                    Button {
                        store.addRecipe(recipe: r, date: day, meal: m, portions: 1)
                        pickingRecipe = nil
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(r.title).font(.inter(.body, .medium))
                                Text(Units.energyText(r.m.kcal)).font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
                        }
                    }
                    .buttonStyle(.plain)
                    Button { modifyingRecipe = r } label: {
                        Label("Modifier pour ce repas", systemImage: "pencil")
                            .font(.inter(.caption, .semibold)).frame(minHeight: 44)
                    }
                    .buttonStyle(.plain).foregroundStyle(Palette.primary)
                    .accessibilityLabel("Modifier pour ce repas")
                    }
                }
            }
            .sheet(item: $modifyingRecipe) { r in
                if let occurrence = store.makeRecipeEntry(recipe: r, date: day, meal: m, portions: 1).recipeOccurrence {
                    RecipeOccurrenceEditorView(occurrence: occurrence, variantStore: store) { updated in
                        store.addRecipeOccurrence(updated, date: day, meal: m)
                        pickingRecipe = nil
                    }
                }
            }
            .navigationTitle("Ajouter une recette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { pickingRecipe = nil }
                }
            }
        }
    }

    /// Choix d'un repas type à ajouter dans le créneau (tous ses aliments).
    @ViewBuilder func savedMealPicker(_ m: Meal) -> some View {
        NavigationStack {
            List {
                if store.savedMeals.isEmpty {
                    Text("Aucun repas type enregistré. Enregistrez un repas depuis un créneau rempli avec « Enregistrer ce repas ».")
                        .foregroundStyle(Palette.muted)
                }
                ForEach(store.savedMeals) { meal in
                    Button {
                        store.addSavedMeal(meal, date: day, to: m)
                        pickingSavedMeal = nil
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text(meal.name).font(.inter(.body, .medium))
                                Text(String(localized: "\(meal.items.count) aliment") + " · \(Units.energyText(meal.totalKcal))")
                                    .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                            }
                            Spacer()
                            Image(systemName: "chevron.right").font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
                        }
                    }
                    .buttonStyle(.plain)
                    .contextMenu {
                        Button {
                            if atRecipeFreeLimit { showRecipePaywall = true }
                            else { creatingRecipeFromSavedMeal = meal }
                        } label: {
                            Label("Transformer en recette", systemImage: "book.pages.fill")
                        }
                    }
                }
                .onDelete { offsets in
                    let ids = offsets.map { store.savedMeals[$0].id }
                    ids.forEach { store.removeSavedMeal($0) }
                }
            }
            .navigationTitle("Ajouter un repas type")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { pickingSavedMeal = nil }
                }
            }
        }
    }

    /// Salut personnalisé quand le prénom est connu (« Salut, Mickaël »).
    var greetingName: String? {
        guard let n = store.profile?.firstName.trimmingCharacters(in: .whitespacesAndNewlines), !n.isEmpty else { return nil }
        return n
    }

    // MARK: - Jeûne intermittent

    /// « 2 h 15 » ou « 45 min » entre deux instants.
    func countdown(from: Date, to: Date) -> String {
        let mins = max(0, Int(to.timeIntervalSince(from) / 60))
        if mins < 60 { return "\(mins) min" }
        return "\(mins / 60) h \(String(format: "%02d", mins % 60))"
    }

    func fastingStatusLine(_ status: FastingStatus, at now: Date) -> String {
        switch status {
        case .eating(let endsAt):
            return String(format: String(localized: "Fenêtre de repas ouverte, ferme dans %@."), countdown(from: now, to: endsAt))
        case .fasting(let resumesAt):
            return String(format: String(localized: "Jeûne en cours, reprise à %@ (%@)."), frDate(resumesAt, "HH:mm"), countdown(from: now, to: resumesAt))
        }
    }

    /// Carte jeûne : état actuel et compte à rebours, rafraîchi chaque minute.
    @ViewBuilder var fastingCard: some View {
        if store.fasting.mode != .off {
            TimelineView(.periodic(from: Date(), by: 60)) { context in
                if let status = store.fasting.status(at: context.date) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Label("Jeûne \(store.fasting.mode.title)",
                                  systemImage: status.isEating ? "fork.knife" : "moon.zzz.fill")
                                .font(.inter(.headline))
                            Spacer()
                            Text(status.isEating ? "Fenêtre ouverte" : "Jeûne en cours")
                                .font(.inter(.caption, .semibold))
                                .foregroundStyle(status.isEating ? Palette.primary : Palette.amber)
                        }
                        Text(fastingStatusLine(status, at: context.date))
                            .font(.inter(.subheadline)).foregroundStyle(Palette.muted)
                    }
                    .padding(18)
                    .card(24)
                }
            }
            .listRowBackground(Color.clear).listRowInsets(EdgeInsets())
        }
    }

    // MARK: - Activité (Apple Santé)

    /// Carte activité discrète, tout en bas de l'accueil : pas du jour
    /// avec progression vers l'objectif réglable, calories brûlées,
    /// distance et exercices lus dans Santé. N'affecte le budget que si
    /// la déduction est activée dans Réglages → Apple Santé.
    @ViewBuilder var activityCard: some View {
        let goal = max(1000, healthStepsGoal)
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label("Activité", systemImage: "figure.walk").font(.inter(.headline))
                Spacer()
                Text(String(format: String(localized: "%lld / %lld pas"), Int(activity.steps), goal))
                    .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
            }
            ProgressView(value: min(activity.steps, Double(goal)), total: Double(goal))
                .tint(Palette.primary)
            let activityLayout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
                : AnyLayout(HStackLayout(spacing: 14))
            activityLayout {
                Label(String(format: String(localized: "%lld %@ brûlées"), Int(Units.energyValue(activity.activeKcal).rounded()), unitEnergy),
                      systemImage: "flame.fill")
                if activity.distanceKm > 0 {
                    Label(Units.distanceText(activity.distanceKm),
                          systemImage: "point.topleft.down.to.point.bottomright.curvepath.fill")
                }
                if activity.workouts > 0 {
                    Label(String(format: String(localized: "%lld exercice"), activity.workouts),
                          systemImage: "figure.run")
                }
            }
            .font(.inter(.footnote).monospacedDigit())
            .foregroundStyle(Palette.muted)
            if activityBudgetKcal > 0 {
                Text(String(format: String(localized: "Activité déduite du budget : +%lld %@"), Int(Units.energyValue(activityBudgetKcal).rounded()), unitEnergy))
                    .font(.inter(.caption)).foregroundStyle(Palette.muted)
            }
        }
        .padding(18)
        .card(24)
    }

    // MARK: - Eau

    /// Carte eau : verres de 250 ml (tap sur un verre vide = +250 ml,
    /// tap sur un verre plein = −250 ml).
    @ViewBuilder var waterCard: some View {
        let goal = store.waterGoalMl
        let total = store.waterMl(day)
        let glass = max(50, glassMlPref)
        let glassCount = max(1, Int(ceil(Double(goal) / Double(glass))))
        let filled = total / glass
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Eau", systemImage: "drop.fill").font(.inter(.headline))
                Spacer()
                Text("\(Units.waterText(total)) / \(Units.waterText(goal))").font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
            }
            // Grille qui passe à la ligne : à ~100 kg (objectif 3 500 ml =
            // 14 verres), un HStack débordait de l'écran.
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 28), spacing: 4)],
                      alignment: .leading, spacing: 6) {
                ForEach(0..<glassCount, id: \.self) { i in
                    Button {
                        if i < filled { store.addWaterMl(-glass, day: day) }
                        else { store.addWaterMl(glass, day: day) }
                    } label: {
                        Image(systemName: i < filled ? "drop.fill" : "drop")
                            .font(.inter(.title3))
                            .foregroundStyle(i < filled ? Palette.teal : .secondary.opacity(0.5))
                    }
                    .buttonStyle(.plain)
                }
            }
            ProgressView(value: Double(min(total, goal)), total: Double(max(goal, 1))).tint(Palette.teal)
        }
        .padding(18)
        .card(24)
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(alignment: .leading, spacing: 14) {
                        Text(greetingName.map { "Salut, \($0) !" } ?? "Salut !")
                            .font(.inter(size: 30, weight: .bold))
                            .foregroundStyle(Palette.ink)
                        dateStrip
                    }
                    .listRowBackground(Color.clear)
                    .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 4, trailing: 0))
                }
                if store.fasting.mode != .off {
                    Section { fastingCard }
                }
                Section { summary.listRowBackground(Color.clear).listRowInsets(EdgeInsets()) }
                Section { PremiumCard().listRowBackground(Color.clear).listRowInsets(EdgeInsets()) }
                if waterVisible {
                    Section { waterCard.listRowBackground(Color.clear).listRowInsets(EdgeInsets()) }
                }
                if canCopyYesterday {
                    Section {
                        Button { showCopyYesterday = true } label: {
                            HStack(spacing: 12) {
                                Image(systemName: "arrow.uturn.backward.circle.fill")
                                    .font(.inter(.title2)).foregroundStyle(Palette.primary)
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Reprendre les repas d'hier").font(.inter(.body, .semibold))
                                    Text(String(localized: "\(yesterdayEntries.count) aliment") + " · \(Units.energyText(yesterdayEntries.reduce(Macros()) { $0 + $1.m }.kcal))")
                                        .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                                }
                                Spacer()
                                Image(systemName: "chevron.right").font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                ForEach(visibleMeals) { m in
                    Section { mealRows(m) }
                }
                if healthSync && healthActivityVisible && Calendar.current.isDateInToday(day) && !activity.isEmpty {
                    Section { activityCard.listRowBackground(Color.clear).listRowInsets(EdgeInsets()) }
                }
            }
            .listSectionSpacing(10)
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(Calendar.current.isDateInToday(day) ? String(localized: "Aujourd’hui") : frDate(day, "EEEE d MMM"))
            .scrollContentBackground(.hidden)
            .background(Palette.cream)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    Button { shift(-1) } label: { Image(systemName: "chevron.left") }.accessibilityLabel("Jour précédent")
                    Button { shift(1) } label: { Image(systemName: "chevron.right") }.accessibilityLabel("Jour suivant")
                }
            }
            .sheet(item: $adding) { AddFoodView(meal: $0, day: day) }
            .onAppear { consumePendingAddMeal() }
            .onChange(of: pendingAddMeal) { _, _ in consumePendingAddMeal() }
            .sheet(item: $pickingRecipe) { recipePicker($0) }
            .sheet(item: $pickingSavedMeal) { savedMealPicker($0) }
            .sheet(item: $editingEntry) { EditEntryView(entry: $0) }
            .sheet(item: $creatingRecipeFromMeal) { meal in
                ManualRecipeCreatorView(
                    prefillTitle: meal.title,
                    prefillIngredients: store.list(day, meal).flatMap(structuredSnapshots(from:)),
                    prefillServings: 1)
            }
            .sheet(item: $creatingRecipeFromSavedMeal) { meal in
                ManualRecipeCreatorView(
                    prefillTitle: meal.name,
                    prefillIngredients: meal.items.flatMap(structuredSnapshots(from:)),
                    prefillServings: 1)
            }
            .sheet(isPresented: $showRecipePaywall) { NavigationStack { PaywallView() } }
            .sheet(item: $macroMeal) { m in
                MacroDetailView(title: m.title, macros: store.total(day, m),
                                goalKcal: Double(m.suggestedKcal(dailyGoal: store.goal.kcal, among: visibleMeals)))
            }
            .sheet(item: $analysisMeal) { m in
                AnalysisView(title: "Analyse du repas", prompt: mealAnalysisPrompt(m))
            }
            .sheet(isPresented: $showDayAnalysis) {
                AnalysisView(title: "Analyse de la journée", prompt: dayAnalysisPrompt())
            }
            .sheet(isPresented: $showDayMacros) {
                MacroDetailView(title: Calendar.current.isDateInToday(day) ? String(localized: "Aujourd’hui") : frDate(day, "EEEE d MMM"),
                                macros: store.total(day), goal: store.goal)
            }
            .alert("Reprendre les repas d'hier ?", isPresented: $showCopyYesterday) {
                Button("Reprendre") { copyYesterday() }
                Button("Annuler", role: .cancel) {}
            } message: {
                Text("Les \(yesterdayEntries.count) aliments d'hier seront ajoutés à aujourd'hui, avec leurs quantités.")
            }
        }
        .keyboardDismissToolbar()
        .task(id: day) {
            guard healthSync, Calendar.current.isDateInToday(day) else {
                activity = HealthKitManager.ActivitySummary()
                return
            }
            activity = await HealthKitManager.shared.fetchActivity(day: day)
            UserDefaults.standard.set(activity.steps, forKey: "healthStepsToday")
            UserDefaults.standard.set(Store.dayKey(day), forKey: "healthStepsDayKey")
            store.save()
        }
    }
}

struct AnalysisDTO: Decodable {
    var points_forts: [String]
    var desequilibres: [String]
    var conseils: [String]
}

/// Feuille d'analyse IA (journée ou repas) : points forts, déséquilibres, conseils.
struct AnalysisView: View {
    let title: LocalizedStringKey
    let prompt: String
    @Environment(\.dismiss) var dismiss
    @State private var result: AnalysisDTO?
    @State private var error: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let r = result {
                        block("Points forts", "checkmark.circle.fill", Palette.primary, r.points_forts)
                        block("À surveiller", "exclamationmark.triangle.fill", Palette.amber, r.desequilibres)
                        block("Pour rééquilibrer", "scale.3d", Palette.teal, r.conseils)
                        Text(healthDisclaimer).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    } else if let error {
                        Label(error, systemImage: "wifi.exclamationmark")
                            .foregroundStyle(Palette.muted)
                        Button("Réessayer") { Task { await load() } }
                    } else {
                        VStack(spacing: 12) {
                            ProgressView()
                            Text("Analyse en cours…").foregroundStyle(Palette.muted)
                            Text("Veuillez patienter, cette action prend généralement moins d'une minute.")
                                .font(.inter(.footnote)).foregroundStyle(Palette.muted).multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.top, 60)
                    }
                }
                .padding(20)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Fermer") { dismiss() }
                }
            }
            .task { await load() }
        }
    }

    func block(_ title: LocalizedStringKey, _ icon: String, _ color: Color, _ items: [String]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: icon).font(.inter(.headline)).foregroundStyle(color)
            ForEach(items, id: \.self) { item in
                HStack(alignment: .top, spacing: 8) {
                    Circle().fill(color).frame(width: 6, height: 6).padding(.top, 7)
                    Text(item)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .card(18)
    }

    func load() async {
        error = nil
        do {
            result = try await AI.json(AnalysisDTO.self, prompt: prompt)
        } catch let e as AIError {
            error = e.errorDescription
        } catch {
            self.error = String(localized: "L'analyse n'a pas abouti, réessayez.")
        }
    }
}

// Relance build (échec infra GitHub, aucun runner macOS attribué).










