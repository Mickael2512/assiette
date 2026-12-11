import SwiftUI

/// Écran de premier lancement : profil, objectifs, clé Gemini (optionnelle), bases alimentaires.
struct OnboardingView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasOnboarded") private var done = false
    @State private var page = 0
    @State private var gem = Keychain.get() ?? ""

    // MARK: - Profil (page 0)
    @State private var firstName = ""
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date()
    @State private var sex: Sexe = .homme
    @State private var heightText = ""
    @State private var weightText = ""
    @State private var activity: ActivityLevel = .moderate
    @State private var goal: Goal = .maintain
    @State private var recommendation: Macros?
    @State private var prefilled = false

    var parsedHeight: Double? {
        Double(heightText.replacingOccurrences(of: ",", with: "."))
    }
    var parsedWeight: Double? {
        Double(weightText.replacingOccurrences(of: ",", with: "."))
    }
    var profileAge: Int { NutritionCalc.age(birthDate: birthDate) }

    /// Premier problème rencontré, affiché sous le formulaire.
    var validationMessage: String? {
        if firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Indiquez votre prénom." }
        if birthDate > Date() || profileAge < 10 || profileAge > 100 { return "Vérifiez la date de naissance (âge entre 10 et 100 ans)." }
        guard let h = parsedHeight, (120...230).contains(h) else { return "Indiquez une taille entre 120 et 230 cm." }
        guard let w = parsedWeight, (30...250).contains(w) else { return "Indiquez un poids entre 30 et 250 kg." }
        return nil
    }
    var profileValid: Bool { validationMessage == nil }

    var builtProfile: UserProfile? {
        guard profileValid, let h = parsedHeight, let w = parsedWeight else { return nil }
        return UserProfile(firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                           birthDate: birthDate, sex: sex, heightCm: h, weightKg: w,
                           activity: activity, goal: goal)
    }

    /// Enregistre le profil et applique les objectifs calculés (Mifflin-St Jeor).
    func applyProfileAndGoals() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
        let m = NutritionCalc.recommendedGoal(p)
        store.goal = m
        store.save()
        recommendation = m
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $page) {
                profilePage.tag(0)
                goalsPage.tag(1)
                aiPage.tag(2)
                basesPage.tag(3)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle("Bienvenue dans Assiette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if page < 3 { Button("Passer") { finish() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(page < 3 ? "Suivant" : "Commencer") {
                        if page == 0 { applyProfileAndGoals() }
                        if page < 3 { withAnimation { page += 1 } } else { finish() }
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(page == 0 && !profileValid)
                }
            }
            .task {
                // Si un profil existe déjà (onboarding relancé), le reprendre.
                guard !prefilled, let p = store.profile else { return }
                prefilled = true
                firstName = p.firstName; birthDate = p.birthDate; sex = p.sex
                heightText = "\(Int(p.heightCm))"; weightText = "\(Int(p.weightKg))"
                activity = p.activity; goal = p.goal
            }
        }
    }

    func finish() {
        let k = gem.trimmingCharacters(in: .whitespacesAndNewlines)
        if k.isEmpty { Keychain.delete() } else { _ = Keychain.set(k) }
        store.save()
        done = true
        dismiss()
    }

    @ViewBuilder var profilePage: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("À propos de vous").font(.largeTitle.bold())
                Text("Pour calculer vos calories et vos macros, l'app a besoin de vous connaître un peu. Tout est modifiable dans Réglages.")
                    .foregroundStyle(.secondary)
                TextField("Prénom", text: $firstName)
                    .textFieldStyle(.roundedBorder).autocorrectionDisabled()
                DatePicker("Date de naissance", selection: $birthDate, in: ...Date(), displayedComponents: .date)
                    .datePickerStyle(.compact)
                Picker("Sexe", selection: $sex) {
                    ForEach(Sexe.allCases) { Text($0.title).tag($0) }
                }.pickerStyle(.segmented)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Taille (cm)").font(.footnote).foregroundStyle(.secondary)
                        TextField("180", text: $heightText).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    }
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Poids (kg)").font(.footnote).foregroundStyle(.secondary)
                        TextField("80", text: $weightText).keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    }
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Activité").font(.footnote).foregroundStyle(.secondary)
                    Picker("Activité", selection: $activity) {
                        ForEach(ActivityLevel.allCases) { Text($0.title).tag($0) }
                    }.pickerStyle(.segmented)
                    Text(activity.detail).font(.footnote).foregroundStyle(.secondary)
                }
                VStack(alignment: .leading, spacing: 6) {
                    Text("Objectif").font(.footnote).foregroundStyle(.secondary)
                    Picker("Objectif", selection: $goal) {
                        ForEach(Goal.allCases) { Text($0.shortTitle).tag($0) }
                    }.pickerStyle(.segmented)
                }
                if let msg = validationMessage {
                    Text(msg).font(.footnote).foregroundStyle(.red)
                }
                Button("Calculer mes objectifs") { applyProfileAndGoals() }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .disabled(!profileValid)
                if let r = recommendation {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Vos objectifs calculés").font(.headline)
                        Text("\(Int(r.kcal)) kcal · P \(Int(r.p)) g · L \(Int(r.l)) g · G \(Int(r.g)) g")
                            .font(.system(.body, design: .rounded).weight(.semibold).monospacedDigit())
                        Text("Calculés d'après votre profil (formule de Mifflin-St Jeor). Ils sont déjà appliqués — vous pourrez encore les ajuster à la page suivante.")
                            .font(.footnote).foregroundStyle(.secondary)
                    }
                    .padding(16)
                    .card(20)
                }
            }
            .padding()
        }
    }

    @ViewBuilder var goalsPage: some View {
        @Bindable var s = store
        VStack(alignment: .leading, spacing: 20) {
            Text("Vos objectifs").font(.largeTitle.bold())
            Text(store.profile == nil
                 ? "Ils servent à calculer vos anneaux et vos bilans. Modifiables à tout moment dans Réglages."
                 : "Calculés d'après votre profil (formule de Mifflin-St Jeor). Ajustez-les à la main si vous voulez — ils restent modifiables dans Réglages.")
                .foregroundStyle(.secondary)
            Stepper("Calories : \(Int(s.goal.kcal)) kcal", value: $s.goal.kcal, in: 1000...5000, step: 50)
            Stepper("Protéines : \(Int(s.goal.p)) g", value: $s.goal.p, in: 20...400, step: 5)
            Stepper("Lipides : \(Int(s.goal.l)) g", value: $s.goal.l, in: 20...300, step: 5)
            Stepper("Glucides : \(Int(s.goal.g)) g", value: $s.goal.g, in: 20...600, step: 5)
            Spacer()
        }
        .padding()
    }

    @ViewBuilder var aiPage: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("L'IA, en option").font(.largeTitle.bold())
            Text("La photo d'un plat, l'estimation d'un repas en texte et l'import de recettes utilisent Gemini. Sans clé, la recherche, le code-barres et les recettes manuelles fonctionnent quand même.")
                .foregroundStyle(.secondary)
            SecureField("Clé API Gemini (gratuite)", text: $gem)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            Link("Créer une clé gratuite (Google AI Studio)", destination: URL(string: "https://aistudio.google.com")!)
                .font(.footnote)
            Text("La clé est conservée dans le trousseau de votre iPhone, jamais en clair.")
                .font(.footnote).foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }

    @ViewBuilder var basesPage: some View {
        VStack(alignment: .leading, spacing: 20) {
            if let name = store.profile?.firstName, !name.isEmpty {
                Text("C'est parti, \(name) !").font(.largeTitle.bold())
            }
            Text("Vos bases alimentaires").font(.largeTitle.bold())
            Text("La recherche combine trois sources, sans compte :")
                .foregroundStyle(.secondary)
            Label("CIQUAL 2025 (ANSES) : \(Ciqual.rows.count) aliments, hors ligne", systemImage: "leaf.fill")
            Label("Open Food Facts : produits du commerce, en ligne", systemImage: "barcode.viewfinder")
            Label("USDA : base américaine, seulement si vous ajoutez votre clé dans Réglages", systemImage: "globe")
            Spacer()
        }
        .padding()
    }
}
