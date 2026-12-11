import SwiftUI
import Charts
import UniformTypeIdentifiers

struct DayKcal: Identifiable { let id: Date; let kcal: Double }
struct MacroSlice: Identifiable { let id: String; let v: Double }

struct HistoryView: View {
    @Environment(Store.self) var store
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
                Text(value).font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                Text(unit).font(.caption).foregroundStyle(.secondary)
            }
            Text(label).font(.caption2).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder var weekSummary: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Label("Cette semaine", systemImage: "calendar").font(.headline)
                Spacer()
                if streak >= 2 {
                    Label("\(streak) jours d'affilée", systemImage: "flame.fill")
                        .font(.caption.weight(.semibold)).foregroundStyle(.orange)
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
                    Section { weekSummary.listRowBackground(Color.clear).listRowInsets(EdgeInsets()) }
                    Section("Calories, 7 derniers jours") {
                        Chart {
                            ForEach(week) { w in
                                BarMark(x: .value("Jour", w.id, unit: .day), y: .value("kcal", w.kcal))
                                    .foregroundStyle(w.kcal > store.goal.kcal ? Color.orange : Color.green).cornerRadius(5)
                            }
                            RuleMark(y: .value("Objectif", store.goal.kcal)).lineStyle(StrokeStyle(lineWidth: 1, dash: [4])).foregroundStyle(.secondary)
                        }
                        .chartXAxis { AxisMarks(values: .stride(by: .day)) { _ in AxisValueLabel(format: .dateTime.weekday(.narrow)) } }
                        .frame(height: 160)
                    }
                    Section("Répartition des macros, 7 jours") {
                        Chart(split) { s in
                            SectorMark(angle: .value("g", s.v), innerRadius: .ratio(0.62), angularInset: 2).foregroundStyle(by: .value("Macro", s.id)).cornerRadius(4)
                        }
                        .chartForegroundStyleScale(["Protéines": Color.pink, "Lipides": Color.orange, "Glucides": Color.blue])
                        .frame(height: 170)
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
                                        Text(m.title).font(.subheadline.weight(.semibold))
                                        Text(items.map(\.name).joined(separator: ", ")).font(.footnote).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("\(Int(store.total(d, m).kcal))").font(.footnote.monospacedDigit())
                                }
                            }
                        }
                    } header: {
                        HStack { Text(frDate(d, "EEEE d MMMM")); Spacer(); Text("\(Int(store.total(d).kcal)) kcal").font(.body.monospacedDigit()) }.textCase(nil)
                    }
                }
            }.navigationTitle("Historique").navigationBarTitleDisplayMode(.large)
        }
    }
}

struct SettingsView: View {
    @Environment(Store.self) var store
    @State private var gem = Keychain.get() ?? ""
    @AppStorage("geminiModel") private var model = "gemini-2.5-flash"
    @AppStorage("usdaKey") private var usda = ""
    @AppStorage("healthSyncEnabled") private var healthSync = false
    @State private var healthStatus: HealthKitManager.Status = .unknown
    @State private var wipe = false
    @State private var importing = false
    @State private var nCiqual = Ciqual.rows.count
    var healthStatusText: String {
        switch healthStatus {
        case .unknown: return "Autorisation non demandée."
        case .unavailable: return "Apple Santé n'est pas disponible sur cet appareil."
        case .authorized: return "Autorisé : vos nouveaux repas sont envoyés vers Santé."
        case .denied: return "Refusé : autorisez Assiette dans Réglages > Santé > Accès aux données."
        }
    }
    var body: some View {
        @Bindable var s = store
        NavigationStack {
            Form {
                Section("Objectifs quotidiens") {
                    Stepper("Calories : \(Int(s.goal.kcal)) kcal", value: $s.goal.kcal, in: 1000...5000, step: 50)
                    Stepper("Protéines : \(Int(s.goal.p)) g", value: $s.goal.p, in: 20...400, step: 5)
                    Stepper("Lipides : \(Int(s.goal.l)) g", value: $s.goal.l, in: 20...300, step: 5)
                    Stepper("Glucides : \(Int(s.goal.g)) g", value: $s.goal.g, in: 20...600, step: 5)
                }
                Section {
                    SecureField("Clé API Gemini (gratuite)", text: $gem).textInputAutocapitalization(.never).autocorrectionDisabled()
                        .onChange(of: gem) { _, v in
                            let k = v.trimmingCharacters(in: .whitespacesAndNewlines)
                            if k.isEmpty { Keychain.delete() } else { _ = Keychain.set(k) }
                        }
                    TextField("Modèle", text: $model).textInputAutocapitalization(.never).autocorrectionDisabled()
                } header: { Text("Intelligence artificielle") } footer: {
                    Text("Gratuit : créez une clé sur aistudio.google.com avec un compte Google. Le palier gratuit est limité en débit et Google peut utiliser les textes et photos envoyés. La clé est conservée dans le trousseau de votre iPhone, jamais en clair.")
                }
                Section {
                    SecureField("Clé USDA (optionnelle)", text: $usda).textInputAutocapitalization(.never).autocorrectionDisabled()
                    Button("Importer le fichier CIQUAL (.csv)") { importing = true }
                    Text(nCiqual > 0 ? "CIQUAL 2025 chargé : \(nCiqual) aliments" : "CIQUAL non chargé").font(.footnote).foregroundStyle(.secondary)
                } header: { Text("Bases alimentaires") } footer: {
                    Text("Open Food Facts et USDA sont interrogées en ligne. La base CIQUAL 2025 (ANSES, Licence Ouverte) est embarquée dans l'app ; vous pouvez importer une table plus récente au format CSV, elle remplacera la base embarquée.")
                }
                Section {
                    Toggle("Synchroniser avec Apple Santé", isOn: $healthSync)
                        .onChange(of: healthSync) { _, on in
                            if on {
                                Task { @MainActor in
                                    await HealthKitManager.shared.requestAuthorization()
                                    healthStatus = HealthKitManager.shared.status
                                }
                            }
                        }
                    Text(healthStatusText).font(.footnote).foregroundStyle(.secondary)
                } header: { Text("Apple Santé") } footer: {
                    Text("Vos calories et vos macros sont écrites dans l'app Santé, uniquement pour les nouveaux repas. Les données restent sur votre iPhone ; désactivez la synchro à tout moment, rien n'est effacé.")
                }
                Section("Données") { Button("Effacer tout le journal", role: .destructive) { wipe = true } }
            }
            .navigationTitle("Réglages")
            .onAppear {
                Task { @MainActor in
                    HealthKitManager.shared.refreshStatus()
                    healthStatus = HealthKitManager.shared.status
                }
            }
            .onChange(of: s.goal) { _, _ in store.save() }
            .fileImporter(isPresented: $importing, allowedContentTypes: [.commaSeparatedText, .plainText, .data]) { r in
                if case .success(let u) = r { try? Ciqual.importFile(u); nCiqual = Ciqual.rows.count }
            }
            .confirmationDialog("Effacer tout le journal ?", isPresented: $wipe, titleVisibility: .visible) {
                Button("Effacer", role: .destructive) { store.entries = []; store.save() }
            }
        }
    }
}
