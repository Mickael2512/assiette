import SwiftUI
import Charts
import MessageUI
import UIKit

struct DayKcal: Identifiable { let id: Date; let kcal: Double }
struct MacroSlice: Identifiable { let id: String; let v: Double }

struct HistoryView: View {
    @Environment(Store.self) var store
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
        return [MacroSlice(id: "Protéines", v: t.p), MacroSlice(id: "Lipides", v: t.l), MacroSlice(id: "Glucides", v: t.g)]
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
                Text(unit).font(.inter(.caption)).foregroundStyle(.secondary)
            }
            Text(label).font(.inter(.caption2)).foregroundStyle(.secondary)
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
            HStack(spacing: 0) {
                weekStat(value: "\(Int(avgKcal))", unit: "kcal / jour", label: "Moyenne")
                Divider().padding(.horizontal, 12)
                weekStat(value: "\(trackedDays.count)", unit: "/ 7 jours", label: "Jours suivis")
                Divider().padding(.horizontal, 12)
                weekStat(value: "\(streak)", unit: streak > 1 ? "jours" : "jour", label: "Série")
            }
        }
        .padding(18)
        .card(24)
    }
    var body: some View {
        NavigationStack {
            List {
                if days.isEmpty {
                    ContentUnavailableView("Rien pour l’instant", systemImage: "clock", description: Text("Vos repas apparaîtront ici, jour par jour."))
                } else {
                    Section {
                        if DevPremium.effective {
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
                                BarMark(x: .value("Jour", w.id, unit: .day), y: .value("kcal", w.kcal))
                                    .foregroundStyle(w.kcal > store.goal.kcal ? Palette.amber : Palette.primary).cornerRadius(5)
                            }
                            RuleMark(y: .value("Objectif", store.goal.kcal)).lineStyle(StrokeStyle(lineWidth: 1, dash: [4])).foregroundStyle(.secondary)
                        }
                        .chartXAxis { AxisMarks(values: .stride(by: .day)) { _ in AxisValueLabel(format: .dateTime.weekday(.narrow).locale(Locale.current)) } }
                        .frame(height: 160)
                    }
                    Section("Répartition des macros, 7 jours") {
                        Chart(split) { s in
                            SectorMark(angle: .value("g", s.v), innerRadius: .ratio(0.62), angularInset: 2).foregroundStyle(by: .value("Macro", s.id)).cornerRadius(4)
                        }
                        .chartForegroundStyleScale(["Protéines": Palette.coral, "Lipides": Palette.amber, "Glucides": Palette.teal])
                        .frame(height: 170)
                    }
                }
                Section("Poids") {
                    if store.weightEntries.isEmpty {
                        Text("Aucune pesée pour l'instant.").font(.inter(.footnote)).foregroundStyle(.secondary)
                        Button { showWeightForm = true } label: { Label("Ajouter une pesée", systemImage: "plus.circle.fill") }
                    } else {
                        if let latest = latestWeight {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(latest.kg, specifier: "%.1f") kg")
                                        .font(.inter(size: 22, weight: .bold).monospacedDigit())
                                    if let change = weightChange, let first = firstWeight {
                                        Text("\(change >= 0 ? "+" : "")\(String(format: "%.1f", change)) kg depuis le \(frDate(first.date, "d MMM"))")
                                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                                    }
                                }
                                Spacer()
                                Button { showWeightForm = true } label: { Label("Pesée", systemImage: "plus.circle.fill") }
                            }
                        }
                        Chart(recentWeights) { w in
                            LineMark(x: .value("Jour", w.date, unit: .day), y: .value("kg", w.kg))
                                .interpolationMethod(.catmullRom)
                                .foregroundStyle(Palette.teal)
                            PointMark(x: .value("Jour", w.date, unit: .day), y: .value("kg", w.kg))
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
                                        Text(items.map(\.name).joined(separator: ", ")).font(.inter(.footnote)).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(Int(store.total(d, m).kcal))").font(.inter(.footnote).monospacedDigit())
                                }
                            }
                        }
                    } header: {
                        HStack { Text(frDate(d, "EEEE d MMMM")); Spacer(); Text("\(Int(store.total(d).kcal)) kcal").font(.inter(.body).monospacedDigit()) }.textCase(nil)
                    }
                }
            }.scrollContentBackground(.hidden).background(Palette.cream).navigationTitle("Historique").navigationBarTitleDisplayMode(.large)
            .sheet(isPresented: $showWeightForm) { WeightEntryForm() }
        }
    }
}


struct SettingsView: View {
    @Environment(Store.self) var store
    @State private var gem = Keychain.get() ?? ""
    @State private var glmKey = Keychain.get(account: "glm") ?? ""
    @AppStorage("aiProvider") private var aiProvider = "gemini"
    @AppStorage("geminiModel") private var model = "gemini-3.5-flash-lite"
    @AppStorage("healthSyncEnabled") private var healthSync = false
    @State private var healthStatus: HealthKitManager.Status = .unknown
    @State private var wipe = false
    @State private var showSupportMail = false
    @State private var showSupportFallback = false
    @AppStorage(DevPremium.key) private var devPremium = false
    @State private var nCiqual = Ciqual.rows.count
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

    var parsedHeight: Double? { Double(heightText.replacingOccurrences(of: ",", with: ".")) }
    var parsedWeight: Double? { Double(weightText.replacingOccurrences(of: ",", with: ".")) }
    /// Poids cible saisi (nil si le champ est vide).
    var parsedTargetWeight: Double? {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        return Double(t.replacingOccurrences(of: ",", with: "."))
    }
    /// Vrai quand le champ poids cible est vide ou contient un poids valide.
    var targetWeightFieldValid: Bool {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return true }
        guard let v = parsedTargetWeight, (30...250).contains(v) else { return false }
        return true
    }
    var profileAge: Int { NutritionCalc.age(birthDate: birthDate) }
    var profileValidationMessage: String? {
        if firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Indiquez votre prénom." }
        if birthDate > Date() || profileAge < 10 || profileAge > 100 { return "Vérifiez la date de naissance (âge entre 10 et 100 ans)." }
        guard let h = parsedHeight, (120...230).contains(h) else { return "Indiquez une taille entre 120 et 230 cm." }
        guard let w = parsedWeight, (30...250).contains(w) else { return "Indiquez un poids entre 30 et 250 kg." }
        guard targetWeightFieldValid else { return "Indiquez un poids cible entre 30 et 250 kg (ou laissez vide)." }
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
        heightText = "\(Int(p.heightCm))"; weightText = "\(Int(p.weightKg))"
        activity = p.activity; goal = p.goal
        pace = p.paceKgPerWeek
        targetWeightText = p.targetWeightKg.map { String(format: "%g", $0) } ?? ""
    }
    /// Enregistre le profil quand il est valide (sans toucher aux objectifs).
    func syncProfileIfValid() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
    }
    /// Recalcule les objectifs d'après le profil et les applique.
    func recalculateGoals() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
        recalcResult = NutritionCalc.recommendedGoal(p)
        store.goal = recalcResult!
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
    /// Enregistre les réglages de jeûne.
    func syncFasting() {
        let hour = Calendar.current.component(.hour, from: windowStartDate)
        let minute = Calendar.current.component(.minute, from: windowStartDate)
        store.updateFasting(FastingSettings(mode: fastingMode, windowStartHour: hour, windowStartMinute: minute, customFastingHours: customFastingHours))
    }
    /// Résumé de la fenêtre de repas (« Fenêtre de repas : 12:30 – 20:30 (8 h) · jeûne 16 h »).
    var fastingSummary: String {
        let hour = Calendar.current.component(.hour, from: windowStartDate)
        let minute = Calendar.current.component(.minute, from: windowStartDate)
        let f = FastingSettings(mode: fastingMode, windowStartHour: hour, windowStartMinute: minute, customFastingHours: customFastingHours)
        guard let eat = f.eatingHours, let fast = f.fastingHours else { return "" }
        let end = (f.windowStartHour + eat) % 24
        return "Fenêtre de repas : \(String(format: "%02d:%02d", f.windowStartHour, f.windowStartMinute)) – \(String(format: "%02d:%02d", end, f.windowStartMinute)) (\(eat) h) · jeûne \(fast) h."
    }
    var healthStatusText: String {
        switch healthStatus {
        case .unknown: return "Autorisation non demandée."
        case .unavailable: return "Apple Santé n'est pas disponible sur cet appareil."
        case .authorized: return "Autorisé : vos nouveaux repas sont envoyés vers Santé."
        case .denied: return "Refusé : autorisez assiette dans Réglages > Santé > Accès aux données."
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
                                    value: store.profile?.firstName ?? "À compléter")
                    }
                    NavigationLink { objectifsPage } label: {
                        settingsRow("Mes objectifs", icon: "target",
                                    value: "\(Int(store.goal.kcal)) kcal · P \(Int(store.goal.p)) · L \(Int(store.goal.l)) · G \(Int(store.goal.g))")
                    }
                }
                Section("Préférences") {
                    NavigationLink { jeunePage } label: {
                        settingsRow("Jeûne intermittent", icon: "timer",
                                    value: fastingMode == .off ? "Désactivé" : fastingMode.title)
                    }
                    NavigationLink { santePage } label: {
                        settingsRow("Apple Santé", icon: "heart.fill",
                                    value: healthSync ? "Activée" : "Désactivée")
                    }
                    NavigationLink { iaPage } label: {
                        settingsRow("Intelligence artificielle", icon: "sparkles",
                                    value: "Intégrée")
                    }
                }
                Section("Premium") {
                    NavigationLink { PaywallView() } label: {
                        settingsRow("assiette premium", icon: "crown.fill", value: "2 €/mois · 20 €/an")
                    }
                }
                Section("Autre") {
                    NavigationLink { basesPage } label: {
                        settingsRow("Bases alimentaires", icon: "book.fill",
                                    value: "CIQUAL · \(nCiqual) aliments")
                    }
                    NavigationLink { LegalTextView(title: "Confidentialité", body_: LegalTexts.privacy) } label: {
                        settingsRow("Politique de confidentialité", icon: "lock.fill", value: "")
                    }
                    NavigationLink { LegalTextView(title: "Conditions", body_: LegalTexts.terms) } label: {
                        settingsRow("Conditions d'utilisation", icon: "doc.text.fill", value: "")
                    }
                    Button { openSupportMail() } label: {
                        HStack(spacing: 12) {
                            Image(systemName: "envelope.fill").font(.inter(.subheadline, .semibold)).foregroundStyle(.white)
                                .frame(width: 32, height: 32)
                                .background(Palette.teal, in: Circle())
                            Text("Signaler un problème ou une suggestion").foregroundStyle(Palette.ink)
                            Spacer()
                            Image(systemName: "chevron.right").font(.inter(.footnote, .semibold)).foregroundStyle(.secondary)
                        }
                    }
                    Button(role: .destructive) { wipe = true } label: {
                        Label("Effacer tout le journal", systemImage: "trash")
                    }
                    // Appui long = déblocage Premium de test (temporaire,
                    // à retirer avant soumission App Store).
                    HStack {
                        Text("Version").foregroundStyle(Palette.ink)
                        Spacer()
                        Text(appVersion + (devPremium ? " · premium test" : ""))
                            .font(.inter(.footnote)).foregroundStyle(devPremium ? Palette.primary : .secondary)
                    }
                    .contentShape(Rectangle())
                    .onLongPressGesture(minimumDuration: 1.2) { devPremium.toggle() }
                    .sensoryFeedback(.success, trigger: devPremium)
                }
                // Signature du studio affranchi, commune à ses apps.
                Section {
                    Link(destination: URL(string: "https://affranchi.pages.dev")!) {
                        Text(verbatim: "fait avec 💛 par affranchi.app")
                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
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

    var supportSubject: String { "assiette — problème / suggestion" }

    /// Corps pré-rempli : espace libre en haut pour écrire, informations
    /// techniques en bas pour aider au diagnostic.
    var supportBody: String {
        """
        \n\n
        —
        assiette \(appVersion)
        Modèle : \(deviceModelIdentifier)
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
            Image(systemName: icon).font(.inter(.subheadline, .semibold)).foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background([Palette.coral, Palette.primary, Palette.amber, Palette.lavender, Palette.teal][abs(title.hashValue) % 5], in: Circle())
            Text(title).foregroundStyle(Palette.ink)
            Spacer()
            Text(value).font(.inter(.footnote)).foregroundStyle(.secondary)
                .multilineTextAlignment(.trailing)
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
                        Text("Taille (cm)").font(.inter(.footnote)).foregroundStyle(.secondary)
                        TextField("180", text: $heightText).keyboardType(.decimalPad)
                            .onChange(of: heightText) { _, _ in syncProfileIfValid() }
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Poids (kg)").font(.inter(.footnote)).foregroundStyle(.secondary)
                        TextField("80", text: $weightText).keyboardType(.decimalPad)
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
                .font(.inter(.subheadline)).foregroundStyle(.secondary)
            TextField("g", value: goalBinding(keyPath), format: .number.precision(.fractionLength(0)))
                .keyboardType(.numberPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 52)
            Text("g").foregroundStyle(.secondary)
            Stepper("", value: goalBinding(keyPath), in: range, step: 1).labelsHidden()
        }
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
                        Text("0,25 kg / sem.").tag(0.25)
                        Text("0,5 kg / sem.").tag(0.5)
                        Text("0,75 kg / sem.").tag(0.75)
                    }.pickerStyle(.segmented)
                        .onChange(of: pace) { _, _ in syncProfileIfValid() }
                    TextField("Poids cible (kg, facultatif)", text: $targetWeightText)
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
                    TextField("kcal", value: goalBinding(\.kcal), format: .number.precision(.fractionLength(0)))
                        .keyboardType(.numberPad)
                        .multilineTextAlignment(.trailing)
                        .frame(width: 70)
                    Text("kcal").foregroundStyle(.secondary)
                    Stepper("", value: goalBinding(\.kcal), in: 1000...5000, step: 10).labelsHidden()
                }
            } header: { Text("Objectif calorique") } footer: {
                Text("Saisissez le nombre exact au clavier, ou ajustez par pas de 10 kcal.")
            }
            Section {
                macroGoalRow("Protéines", \.p, kcalPerGram: 4, range: 0...400)
                macroGoalRow("Lipides", \.l, kcalPerGram: 9, range: 0...300)
                macroGoalRow("Glucides", \.g, kcalPerGram: 4, range: 0...600)
                HStack {
                    Text("Total des macros")
                    Spacer()
                    Text("\(Int(macrosKcal)) kcal · \(macroPercent(macrosKcal)) %")
                        .foregroundStyle(.secondary)
                }
                if abs(macrosKcal - store.goal.kcal) > max(50, store.goal.kcal * 0.05) {
                    Text("Écart de \(Int(abs(macrosKcal - store.goal.kcal))) kcal avec l'objectif calorique : ajustez les grammes ou les calories pour les faire correspondre.")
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
                    Text("Derniers objectifs calculés : \(Int(r.kcal)) kcal · P \(Int(r.p)) g · L \(Int(r.l)) g · G \(Int(r.g)) g")
                        .font(.inter(.footnote).monospacedDigit()).foregroundStyle(.secondary)
                }
                if recalcResult != nil, let p = builtProfile, let weeks = p.estimatedWeeksToTarget, let target = p.targetWeightKg {
                    Text("À ce rythme, environ \(weeks) semaine\(weeks > 1 ? "s" : "") pour atteindre \(target, specifier: "%.0f") kg.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                }
            } footer: {
                Text("Le recalcul repart de votre profil (formule de Mifflin-St Jeor, activité, objectif et rythme ci-dessus) et remplace les valeurs saisies à la main.")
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
                Text("\(Int(r.kcal)) kcal · P \(Int(r.p)) g · L \(Int(r.l)) g · G \(Int(r.g)) g\n\nCes valeurs sont maintenant vos objectifs quotidiens. Vous pouvez encore les ajuster précisément ci-dessus.")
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
                    Text(fastingSummary).font(.inter(.footnote)).foregroundStyle(.secondary)
                }
            } header: { Text("Jeûne intermittent") } footer: {
                Text("Le jeûne ne change pas vos objectifs de calories : il organise seulement vos repas dans une fenêtre. Si vous ajoutez un aliment hors fenêtre, l'app vous le signale sans vous en empêcher.")
            }
        }
        .scrollDismissesKeyboard(.interactively)
        .navigationTitle("Jeûne intermittent")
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
                                }
                            }
                        }
                    }
                Text(healthStatusText).font(.inter(.footnote)).foregroundStyle(.secondary)
            } header: { Text("Apple Santé") } footer: {
                Text("Vos calories et vos macros sont écrites dans l'app Santé, uniquement pour les nouveaux repas. Les données restent sur votre iPhone ; désactivez la synchro à tout moment, rien n'est effacé.")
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
                Text("L'estimation par texte ou photo, l'analyse de journée ou de repas et l'aide à l'import de recettes envoient le contenu que vous soumettez, via notre serveur relais, à des services d'intelligence artificielle tiers qui le traitent uniquement pour produire la réponse. Rien à configurer, aucune clé requise. Désactivez pour couper toutes les fonctions d'IA ; le reste de l'app fonctionne normalement.")
            }
            Section("Avertissement santé") {
                Text(healthDisclaimer).font(.inter(.footnote)).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Intelligence artificielle")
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
                Text("Automatique suit la langue de l'iPhone. Le pays choisi pilote la base embarquée et la recherche de produits de marque.")
            }
            Section {
                Text("France : CIQUAL 2025, \(nCiqual) aliments").font(.inter(.footnote)).foregroundStyle(.secondary)
                Text("Anglais : USDA FoodData Central, 7 839 aliments").font(.inter(.footnote)).foregroundStyle(.secondary)
                Text("Allemagne : BLS 4.0, 7 140 aliments").font(.inter(.footnote)).foregroundStyle(.secondary)
            } header: { Text("Bases alimentaires") } footer: {
                Text("Open Food Facts est interrogée en ligne dans la langue du pays choisi. CIQUAL 2025 (ANSES, Licence Ouverte), USDA (CC0) et BLS (Max Rubner-Institut, CC BY 4.0) sont embarquées dans l'app.")
            }
        }
        .navigationTitle("Bases alimentaires")
    }
}

/// Feuille de saisie d'une pesée.
struct WeightEntryForm: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @State private var kg = 80.0
    @State private var date = Date()
    @State private var useAsCurrent = false
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Stepper(value: $kg, in: 30...250, step: 0.1) {
                        Text("\(kg, specifier: "%.1f") kg").font(.inter(.body).monospacedDigit())
                    }
                    DatePicker("Date", selection: $date, in: ...Date(), displayedComponents: .date)
                }
                Section {
                    Toggle("Utiliser comme poids actuel", isOn: $useAsCurrent)
                    Text("Met à jour le poids de votre profil, sans recalculer vos objectifs : utilisez « Recalculer mes objectifs » dans Réglages pour appliquer le nouveau calcul.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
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
