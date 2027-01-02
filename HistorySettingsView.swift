import SwiftUI
import Charts
import MessageUI
import UIKit
import EventKit

struct DayKcal: Identifiable { let id: Date; let kcal: Double }
struct MacroSlice: Identifiable { let id: String; let v: Double }

struct HistoryView: View {
    @Environment(Store.self) var store
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var showWeightForm = false
    var days: [Date] { Array(Set(store.entries.map { Calendar.current.startOfDay(for: $0.date) })).sorted(by: >) }
    var week: [DayKcal] {
        (0..<7).reversed().map { i in
            let d = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: -i, to: Date())!)
            return DayKcal(id: d, kcal: store.total(d).kcal)
        }
    }
    var split: [MacroSlice] {
        let t = week.reduce(Macros()) { $0 + store.total($1.id) }
        return [MacroSlice(id: String(localized: "Protéines"), v: t.p), MacroSlice(id: String(localized: "Lipides"), v: t.l), MacroSlice(id: String(localized: "Glucides"), v: t.g)]
    }

    /// Jours des 7 derniers jours (aujourd'hui inclus) avec au moins une entrée.
    var trackedDays: [Date] {
        (0..<7).compactMap { i in
            let d = Calendar.current.startOfDay(for: Calendar.current.date(byAdding: .day, value: -i, to: Date())!)
            return store.entries.contains { Calendar.current.isDate($0.date, inSameDayAs: d) } ? d : nil
        }
    }
    /// Moyenne des calories sur les jours suivis de la semaine.
    var avgKcal: Double {
        guard !trackedDays.isEmpty else { return 0 }
        return trackedDays.reduce(0) { $0 + store.total($1).kcal } / Double(trackedDays.count)
    }
    /// Jours consécutifs suivis, en remontant depuis aujourd'hui.
    var streak: Int {
        var n = 0
        var d = Calendar.current.startOfDay(for: Date())
        while store.entries.contains(where: { Calendar.current.isDate($0.date, inSameDayAs: d) }) {
            n += 1
            d = Calendar.current.date(byAdding: .day, value: -1, to: d)!
        }
        return n
    }

    func weekStat(value: String, unit: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value).font(.inter(size: 22, weight: .bold).monospacedDigit())
                    .lineLimit(1).minimumScaleFactor(0.65).layoutPriority(1)
                Text(unit).font(.inter(.caption)).foregroundStyle(Palette.muted)
                    .lineLimit(1).minimumScaleFactor(0.65)
            }
            Text(label).font(.inter(.caption2)).foregroundStyle(Palette.muted)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Poids

    /// Pesées des 30 derniers jours (pour la courbe).
    var recentWeights: [WeightEntry] {
        let from = Calendar.current.date(byAdding: .day, value: -30, to: Date()) ?? Date()
        return store.weightEntries.filter { $0.date >= from }.sorted { $0.date < $1.date }
    }
    var latestWeight: WeightEntry? { store.latestWeight }
    var firstWeight: WeightEntry? { store.weightEntries.min(by: { $0.date < $1.date }) }
    /// Variation depuis la première mesure (nil s'il n'y a qu'une pesée).
    var weightChange: Double? {
        guard let l = latestWeight, let f = firstWeight, l.id != f.id else { return nil }
        return l.kg - f.kg
    }

    @ViewBuilder var weekSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Cette semaine", systemImage: "calendar").font(.inter(.headline))
                Spacer()
                if streak >= 2 {
                    Label("\(streak) jours d'affilée", systemImage: "flame.fill")
                        .font(.inter(.caption, .semibold)).foregroundStyle(Palette.amber)
                }
            }
            let statsLayout = dynamicTypeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
                : AnyLayout(HStackLayout(spacing: 0))
            statsLayout {
                weekStat(value: "\(Int(Units.energyValue(avgKcal).rounded()))", unit: "\(Units.energy) / \(String(localized: "jour"))", label: String(localized: "Moyenne"))
                if !dynamicTypeSize.isAccessibilitySize { Divider().padding(.horizontal, 8) }
                weekStat(value: "\(trackedDays.count)", unit: String(localized: "/ 7 jours"), label: String(localized: "Jours suivis"))
                if !dynamicTypeSize.isAccessibilitySize { Divider().padding(.horizontal, 8) }
                weekStat(value: "\(streak)", unit: streak > 1 ? String(localized: "jours") : String(localized: "jour"), label: String(localized: "Série"))
            }
        }
        .padding(18)
        .frame(maxWidth: 680)
        .card(24)
        .frame(maxWidth: .infinity, alignment: .center)
    }
    var body: some View {
        NavigationStack {
            List {
                if days.isEmpty {
                    ContentUnavailableView("Rien pour l’instant", systemImage: "clock", description: Text("Vos repas apparaîtront ici, jour par jour."))
                } else {
                    Section {
                        if PremiumAccess.effective {
                            weekSummary.listRowBackground(Color.clear).listRowInsets(EdgeInsets())
                        } else {
                            NavigationLink { PaywallView() } label: {
                                Label("Résumé hebdomadaire détaillé — Premium", systemImage: "crown.fill")
                            }.listRowBackground(Color.clear)
                        }
                    }
                    Section("Calories, 7 derniers jours") {
                        Chart {
                            ForEach(week) { w in
                                BarMark(x: .value("Jour", w.id, unit: .day), y: .value(LocalizedStringKey(Units.energy), Units.energyValue(w.kcal)))
                                    .foregroundStyle(w.kcal > store.goal.kcal ? Palette.amber : Palette.primary).cornerRadius(5)
                            }
                            RuleMark(y: .value("Objectif", Units.energyValue(store.goal.kcal))).lineStyle(StrokeStyle(lineWidth: 1, dash: [4])).foregroundStyle(Palette.muted)
                        }
                        .chartXAxis { AxisMarks(values: .stride(by: .day)) { _ in AxisValueLabel(format: .dateTime.weekday(.narrow).locale(Locale.current)) } }
                        .frame(height: 160)
                    }
                    Section("Répartition des macros, 7 jours") {
                        Chart(split) { s in
                            SectorMark(angle: .value("g", s.v), innerRadius: .ratio(0.62), angularInset: 2).foregroundStyle(by: .value("Macro", s.id)).cornerRadius(4)
                        }
                        .chartForegroundStyleScale([String(localized: "Protéines"): Palette.coral, String(localized: "Lipides"): Palette.amber, String(localized: "Glucides"): Palette.teal])
                        .frame(height: 170)
                    }
                }
                Section("Poids") {
                    if store.weightEntries.isEmpty {
                        Text("Aucune pesée pour l'instant.").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        Button { showWeightForm = true } label: { Label("Ajouter une pesée", systemImage: "plus.circle.fill") }
                    } else {
                        if let latest = latestWeight {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(Units.weightText(latest.kg))
                                        .font(.inter(size: 22, weight: .bold).monospacedDigit())
                                    if let change = weightChange, let first = firstWeight {
                                        Text(String(format: String(localized: "%@ depuis le %@"), "\(change >= 0 ? "+" : "−")\(Units.weightText(abs(change)))", frDate(first.date, "d MMM")))
                                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                                    }
                                }
                                Spacer()
                                Button { showWeightForm = true } label: { Label("Pesée", systemImage: "plus.circle.fill") }
                            }
                        }
                        Chart(recentWeights) { w in
                            LineMark(x: .value("Jour", w.date, unit: .day), y: .value(LocalizedStringKey(Units.weight), Units.weightValue(w.kg)))
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Palette.teal)
                            PointMark(x: .value("Jour", w.date, unit: .day), y: .value(LocalizedStringKey(Units.weight), Units.weightValue(w.kg)))
                                .foregroundStyle(Palette.teal)
                        }
                        .chartYScale(domain: .automatic(includesZero: false))
                        .frame(height: 140)
                    }
                }
                ForEach(days, id: \.self) { d in
                    Section {
                        ForEach(Meal.allCases) { m in
                            let items = store.list(d, m)
                            if !items.isEmpty {
                                HStack(alignment: .top, spacing: 12) {
                                    Image(systemName: m.icon).foregroundStyle(m.color).frame(width: 24)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(m.title).font(.inter(.subheadline, .semibold))
                                        Text(items.map(\.name).joined(separator: ", ")).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                                    }
                                    Spacer()
                                    Text("\(Int(Units.energyValue(store.total(d, m).kcal).rounded()))").font(.inter(.footnote).monospacedDigit())
                                }
                            }
                        }
                    } header: {
                        HStack { Text(frDate(d, "EEEE d MMMM")); Spacer(); Text(Units.energyText(store.total(d).kcal)).font(.inter(.body).monospacedDigit()) }.textCase(nil)
                    }
                }
            }.scrollContentBackground(.hidden).background(Palette.cream).navigationTitle("Historique").navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showWeightForm) { WeightEntryForm() }
        }
    }
}



/// Ligne volume en ml : valeur exacte tapée au clavier (tap sur le
/// nombre) ou ajustée au stepper, bornée à la validation.
struct MlStepperRow: View {
    let title: LocalizedStringKey
    @Binding var value: Int
    let range: ClosedRange<Int>
    let step: Int
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        HStack {
            Text(title)
            Spacer()
            TextField(Units.portion == "oz" ? "fl oz" : "ml", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 64)
                .focused($focused)
                .onSubmit { commit() }
            Text(Units.portion == "oz" ? "fl oz" : "ml").foregroundStyle(Palette.muted)
            Stepper("", value: $value, in: range, step: Units.portion == "oz" ? 30 : step).labelsHidden()
        }
        .onAppear { text = displayText }
        .onChange(of: value) { _, _ in if !focused { text = displayText } }
        .onChange(of: focused) { _, f in if !f { commit() } }
    }

    var displayText: String {
        Units.portion == "oz" ? Units.decimal(Double(value) / 29.5735, digits: 1) : "\(value)"
    }
    func commit() {
        if let v = Units.parseDecimal(text) {
            let ml = Units.portion == "oz" ? v * 29.5735 : v
            value = min(range.upperBound, max(range.lowerBound, Int(ml.rounded())))
        }
        text = displayText
    }
}

struct SettingsView: View {
    @Environment(Store.self) var store
    @AppStorage("healthSyncEnabled") private var healthSync = false
    @AppStorage("healthActivityDeduct") private var healthActivityDeduct = false
    @AppStorage("healthStepsGoal") private var healthStepsGoal = 8000
    @AppStorage("healthActivityVisible") private var healthActivityVisible = true
    @State private var healthStatus: HealthKitManager.Status = .unknown
    @State private var wipe = false
    @State private var showSupportMail = false
    @State private var showSupportFallback = false
    @AppStorage(MealPlan.versionKey) private var mealPlanVersion = 0
    /// Incrémentée quand les macros sont remplacées en bloc (profil,
    /// recalcul) pour que les champs grammes/calories affichent
    /// immédiatement les nouvelles valeurs.
    @State private var goalRevision = 0
    @AppStorage("waterVisible") private var waterVisible = true
    @AppStorage("waterGoalOverrideMl") private var waterGoalOverrideMl = 0
    @AppStorage("glassMl") private var glassMl = 250
    @AppStorage("glassLabel") private var glassLabel = "Verre"
    @AppStorage("macroProfile") private var macroProfileRaw = "standard"
    @AppStorage("unitWeight") private var unitWeight = Units.defaultWeight
    @AppStorage("unitHeight") private var unitHeight = Units.defaultHeight
    @AppStorage("unitEnergy") private var unitEnergy = Units.defaultEnergy
    @AppStorage("unitPortion") private var unitPortion = Units.defaultPortion
    @State private var nCiqual = Ciqual.rows.count
    @AppStorage(ShoppingList.chosenTitleKey) private var remindersListTitle = ""
    @State private var remindersLists: [(id: String, title: String)] = []
    @State private var remindersAccessDenied = false
    @State private var remindersMessage: String?
    @State private var remindersListsRequested = false
    // MARK: - Mon profil
    @State private var firstName = ""
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date()
    @State private var sex: Sexe = .homme
    @State private var heightText = ""
    @State private var weightText = ""
    @State private var activity: ActivityLevel = .light
    @State private var goal: Goal = .maintain
    @State private var pace = 0.5
    @State private var targetWeightText = ""
    @State private var recalcResult: Macros?
    @State private var showRecalc = false
    @State private var profileLoaded = false
    // MARK: - Jeûne intermittent
    @State private var fastingMode: FastingMode = .off
    @State private var windowStartDate = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: Date()) ?? Date()
    @State private var customFastingHours = 16
    @State private var fastingLoaded = false

    var parsedHeight: Double? { Units.heightCm(fromInput: heightText) }
    var parsedWeight: Double? {
        Units.parseDecimal(weightText).map { Units.weightKg(fromDisplay: $0) }
    }
    /// Poids cible saisi (nil si le champ est vide).
    var parsedTargetWeight: Double? {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        return Units.parseDecimal(t).map { Units.weightKg(fromDisplay: $0) }
    }
    /// Vrai quand le champ poids cible est vide ou contient un poids valide.
    var targetWeightFieldValid: Bool {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return true }
        guard let v = parsedTargetWeight, (30...250).contains(v) else { return false }
        return true
    }
    var profileAge: Int { NutritionCalc.age(birthDate: birthDate) }
    /// Profil déjà créé avant l'alignement 16+ : sa date de naissance
    /// enregistrée reste acceptée telle quelle (données intactes) ;
    /// seule une nouvelle date donnant moins de 16 ans est refusée.
    var birthDateUnchanged: Bool {
        store.profile.map { Calendar.current.isDate($0.birthDate, inSameDayAs: birthDate) } ?? false
    }
    var profileValidationMessage: String? {
        if firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return String(localized: "Indiquez votre prénom.") }
        if birthDate > Date() || profileAge > 100 || (profileAge < 16 && !birthDateUnchanged) { return String(localized: "assiette est réservée aux 16 ans et plus. Vérifiez la date de naissance (âge entre 16 et 100 ans).") }
        guard let h = parsedHeight, (120...230).contains(h) else { return String(format: String(localized: "Indiquez une taille entre %@ et %@."), Units.heightText(120), Units.heightText(230)) }
        guard let w = parsedWeight, (30...250).contains(w) else { return String(format: String(localized: "Indiquez un poids entre %@ et %@."), Units.weightText(30), Units.weightText(250)) }
        guard targetWeightFieldValid else { return String(format: String(localized: "Indiquez un poids cible entre %@ et %@ (ou laissez vide)."), Units.weightText(30), Units.weightText(250)) }
        return nil
    }
    var profileValid: Bool { profileValidationMessage == nil }
    var builtProfile: UserProfile? {
        guard profileValid, let h = parsedHeight, let w = parsedWeight else { return nil }
        return UserProfile(firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                           birthDate: birthDate, sex: sex, heightCm: h, weightKg: w,
                           activity: activity, goal: goal,
                           paceKgPerWeek: pace, targetWeightKg: parsedTargetWeight)
    }
    /// Remplit les champs depuis le profil enregistré (une seule fois).
    func loadProfileFields() {
        guard !profileLoaded, let p = store.profile else { return }
        profileLoaded = true
        firstName = p.firstName; birthDate = p.birthDate; sex = p.sex
        heightText = Units.heightInputText(p.heightCm)
        weightText = Units.decimal(Units.weightValue(p.weightKg), digits: 1)
        activity = p.activity; goal = p.goal
        pace = p.paceKgPerWeek
        targetWeightText = p.targetWeightKg.map { Units.decimal(Units.weightValue($0), digits: 1) } ?? ""
    }
    /// Enregistre le profil quand il est valide (sans toucher aux objectifs).
    func syncProfileIfValid() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
    }
    /// Recalcule les objectifs d'après le profil et les applique.
    /// Les calories viennent du profil (Mifflin-St Jeor, activité,
    /// objectif, rythme), puis la répartition suit le profil
    /// d'objectifs nutritionnels sélectionné : recalculer ne doit
    /// jamais revenir en douce à la répartition par défaut en
    /// gardant « Hyper protéiné » (ou un autre profil) coché.
    func recalculateGoals() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
        let base = NutritionCalc.recommendedGoal(p)
        let prof = MacroProfile(rawValue: macroProfileRaw) ?? .standard
        // « Par défaut » garde le calcul complet (protéines selon le
        // poids, bonus muscle inclus) ; les autres profils appliquent
        // leurs pourcentages aux calories recalculées.
        recalcResult = prof == .standard
            ? base
            : prof.apply(kcal: base.kcal, weightKg: p.weightKg)
        store.goal = recalcResult!
        goalRevision += 1
        store.save()
        showRecalc = true
    }
    /// Remplit les champs jeûne depuis les réglages enregistrés (une seule fois).
    func loadFastingFields() {
        guard !fastingLoaded else { return }
        fastingLoaded = true
        let f = store.fasting
        fastingMode = f.mode
        customFastingHours = f.customFastingHours
        windowStartDate = Calendar.current.date(bySettingHour: f.windowStartHour, minute: f.windowStartMinute, second: 0, of: Date()) ?? Date()
    }
    /// Enregistre les réglages de jeûne. Si le jeûne change vraiment
    /// (mode, début de fenêtre, durée), il propose automatiquement les
    /// repas de la fenêtre dans Répartition ; les corrections manuelles
    /// faites ensuite dans Répartition ne sont pas écrasées tant que le
    /// jeûne ne change pas. Le simple chargement de la page (valeurs
    /// identiques aux réglages enregistrés) ne propose rien.
    func syncFasting() {
        let hour = Calendar.current.component(.hour, from: windowStartDate)
        let minute = Calendar.current.component(.minute, from: windowStartDate)
        let new = FastingSettings(mode: fastingMode, windowStartHour: hour, windowStartMinute: minute, customFastingHours: customFastingHours)
        let old = store.fasting
        store.updateFasting(new)
        if new.mode != old.mode || new.windowStartHour != old.windowStartHour
            || new.windowStartMinute != old.windowStartMinute
            || new.customFastingHours != old.customFastingHours {
            MealPlan.applyFastingProposal(fasting: new)
        }
    }
    /// Résumé de la fenêtre de repas (« Fenêtre de repas : 12:30 – 20:30 (8 h) · jeûne 16 h »).
    var fastingSummary: String {
        let hour = Calendar.current.component(.hour, from: windowStartDate)
        let minute = Calendar.current.component(.minute, from: windowStartDate)
        let f = FastingSettings(mode: fastingMode, windowStartHour: hour, windowStartMinute: minute, customFastingHours: customFastingHours)
        guard let eat = f.eatingHours, let fast = f.fastingHours else { return "" }
        let end = (f.windowStartHour + eat) % 24
        return String(format: String(localized: "Fenêtre de repas : %@ – %@ (%lld h) · jeûne %lld h."), String(format: "%02d:%02d", f.windowStartHour, f.windowStartMinute), String(format: "%02d:%02d", end, f.windowStartMinute), eat, fast)
    }
    var healthStatusText: String {
        switch healthStatus {
        case .unknown: return String(localized: "Autorisation non demandée.")
        case .unavailable: return String(localized: "Apple Santé n'est pas disponible sur cet appareil.")
        case .authorized: return String(localized: "Autorisé : repas détaillés, eau, pesées et taille sont envoyés vers Santé ; votre poids et votre activité Santé sont lus.")
        case .denied: return String(localized: "Refusé : autorisez assiette dans Réglages > Santé > Accès aux données.")
        }
    }
    /// Relit le statut Santé et garde le toggle cohérent avec l'autorisation.
    func refreshHealthStatus() {
        Task { @MainActor in
            HealthKitManager.shared.refreshStatus()
            healthStatus = HealthKitManager.shared.status
            // Si l'autorisation a été retirée entre-temps, le toggle ne doit
            // pas rester activé alors que rien ne se synchronise.
            if healthSync && (healthStatus == .denied || healthStatus == .unavailable) {
                healthSync = false
            }
        }
    }

    // MARK: - Accueil des réglages (catégories)

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    NavigationLink { profilPage } label: {
                        settingsRow("Profil", icon: "person.fill",
                                    value: store.profile?.firstName ?? String(localized: "À compléter"))
                    }
                    NavigationLink { objectifsPage } label: {
                        settingsRow("Mes objectifs", icon: "target",
                                    value: "\(Units.energyText(store.goal.kcal)) · P \(Int(store.goal.p)) · L \(Int(store.goal.l)) · G \(Int(store.goal.g))")
                    }
                }
                Section("Préférences") {
                    NavigationLink { jeunePage } label: {
                        settingsRow("Jeûne intermittent", icon: "timer",
                                    value: fastingMode == .off ? String(localized: "Désactivé") : fastingMode.title)
                    }
                    NavigationLink { repartitionPage } label: {
                        settingsRow("Répartition des calories", icon: "chart.pie.fill",
                                    value: String(format: String(localized: "%lld repas"), MealPlan.activeMeals(fasting: store.fasting).count))
                    }
                    NavigationLink { journalEauPage } label: {
                        settingsRow("Journal et suivi de l'eau", icon: "drop.fill",
                                    value: waterVisible ? Units.waterText(store.waterGoalMl) : String(localized: "Masqué"))
                    }
                    NavigationLink { listeCoursesPage } label: {
                        settingsRow("Liste de courses", icon: "cart.fill",
                                    value: remindersListTitle.isEmpty ? String(localized: "Courses") : remindersListTitle)
                    }
                    NavigationLink { unitesPage } label: {
                        settingsRow("Unités de mesure", icon: "ruler.fill",
                                    value: "\(unitWeight) · \(Units.heightLabel) · \(unitEnergy) · \(unitPortion)")
                    }
                    NavigationLink { santePage } label: {
                        settingsRow("Apple Santé", icon: "heart.fill",
                                    value: healthSync ? String(localized: "Activée") : String(localized: "Désactivée"))
                    }
                    NavigationLink { iaPage } label: {
                        settingsRow("Intelligence artificielle", icon: "sparkles",
                                    value: String(localized: "Intégrée"))
                    }
                }
                Section("Premium") {
                    NavigationLink { PaywallView() } label: {
                        settingsRow("assiette premium", icon: "crown.fill", value: String(localized: "En France :\n1,99 €/mois · 19,99 €/an"))
                    }
                }
                Section("Autre") {
                    NavigationLink { CorrectionsSettingsView() } label: {
                        settingsRow("Corrections et envois", icon: "pencil",
                                    value: (CorrectionStore.shared.corrections.count
                                            + CorrectionStore.shared
                                                .customFoodSubmissions.count) == 0
                                        ? "" : "\(CorrectionStore.shared.corrections.count + CorrectionStore.shared.customFoodSubmissions.count)")
                    }
                    NavigationLink { basesPage } label: {
                        settingsRow("Bases alimentaires", icon: "book.fill",
                                    value: String(format: String(localized: "CIQUAL · %lld aliments"), nCiqual))
                    }
                    NavigationLink { LegalTextView(title: "Confidentialité", body_: LegalTexts.privacy) } label: {
                        settingsRow("Politique de confidentialité", icon: "lock.fill", value: "")
                    }
                    NavigationLink { LegalTextView(title: "Conditions", body_: LegalTexts.terms) } label: {
                        settingsRow("Conditions d'utilisation", icon: "doc.text.fill", value: "")
                    }
                    Button { openSupportMail() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill").font(.inter(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                                .frame(width: 32, height: 32)
                                .background(Palette.teal.opacity(0.28), in: Circle())
                            Text("Signaler un problème ou une suggestion").foregroundStyle(Palette.ink)
                            Spacer()
                            Image(systemName: "chevron.right").font(.inter(.footnote, .semibold)).foregroundStyle(Palette.muted)
                        }
                    }
                    Button(role: .destructive) { wipe = true } label: {
                        Label("Effacer tout le journal", systemImage: "trash")
                    }
                    HStack {
                        Text("Version").foregroundStyle(Palette.ink)
                        Spacer()
                        Text(appVersion)
                            .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                    }
                }
                // Signature du studio affranchi, commune à ses apps.
                Section {
                    VStack(spacing: 4) {
                        Link(destination: URL(string: "https://affranchi.pages.dev")!) {
                            Text(verbatim: "fait avec 💛 par affranchi.app")
                                .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        }
                        Text(verbatim: "© 2026 affranchi — tous droits réservés")
                            .font(.inter(.caption2)).foregroundStyle(Palette.muted)
                    }
                    .frame(maxWidth: .infinity, alignment: .center)
                    .listRowBackground(Color.clear)
                }
            }
            .scrollContentBackground(.hidden).background(Palette.cream)
            .navigationTitle("Réglages")
            .onAppear {
                loadProfileFields()
                loadFastingFields()
                refreshHealthStatus()
            }
            .confirmationDialog("Effacer tout le journal ?", isPresented: $wipe, titleVisibility: .visible) {
                Button("Effacer", role: .destructive) { store.entries = []; store.save() }
            }
            .sheet(isPresented: $showSupportMail) {
                SupportMailView(isPresented: $showSupportMail,
                                recipient: "contact.affranchi.app@gmail.com",
                                subject: supportSubject, body: supportBody)
                    .ignoresSafeArea()
            }
            .alert("Aucun compte mail configuré", isPresented: $showSupportFallback) {
                Button("OK", role: .cancel) { }
            } message: {
                Text("L'adresse contact.affranchi.app@gmail.com et les informations techniques ont été copiées. Collez-les dans votre application mail.")
            }
        }
        .keyboardDismissToolbar()
    }

    // MARK: - Support (problème / suggestion)

    var supportSubject: String { String(localized: "assiette — problème / suggestion") }

    /// Corps pré-rempli : espace libre en haut pour écrire, informations
    /// techniques en bas pour aider au diagnostic.
    var supportBody: String {
        """
        \n\n
        —
        assiette \(appVersion)
        \(String(format: String(localized: "Modèle : %@"), deviceModelIdentifier))
        iOS : \(UIDevice.current.systemVersion)
        """
    }

    var deviceModelIdentifier: String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let identifier = withUnsafePointer(to: &systemInfo.machine) {
            $0.withMemoryRebound(to: CChar.self, capacity: 1) { String(validatingUTF8: $0) }
        }
        return identifier ?? UIDevice.current.model
    }

    func openSupportMail() {
        if MFMailComposeViewController.canSendMail() {
            showSupportMail = true
        } else {
            // Repli sans compte mail : adresse, objet et corps copiés,
            // à coller dans n'importe quelle application mail.
            UIPasteboard.general.string = """
            contact.affranchi.app@gmail.com

            Objet : \(supportSubject)
            \(supportBody)
            """
            showSupportFallback = true
        }
    }

    var appVersion: String {
        let v = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "—"
        let b = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "—"
        return "\(v) (\(b))"
    }

    /// Ligne de catégorie : icône + titre à gauche, valeur actuelle à droite.
    func settingsRow(_ title: String, icon: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon).font(.inter(.subheadline, .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 32, height: 32)
                .background([Palette.coral, Palette.primary, Palette.amber, Palette.lavender, Palette.teal][abs(title.hashValue) % 5].opacity(0.28), in: Circle())
            Text(LocalizedStringKey(title)).foregroundStyle(Palette.ink)
            Spacer()
            Text(value).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                .multilineTextAlignment(.trailing)
        }
    }


    // MARK: - Liste de courses (Rappels)

    var listeCoursesPage: some View {
        Form {
            Section {
                if remindersAccessDenied {
                    Text("Autorisez l'accès aux rappels dans Réglages de l'iPhone.")
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                } else if remindersLists.isEmpty {
                    Button("Afficher mes listes de rappels") {
                        Task { remindersListsRequested = true; await loadRemindersLists() }
                    }
                } else {
                    ForEach(remindersLists, id: \.id) { list in
                        Button {
                            if let cal = EKEventStore().calendars(for: .reminder)
                                .first(where: { $0.calendarIdentifier == list.id }) {
                                ShoppingList.choose(cal)
                                remindersListTitle = cal.title
                            }
                        } label: {
                            HStack {
                                Text(list.title).foregroundStyle(Palette.ink)
                                Spacer()
                                if list.title == remindersListTitle {
                                    Image(systemName: "checkmark")
                                        .font(.inter(.footnote, .semibold))
                                        .foregroundStyle(Palette.primary)
                                }
                            }
                        }
                    }
                }
            } header: { Text("Liste de destination dans Rappels") } footer: {
                Text("Les courses envoyées depuis l'onglet Semaine et les recettes arrivent dans la liste choisie. Sans choix, assiette utilise votre liste « Courses » si elle existe, sinon la liste par défaut de Rappels.")
            }
            if !remindersLists.contains(where: {
                $0.title.trimmingCharacters(in: .whitespaces).localizedCaseInsensitiveCompare("Courses") == .orderedSame
            }) && !remindersLists.isEmpty {
                Section {
                    Button("Créer la liste « Courses » dans Rappels") {
                        Task {
                            remindersMessage = await ShoppingList.createCoursesList()
                            remindersListTitle = ShoppingList.chosenTitle ?? remindersListTitle
                            await loadRemindersLists()
                        }
                    }
                }
            }
            if let remindersMessage {
                Section { Text(remindersMessage).font(.inter(.footnote)).foregroundStyle(Palette.muted) }
            }
        }
        .scrollContentBackground(.hidden).background(Palette.cream)
        .navigationTitle("Liste de courses")
        .task { await loadRemindersLists() }
    }

    func loadRemindersLists() async {
        let store = EKEventStore()
        let status = EKEventStore.authorizationStatus(for: .reminder)
        if status == .denied || status == .restricted {
            remindersAccessDenied = true
            return
        }
        if status != .fullAccess {
            // Première ouverture du réglage : on ne demande l'accès que
            // si l'utilisateur a tapé « Afficher mes listes » (appel
            // explicite), jamais automatiquement à l'ouverture.
            guard remindersListsRequested else { return }
            let granted = (try? await store.requestFullAccessToReminders()) ?? false
            guard granted else { remindersAccessDenied = true; return }
        }
        remindersLists = ShoppingList.availableLists(store)
            .map { (id: $0.calendarIdentifier, title: $0.title) }
        if remindersListTitle.isEmpty,
           let dest = ShoppingList.destinationList(store) {
            remindersListTitle = dest.title
        }
    }

    // MARK: - Profil

    var profilPage: some View {
        Form {
            Section {
                TextField("Prénom", text: $firstName).autocorrectionDisabled()
                    .onChange(of: firstName) { _, _ in syncProfileIfValid() }
                DatePicker("Date de naissance", selection: $birthDate, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.compact)
                    .onChange(of: birthDate) { _, _ in syncProfileIfValid() }
                Picker("Sexe", selection: $sex) {
                    ForEach(Sexe.allCases) { Text($0.title).tag($0) }
                }.pickerStyle(.segmented)
                    .onChange(of: sex) { _, _ in syncProfileIfValid() }
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(format: String(localized: "Taille (%@)"), Units.heightLabel)).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        TextField(Units.height == "in" ? "5'11" : "180", text: $heightText).keyboardType(Units.height == "in" ? .numbersAndPunctuation : .decimalPad)
                            .onChange(of: heightText) { _, _ in syncProfileIfValid() }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(format: String(localized: "Poids (%@)"), unitWeight)).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                        TextField(Units.weight == "lb" ? "176" : "80", text: $weightText).keyboardType(.decimalPad)
                            .onChange(of: weightText) { _, _ in syncProfileIfValid() }
                    }
                }
                if let msg = profileValidationMessage {
                    Text(msg).font(.inter(.footnote)).foregroundStyle(.red)
                }
            } header: { Text("Mon profil") } footer: {
                Text("Le prénom sert à vous saluer dans l'app. Après un changement de profil, pensez à recalculer vos objectifs dans « Mes objectifs ».")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Profil")
        .keyboardDismissToolbar()
    }

    // MARK: - Mes objectifs

    /// Liaison vers un champ des objectifs quotidiens, enregistrée à chaque changement.
    func goalBinding(_ keyPath: WritableKeyPath<Macros, Double>) -> Binding<Double> {
        Binding(get: { store.goal[keyPath: keyPath] },
                set: { store.goal[keyPath: keyPath] = $0; store.save() })
    }
    /// Objectif énergétique saisi dans l'unité affichée (kcal ou kJ),
    /// enregistré en kcal comme toutes les données.
    var energyGoalBinding: Binding<Double> {
        Binding(get: { Units.energyValue(store.goal.kcal) },
                set: { store.goal.kcal = Units.energy == "kJ" ? $0 / 4.184 : $0; store.save() })
    }
    /// Part d'un macro dans l'objectif calorique, en pourcentage entier.
    func macroPercent(_ macroKcal: Double) -> Int {
        store.goal.kcal > 0 ? Int((macroKcal / store.goal.kcal * 100).rounded()) : 0
    }
    /// Calories que représentent les trois macros (4P + 9L + 4G).
    var macrosKcal: Double { 4 * store.goal.p + 9 * store.goal.l + 4 * store.goal.g }

    /// Ligne d'objectif nutritionnel : grammes précis au clavier, pas de 1 g
    /// au stepper, et part en pourcentage de l'objectif calorique.
    func macroGoalRow(_ title: String, _ keyPath: WritableKeyPath<Macros, Double>,
                      kcalPerGram: Double, range: ClosedRange<Double>) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text("\(macroPercent(store.goal[keyPath: keyPath] * kcalPerGram)) %")
                .font(.inter(.subheadline)).foregroundStyle(Palette.muted)
            TextField("g", value: goalBinding(keyPath), format: .number.precision(.fractionLength(0)))
                .id("\(title)-\(goalRevision)")
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 52)
            Text("g").foregroundStyle(Palette.muted)
            Stepper("", value: goalBinding(keyPath), in: range, step: 1).labelsHidden()
        }
    }

    /// Applique un profil d'objectifs : macros recalculées pour les
    /// calories actuelles, visibles immédiatement dans les champs
    /// ci-dessus, sur l'accueil et dans « Derniers objectifs calculés ».
    func applyMacroProfile(_ prof: MacroProfile) {
        macroProfileRaw = prof.rawValue
        store.goal = prof.apply(kcal: store.goal.kcal, weightKg: store.profile?.weightKg)
        recalcResult = store.goal
        goalRevision += 1
        store.save()
    }

    var objectifsPage: some View {
        Form {
            Section {
                GoalCardPicker(selection: $goal)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)
                    .onChange(of: goal) { _, _ in syncProfileIfValid() }
                if goal.needsPace {
                    Picker("Rythme", selection: $pace) {
                        Text(Units.paceText(0.25)).tag(0.25)
                        Text(Units.paceText(0.5)).tag(0.5)
                        Text(Units.paceText(0.75)).tag(0.75)
                    }.pickerStyle(.segmented)
                        .onChange(of: pace) { _, _ in syncProfileIfValid() }
                    TextField(String(format: String(localized: "Poids cible (%@, facultatif)"), unitWeight), text: $targetWeightText)
                        .keyboardType(.decimalPad)
                        .onChange(of: targetWeightText) { _, _ in syncProfileIfValid() }
                }
            } header: { Text("Objectif") }
            Section {
                ActivityCardPicker(selection: $activity)
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                    .listRowBackground(Color.clear)
                    .onChange(of: activity) { _, _ in syncProfileIfValid() }
            } header: { Text("Niveau d'activité") }
            Section {
                HStack {
                    Text("Calories")
                    Spacer()
                    TextField(unitEnergy, value: energyGoalBinding, format: .number.precision(.fractionLength(0)))
                        .id("kcal-\(goalRevision)")
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                    Text(unitEnergy).foregroundStyle(Palette.muted)
                    Stepper("", value: energyGoalBinding, in: Units.energyValue(1000)...Units.energyValue(5000), step: unitEnergy == "kJ" ? 40 : 10).labelsHidden()
                }
            } header: { Text("Objectif calorique") } footer: {
                Text(String(format: String(localized: "Saisissez le nombre exact au clavier, ou ajustez par pas de %@."), unitEnergy == "kJ" ? "40 kJ" : "10 kcal"))
            }
            Section {
                VStack(spacing: 12) {
                    ForEach(MacroProfile.allCases) { prof in
                        ChoiceCard(title: prof.title, detail: prof.detail,
                                   selected: macroProfileRaw == prof.rawValue) {
                            applyMacroProfile(prof)
                        }
                    }
                }
                .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 4, trailing: 16))
                .listRowBackground(Color.clear)
            } header: { Text("Profil d'objectifs nutritionnels") } footer: {
                Text("Choisir un profil recalcule protéines, lipides et glucides pour vos calories actuelles, sans changer les calories. Vous pouvez ensuite ajuster les grammes à la main ci-dessous.")
            }
            Section {
                macroGoalRow(String(localized: "Protéines"), \.p, kcalPerGram: 4, range: 0...400)
                macroGoalRow(String(localized: "Lipides"), \.l, kcalPerGram: 9, range: 0...300)
                macroGoalRow(String(localized: "Glucides"), \.g, kcalPerGram: 4, range: 0...600)
                HStack {
                    Text("Total des macros")
                    Spacer()
                    Text("\(Units.energyText(macrosKcal)) · \(macroPercent(macrosKcal)) %")
                        .foregroundStyle(Palette.muted)
                }
                if abs(macrosKcal - store.goal.kcal) > max(50, store.goal.kcal * 0.05) {
                    Text(String(format: String(localized: "Écart de %@ avec l'objectif calorique : ajustez les grammes ou les calories pour les faire correspondre."), Units.energyText(abs(macrosKcal - store.goal.kcal))))
                        .font(.inter(.footnote)).foregroundStyle(Palette.amber)
                }
            } header: { Text("Objectifs nutritionnels") } footer: {
                Text("Grammes précis au clavier ou par pas de 1 g. Le pourcentage est la part de chaque macro dans l'objectif calorique.")
            }
            Section {
                if let msg = profileValidationMessage {
                    Text(msg).font(.inter(.footnote)).foregroundStyle(.red)
                }
                Button("Recalculer mes objectifs") { recalculateGoals() }
                    .disabled(!profileValid)
                if let r = recalcResult {
                    Text(String(format: String(localized: "Derniers objectifs calculés : %@ · P %lld g · L %lld g · G %lld g"), Units.energyText(r.kcal), Int(r.p), Int(r.l), Int(r.g)))
                        .font(.inter(.footnote).monospacedDigit()).foregroundStyle(Palette.muted)
                }
                if recalcResult != nil, let p = builtProfile, let weeks = p.estimatedWeeksToTarget, let target = p.targetWeightKg {
                    Text(String(format: String(localized: "À ce rythme, environ %lld semaine pour atteindre %@."), weeks, Units.weightText(target)))
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                }
            } footer: {
                Text("Le recalcul repart de votre profil (formule de Mifflin-St Jeor, activité, objectif et rythme ci-dessus), applique la répartition du profil d'objectifs nutritionnels sélectionné et remplace les valeurs saisies à la main.")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Mes objectifs")
        .keyboardDismissToolbar()
        .onChange(of: store.goal) { _, g in
            // Bornes des saisies manuelles : une valeur hors plage est ramenée dedans.
            var c = g
            c.kcal = min(max(c.kcal, 1000), 5000)
            c.p = min(max(c.p, 0), 400)
            c.l = min(max(c.l, 0), 300)
            c.g = min(max(c.g, 0), 600)
            if c != g { store.goal = c }
            store.save()
        }
        .alert("Objectifs recalculés", isPresented: $showRecalc) {
            Button("OK", role: .cancel) {}
        } message: {
            if let r = recalcResult {
                Text(String(format: String(localized: "%@ · P %lld g · L %lld g · G %lld g\n\nCes valeurs sont maintenant vos objectifs quotidiens. Vous pouvez encore les ajuster précisément ci-dessus."), Units.energyText(r.kcal), Int(r.p), Int(r.l), Int(r.g)))
            }
        }
    }

    // MARK: - Jeûne intermittent

    var jeunePage: some View {
        Form {
            Section {
                Picker("Mode", selection: $fastingMode) {
                    ForEach(FastingMode.allCases) { Text($0.title).tag($0) }
                }
                .onChange(of: fastingMode) { _, _ in syncFasting() }
                if fastingMode != .off {
                    DatePicker("Début de la fenêtre de repas", selection: $windowStartDate, displayedComponents: .hourAndMinute)
                        .onChange(of: windowStartDate) { _, _ in syncFasting() }
                    if fastingMode == .custom {
                        Stepper("Jeûne : \(customFastingHours) h (repas : \(24 - customFastingHours) h)", value: $customFastingHours, in: 12...23)
                            .onChange(of: customFastingHours) { _, _ in syncFasting() }
                    }
                    Text(fastingSummary).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                }
            } header: { Text("Jeûne intermittent") } footer: {
                Text("Le jeûne ne change pas vos objectifs de calories : il organise seulement vos repas dans une fenêtre. Choisir un jeûne propose automatiquement les repas de la fenêtre dans « Répartition des calories » (par exemple 16:8 de midi à 20 h enlève le petit déjeuner) ; vous pouvez ensuite réactiver ou supprimer chaque repas là-bas. Si vous ajoutez un aliment hors fenêtre, l'app vous le signale sans vous en empêcher.")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Jeûne intermittent").navigationBarTitleDisplayMode(.inline)
        .keyboardDismissToolbar()
    }

    // MARK: - Apple Santé

    var santePage: some View {
        Form {
            Section {
                Toggle("Synchroniser avec Apple Santé", isOn: $healthSync)
                    .onChange(of: healthSync) { _, on in
                        if on {
                            Task { @MainActor in
                                await HealthKitManager.shared.requestAuthorization()
                                healthStatus = HealthKitManager.shared.status
                                // Refusé ou Santé indisponible : le toggle ne doit
                                // pas rester activé alors que rien ne se synchronise.
                                if healthStatus == .denied || healthStatus == .unavailable {
                                    healthSync = false
                                } else {
                                    // Premier usage : on lit tout de suite
                                    // le poids Santé pour la courbe/profil.
                                    store.syncHealthWeights()
                                }
                            }
                        }
                    }
                Text(healthStatusText).font(.inter(.footnote)).foregroundStyle(Palette.muted)
                // Explication sous l'option, pour éviter le double comptage.
                Toggle("Déduire l'activité du budget", isOn: $healthActivityDeduct)
                    .disabled(!healthSync)
                Toggle("Afficher l'activité sur l'accueil", isOn: $healthActivityVisible)
                    .disabled(!healthSync)
                Text("Masque la carte activité physique en bas de l'accueil (pas, distance, exercices). La synchronisation et la déduction du budget, si elle est activée, continuent en arrière-plan.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("Votre niveau d'activité du profil compte déjà vos calories brûlées du quotidien. Activez cette option surtout pour un sport en plus de votre journée habituelle, sinon ces calories seraient comptées deux fois.")
                    .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                HStack {
                    Text("Objectif de pas")
                    Spacer()
                    TextField(String(localized: "pas"), value: $healthStepsGoal, format: .number)
                        .keyboardType(.decimalPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 72)
                        .onSubmit { healthStepsGoal = min(max(healthStepsGoal, 1000), 20000) }
                    Text("/ jour").foregroundStyle(Palette.muted)
                    Stepper("", value: $healthStepsGoal, in: 1000...20000, step: 500).labelsHidden()
                }
                    .disabled(!healthSync)
            } header: { Text("Apple Santé") } footer: {
                Text("Vos repas sont écrits en détail dans Santé (calories, macros, fibres, sucres, graisses détaillées, vitamines et minéraux quand ils sont connus), uniquement pour les nouveaux ajouts, ainsi que votre eau, vos pesées et votre taille. Dans l'autre sens, votre poids Santé met à jour la courbe et votre profil, et votre activité du jour (pas, distance, calories brûlées, exercices) s'affiche sur l'accueil. Seuls les pas, la distance et les exercices sont affichés ; si la déduction est activée, seule l'énergie active augmente le budget, une fois. Supprimer ou modifier une entrée du journal supprime aussi les échantillons Santé écrits par assiette pour cette entrée (et réécrit les nouveaux en cas de modification) ; une pesée remplacée le même jour ne crée pas de doublon. Les données restent sur votre iPhone ; désactivez la synchro à tout moment, rien d'autre n'est effacé.")
            }
        }
        .navigationTitle("Apple Santé")
        .onAppear { refreshHealthStatus() }
    }

    // MARK: - Intelligence artificielle

    @AppStorage("aiConsent") private var aiConsent = "unknown"
    var iaPage: some View {
        Form {
            Section {
                Label("IA intégrée, aucune clé requise", systemImage: "sparkles")
                Toggle("Autoriser l'intelligence artificielle", isOn: Binding(
                    get: { aiConsent == "granted" },
                    set: { aiConsent = $0 ? "granted" : "refused" }))
            } footer: {
                Text("L'estimation par texte ou photo, l'analyse de journée ou de repas, le résumé hebdomadaire et l'aide à l'import de recettes envoient le contenu que vous soumettez (photo de plat, texte décrivant un repas, texte ou photo de recette à importer, résumé de votre journée ou de votre semaine avec vos objectifs), via notre serveur relais, à des services d'intelligence artificielle tiers qui le traitent uniquement pour produire la réponse. Selon le service qui répond, ce contenu peut être conservé temporairement par ce prestataire conformément à ses conditions, et certains services gratuits peuvent utiliser les données pour améliorer leurs modèles. N'envoyez pas d'informations sensibles ou identifiantes. Rien à configurer, aucune clé requise. Désactivez pour couper toutes les fonctions d'IA ; le reste de l'app fonctionne normalement.")
            }
            Section("Avertissement santé") {
                Text(healthDisclaimer).font(.inter(.footnote)).foregroundStyle(Palette.muted)
            }
        }
        .navigationTitle("Intelligence artificielle").navigationBarTitleDisplayMode(.inline)
    }


    // MARK: - Répartition des calories et repas

    var repartitionPage: some View {
        _ = mealPlanVersion
        let active = MealPlan.activeMeals(fasting: store.fasting)
        return Form {
            Section {
                ForEach(Meal.allCases) { m in
                    VStack(alignment: .leading, spacing: 6) {
                        Toggle(isOn: Binding(
                            get: { MealPlan.isActive(m, fasting: store.fasting) },
                            set: { MealPlan.setActive(m, $0, fasting: store.fasting) })) {
                            Label(m.title, systemImage: m.icon).foregroundStyle(m.color)
                        }
                        .disabled(active.count == 1 && active.contains(m))
                        if active.contains(m) {
                            Stepper(value: Binding(
                                get: { MealPlan.percent(m) },
                                set: { MealPlan.setPercent(m, $0) }),
                                in: 0...100, step: 5) {
                                Text(String(format: String(localized: "%lld %% réglés · %lld %% effectifs · %@"), MealPlan.percent(m), Int((m.share(among: active) * 100).rounded()), Units.energyText(Double(m.suggestedKcal(dailyGoal: store.goal.kcal, among: active)))))
                                    .font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
                            }
                        }
                    }
                }
            } header: { Text("Repas et répartition") } footer: {
                Text("Cette page décide des repas affichés et de leur part de calories. Supprimez un repas (collation ou autre) avec son interrupteur : ses calories sont réparties sur les repas restants, et les pourcentages effectifs sont recalculés pour totaliser 100 %. Choisir un jeûne propose automatiquement les repas de sa fenêtre, corrigeables ici ensuite. Un repas qui contient déjà des aliments reste toujours visible dans le journal.")
            }
            Section {
                Button("Réinitialiser la répartition") {
                    MealPlan.reset(fasting: store.fasting)
                }
            } footer: {
                Text(store.fasting.mode == .off
                     ? "Revient aux quatre repas et aux parts par défaut (25 / 35 / 30 / 10 %)."
                     : "Revient aux repas proposés par votre jeûne \(store.fasting.mode.title) et aux parts par défaut.")
            }
        }
        .navigationTitle("Répartition des calories").navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Journal et suivi de l'eau

    var journalEauPage: some View {
        Form {
            Section {
                Toggle("Afficher le suivi de la consommation d'eau", isOn: $waterVisible)
            } header: { Text("Suivi de l'eau") }
            if waterVisible {
                Section {
                    HStack {
                        Text("Objectif")
                        Spacer()
                        Text(waterGoalOverrideMl > 0 ? Units.waterText(waterGoalOverrideMl) : String(format: String(localized: "%@ (automatique)"), Units.waterText(store.waterGoalAutoMl)))
                            .foregroundStyle(Palette.muted)
                    }
                    MlStepperRow(title: "Objectif manuel",
                                 value: Binding(get: { waterGoalOverrideMl > 0 ? waterGoalOverrideMl : store.waterGoalAutoMl },
                                                set: { waterGoalOverrideMl = $0 }),
                                 range: 500...5000, step: 100)
                    if waterGoalOverrideMl > 0 {
                        Button("Revenir au calcul automatique") { waterGoalOverrideMl = 0 }
                    }
                } header: { Text("Objectif d'eau") } footer: {
                    Text(String(format: String(localized: "Automatique : %@ par %@ de poids%@. Modifiez-le manuellement comme les calories si vous buvez plus ou moins."), Units.volumeText(Units.weight == "lb" ? 35 / 2.20462 : 35), Units.weight == "lb" ? "lb" : String(localized: "kilo"), store.profile.map { " (\(Units.weightText($0.weightKg)) → \(Units.waterText(store.waterGoalAutoMl)))" } ?? ""))
                }
                Section {
                    Picker("Taille", selection: $glassLabel) {
                        Text("Verre").tag("Verre")
                        Text("Petite bouteille").tag("Petite bouteille")
                        Text("Grande bouteille").tag("Grande bouteille")
                        Text("Gourde").tag("Gourde")
                    }
                    .onChange(of: glassLabel) { _, v in
                        switch v {
                        case "Petite bouteille": glassMl = 500
                        case "Grande bouteille": glassMl = 1000
                        case "Gourde": glassMl = 750
                        default: glassMl = 250
                        }
                    }
                    MlStepperRow(title: "Volume", value: $glassMl, range: 50...2000, step: 50)
                } header: { Text("Verre") } footer: {
                    Text(String(format: String(localized: "Chaque goutte de la carte Eau vaut un %@ de %@."), NSLocalizedString(glassLabel, comment: "").lowercased(), Units.waterText(glassMl)))
                }
            }
        }
        .navigationTitle("Journal et suivi de l'eau").navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Unités de mesure

    var unitesPage: some View {
        Form {
            Section {
                Picker("Poids", selection: $unitWeight) {
                    Text("kg").tag("kg"); Text("lb").tag("lb")
                }
                Picker("Taille", selection: $unitHeight) {
                    Text("cm").tag("cm"); Text("ft/in").tag("in")
                }
                Picker("Valeur énergétique", selection: $unitEnergy) {
                    Text("kcal").tag("kcal"); Text("kJ").tag("kJ")
                }
                Picker("Portions", selection: $unitPortion) {
                    Text("g, ml").tag("g"); Text("oz, fl oz").tag("oz")
                }
            } footer: {
                Text("Par défaut, les unités suivent le pays de l'iPhone. Vous pouvez les changer ici : l'affichage suit partout (accueil, profil, pesées, portions, eau, widgets). Vos données restent enregistrées en kg, cm, kcal et grammes, et les grammes restent toujours affichés à côté des onces.")
            }
        }
        .navigationTitle("Unités de mesure")
        .onChange(of: unitEnergy) { _, _ in store.writeWidgetSnapshot() }
        .onChange(of: unitPortion) { _, _ in store.writeWidgetSnapshot() }
    }

    // MARK: - Bases alimentaires

    @AppStorage("foodCountry") private var foodCountry = "auto"
    var basesPage: some View {
        Form {
            Section {
                Picker("Pays pour la base de données des aliments", selection: $foodCountry) {
                    ForEach(FoodCountry.allCases, id: \.rawValue) { c in
                        Text(c.title).tag(c.rawValue)
                    }
                }
            } footer: {
                Text("Automatique suit le pays de l'iPhone, puis sa langue. Le pays choisi pilote la base embarquée et la recherche de produits de marque.")
            }
            .onChange(of: foodCountry) { _, _ in Ciqual.load() }
            Section {
                Text("France : CIQUAL 2025, \(nCiqual) aliments").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("États-Unis : USDA FoodData Central, 7 839 aliments").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("Allemagne : BLS 4.0, 7 140 aliments").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("Italie : CREA, 900 aliments").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("Japon : MEXT, 2 537 aliments").font(.inter(.footnote)).foregroundStyle(Palette.muted)
                Text("Espagne : 221 génériques traduits").font(.inter(.footnote)).foregroundStyle(Palette.muted)
            } header: { Text("Bases alimentaires") } footer: {
                Text("Open Food Facts est interrogée en ligne dans la langue du pays choisi : données © les contributeurs Open Food Facts, sous licence Open Database License (ODbL). Bases embarquées : CIQUAL 2025 (ANSES, Licence Ouverte Etalab 2.0, DOI 10.57745/RDMHWY) ; USDA FoodData Central (domaine public, CC0) ; BLS 4.0 (Max Rubner-Institut, CC BY 4.0 — données modifiées par affranchi : sélection, conversion et intégration dans l'app) ; CREA — Centro di ricerca Alimenti e Nutrizione, Tabelle di composizione degli alimenti, aggiornamento 2019 (Marletta et Camilli, alimentinutrizione.it), données utilisées avec attribution ; 日本食品標準成分表（八訂）増補2023年（文部科学省）を加工して作成 ; pour l'Espagne, des valeurs CIQUAL 2025 dont les noms ont été traduits par affranchi. Les portions fast-food, boulangerie et restaurant sont des valeurs indicatives issues des informations publiques des enseignes, à titre d'estimation uniquement.")
            }
        }
        .navigationTitle("Bases alimentaires")
    }
}

/// Feuille de saisie d'une pesée.
struct WeightEntryForm: View {
    @Environment(Store.self) var store
    @AppStorage("unitWeight") private var unitWeight = Units.defaultWeight
    @Environment(\.dismiss) var dismiss
    @State private var kg = 80.0
    @State private var date = Date()
    @State private var useAsCurrent = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        Text("Poids")
                        Spacer()
                        TextField("kg", value: Binding(
                            get: { Units.weight == "lb" ? kg * 2.20462 : kg },
                            set: { kg = min(max(Units.weight == "lb" ? $0 / 2.20462 : $0, 30), 250) }),
                            format: .number.precision(.fractionLength(1)))
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 72)
                        Text(Units.weight).foregroundStyle(Palette.muted)
                        Stepper("", value: $kg, in: 30...250, step: 0.1).labelsHidden()
                    }
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                }
                Section {
                    Toggle("Utiliser comme poids actuel", isOn: $useAsCurrent)
                    Text("Met à jour le poids de votre profil, sans recalculer vos objectifs : utilisez « Recalculer mes objectifs » dans Réglages pour appliquer le nouveau calcul.")
                        .font(.inter(.footnote)).foregroundStyle(Palette.muted)
                }
            }
            .navigationTitle("Nouvelle pesée").navigationBarTitleDisplayMode(.inline)
            .onAppear {
                if let w = store.latestWeight?.kg ?? store.profile?.weightKg { kg = w }
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annuler") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Enregistrer") {
                        store.addWeightEntry(WeightEntry(date: date, kg: kg))
                        if useAsCurrent, var p = store.profile {
                            p.weightKg = kg
                            store.updateProfile(p)
                        }
                        dismiss()
                    }
                }
            }
        }
    }
}

/// Composeur mail système pré-rempli (support assiette).
struct SupportMailView: UIViewControllerRepresentable {
    @Binding var isPresented: Bool
    let recipient: String
    let subject: String
    let body: String

    func makeCoordinator() -> Coordinator { Coordinator(isPresented: $isPresented) }

    func makeUIViewController(context: Context) -> MFMailComposeViewController {
        let composer = MFMailComposeViewController()
        composer.mailComposeDelegate = context.coordinator
        composer.setToRecipients([recipient])
        composer.setSubject(subject)
        composer.setMessageBody(body, isHTML: false)
        return composer
    }

    func updateUIViewController(_ uiViewController: MFMailComposeViewController, context: Context) { }

    final class Coordinator: NSObject, MFMailComposeViewControllerDelegate {
        @Binding var isPresented: Bool
        init(isPresented: Binding<Bool>) { _isPresented = isPresented }
        func mailComposeController(_ controller: MFMailComposeViewController,
                                   didFinishWith result: MFMailComposeResult, error: Error?) {
            isPresented = false
        }
    }
}





