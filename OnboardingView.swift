import SwiftUI

/// Écran de premier lancement façon Yazio : une question par écran
/// (prénom, sexe, naissance, taille, poids, activité, objectif,
/// rythme + poids cible si perdre/prendre, récapitulatif,
/// clé Gemini en option, bases alimentaires).
struct OnboardingView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasOnboarded") private var done = false
    @State private var page = 0
    @State private var gem = Keychain.get() ?? ""

    // MARK: - Réponses
    @State private var firstName = ""
    @State private var birthDate = Calendar.current.date(byAdding: .year, value: -30, to: Date()) ?? Date()
    @State private var sex: Sexe = .homme
    @State private var heightText = ""
    @State private var weightText = ""
    @State private var activity: ActivityLevel = .light
    @State private var goal: Goal = .maintain
    @State private var pace = 0.5
    @State private var targetWeightText = ""
    @State private var recommendation: Macros?
    @State private var prefilled = false

    /// Étapes du parcours. La page « rythme » n'existe que pour
    /// perdre ou prendre du poids.
    enum Step {
        case firstName, sex, birth, height, weight, activity, goal, pace, recap, ai, bases
    }
    var steps: [Step] {
        var s: [Step] = [.firstName, .sex, .birth, .height, .weight, .activity, .goal]
        if goal.needsPace { s.append(.pace) }
        s += [.recap, .ai, .bases]
        return s
    }
    var currentStep: Step { steps[min(page, steps.count - 1)] }
    var isLastPage: Bool { page >= steps.count - 1 }

    // MARK: - Validation par étape
    var parsedHeight: Double? {
        Double(heightText.replacingOccurrences(of: ",", with: "."))
    }
    var parsedWeight: Double? {
        Double(weightText.replacingOccurrences(of: ",", with: "."))
    }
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

    /// Problème de l'étape donnée (nil si elle est valide).
    func stepError(_ step: Step) -> String? {
        switch step {
        case .firstName:
            if firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { return "Indiquez votre prénom." }
        case .sex, .activity, .goal, .recap, .ai, .bases:
            return nil
        case .birth:
            if birthDate > Date() || profileAge < 10 || profileAge > 100 { return "Vérifiez la date de naissance (âge entre 10 et 100 ans)." }
        case .height:
            guard let h = parsedHeight, (120...230).contains(h) else { return "Indiquez une taille entre 120 et 230 cm." }
        case .weight:
            guard let w = parsedWeight, (30...250).contains(w) else { return "Indiquez un poids entre 30 et 250 kg." }
        case .pace:
            let t = targetWeightText.trimmingCharacters(in: .whitespaces)
            if !t.isEmpty {
                guard let v = parsedTargetWeight, (30...250).contains(v) else {
                    return "Indiquez un poids cible entre 30 et 250 kg (ou laissez vide)."
                }
            }
        }
        return nil
    }
    func isStepValid(_ step: Step) -> Bool { stepError(step) == nil }
    var currentStepValid: Bool { isStepValid(currentStep) }

    /// Premier pas invalide (pour empêcher d'avancer par balayage).
    func firstInvalidIndex() -> Int? {
        for (i, s) in steps.enumerated() where !isStepValid(s) { return i }
        return nil
    }

    var builtProfile: UserProfile? {
        guard let h = parsedHeight, (120...230).contains(h),
              let w = parsedWeight, (30...250).contains(w),
              targetWeightFieldValid,
              !firstName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !(birthDate > Date() || profileAge < 10 || profileAge > 100) else { return nil }
        return UserProfile(firstName: firstName.trimmingCharacters(in: .whitespacesAndNewlines),
                           birthDate: birthDate, sex: sex, heightCm: h, weightKg: w,
                           activity: activity, goal: goal,
                           paceKgPerWeek: pace, targetWeightKg: parsedTargetWeight)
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

    func goNext() {
        if isLastPage { finish(); return }
        let next = min(page + 1, steps.count - 1)
        if steps[next] == .recap { applyProfileAndGoals() }
        withAnimation { page = next }
    }

    var body: some View {
        NavigationStack {
            TabView(selection: $page) {
                ForEach(steps.indices, id: \.self) { i in
                    stepView(steps[i]).tag(i)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle("Bienvenue dans assiette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if !isLastPage { Button("Passer") { finish() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isLastPage ? "Commencer" : "Suivant") { goNext() }
                        .buttonStyle(.borderedProminent)
                        .disabled(!currentStepValid)
                }
                ToolbarItem(placement: .bottomBar) {
                    HStack {
                        if page > 0 {
                            Button("Retour") { withAnimation { page -= 1 } }
                        }
                        Spacer()
                        Text("Étape \(page + 1) sur \(steps.count)")
                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                    }
                }
            }
            .onChange(of: page) { _, new in
                // Balayage : on ne peut pas dépasser le premier pas invalide.
                if let bad = firstInvalidIndex(), new > bad { page = bad; return }
                if steps[min(new, steps.count - 1)] == .recap { applyProfileAndGoals() }
            }
            .onChange(of: steps.count) { _, count in
                if page >= count { page = count - 1 }
            }
            .task {
                // Si un profil existe déjà (onboarding relancé), le reprendre.
                guard !prefilled, let p = store.profile else { return }
                prefilled = true
                firstName = p.firstName; birthDate = p.birthDate; sex = p.sex
                heightText = "\(Int(p.heightCm))"; weightText = "\(Int(p.weightKg))"
                activity = p.activity; goal = p.goal
                pace = p.paceKgPerWeek
                targetWeightText = p.targetWeightKg.map { String(format: "%g", $0) } ?? ""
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

    // MARK: - Pages

    /// Coquille commune d'une question : titre, explication, contenu, erreur éventuelle.
    @ViewBuilder func questionShell(title: String, subtitle: String, error: String?, @ViewBuilder content: () -> some View) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text(title).font(.inter(.largeTitle, .bold))
                Text(subtitle).foregroundStyle(.secondary)
                content()
                if let error {
                    Text(error).font(.inter(.footnote)).foregroundStyle(.red)
                }
                Spacer(minLength: 0)
            }
            .padding()
        }
        .scrollDismissesKeyboard(.interactively)
        .keyboardDismissToolbar()
    }

    @ViewBuilder func stepView(_ step: Step) -> some View {
        switch step {
        case .firstName: firstNamePage
        case .sex: sexPage
        case .birth: birthPage
        case .height: heightPage
        case .weight: weightPage
        case .activity: activityPage
        case .goal: goalPage
        case .pace: pacePage
        case .recap: recapPage
        case .ai: aiPage
        case .bases: basesPage
        }
    }

    @ViewBuilder var firstNamePage: some View {
        questionShell(title: "Comment vous appelez-vous ?", subtitle: "L'app vous saluera par votre prénom.", error: stepError(.firstName)) {
            TextField("Prénom", text: $firstName)
                .textFieldStyle(.roundedBorder).autocorrectionDisabled()
                .font(.inter(.title3))
        }
    }

    @ViewBuilder var sexPage: some View {
        questionShell(title: "Vous êtes…", subtitle: "Le calcul du métabolisme de base diffère légèrement entre hommes et femmes.", error: nil) {
            VStack(spacing: 12) {
                ChoiceCard(title: "Homme", detail: "Métabolisme de base : + 5 kcal dans la formule", selected: sex == .homme) { sex = .homme }
                ChoiceCard(title: "Femme", detail: "Métabolisme de base : − 161 kcal dans la formule", selected: sex == .femme) { sex = .femme }
            }
        }
    }

    @ViewBuilder var birthPage: some View {
        questionShell(title: "Quelle est votre date de naissance ?", subtitle: "Elle sert à calculer votre âge, donc votre métabolisme de base.", error: stepError(.birth)) {
            DatePicker("Date de naissance", selection: $birthDate, in: ...Date(), displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
        }
    }

    @ViewBuilder var heightPage: some View {
        questionShell(title: "Quelle est votre taille ?", subtitle: "Entre 120 et 230 cm.", error: stepError(.height)) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField("180", text: $heightText)
                    .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    .font(.inter(.largeTitle, .semibold)).multilineTextAlignment(.center)
                Text("cm").font(.inter(.title3)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder var weightPage: some View {
        questionShell(title: "Quel est votre poids ?", subtitle: "Entre 30 et 250 kg. Vous pourrez le mettre à jour à chaque pesée.", error: stepError(.weight)) {
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                TextField("80", text: $weightText)
                    .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
                    .font(.inter(.largeTitle, .semibold)).multilineTextAlignment(.center)
                Text("kg").font(.inter(.title3)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder var activityPage: some View {
        questionShell(title: "Quel est votre niveau d'activité ?", subtitle: "Il sert à estimer vos dépenses quotidiennes.", error: nil) {
            ActivityCardPicker(selection: $activity)
        }
    }

    @ViewBuilder var goalPage: some View {
        questionShell(title: "Quel est votre objectif ?", subtitle: "Il détermine vos calories et vos macros.", error: nil) {
            GoalCardPicker(selection: $goal)
        }
    }

    @ViewBuilder var pacePage: some View {
        questionShell(title: "À quel rythme ?", subtitle: goal == .lose ? "Un rythme doux est plus facile à tenir sur la durée." : "Une prise progressive limite la prise de graisse.", error: stepError(.pace)) {
            Picker("Rythme", selection: $pace) {
                Text("0,25 kg / sem.").tag(0.25)
                Text("0,5 kg / sem.").tag(0.5)
                Text("0,75 kg / sem.").tag(0.75)
            }.pickerStyle(.segmented)
            Text("Un kilo de graisse ≈ 7 700 kcal : à 0,5 kg par semaine, cela fait environ 550 kcal par jour en moins (perte) ou en plus (prise).")
                .font(.inter(.footnote)).foregroundStyle(.secondary)
            TextField("Poids cible en kg (facultatif)", text: $targetWeightText)
                .keyboardType(.decimalPad).textFieldStyle(.roundedBorder)
        }
    }

    @ViewBuilder var recapPage: some View {
        questionShell(title: "Vos objectifs", subtitle: "Calculés d'après votre profil (formule de Mifflin-St Jeor). Modifiables à tout moment dans Réglages.", error: nil) {
            if let r = recommendation, let p = builtProfile {
                VStack(alignment: .leading, spacing: 12) {
                    Text("\(Int(r.kcal)) kcal par jour")
                        .font(.inter(size: 34, weight: .bold).monospacedDigit())
                    Text("Protéines \(Int(r.p)) g · Lipides \(Int(r.l)) g · Glucides \(Int(r.g)) g")
                        .font(.inter(.body, .semibold).monospacedDigit())
                    Text("Dépense estimée : \(Int(NutritionCalc.tdee(p))) kcal par jour.")
                        .font(.inter(.footnote)).foregroundStyle(.secondary)
                    if let weeks = p.estimatedWeeksToTarget, let target = p.targetWeightKg {
                        Text("À ce rythme, environ \(weeks) semaine\(weeks > 1 ? "s" : "") pour atteindre \(target, specifier: "%.0f") kg.")
                            .font(.inter(.footnote)).foregroundStyle(.secondary)
                    }
                }
                .padding(16)
                .card(20)
            } else {
                Text("Complétez les questions précédentes pour voir vos objectifs calculés.")
                    .foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder var aiPage: some View {
        questionShell(title: "L'IA, en option", subtitle: "La photo d'un plat, l'estimation d'un repas en texte et l'import de recettes utilisent Gemini. Sans clé, la recherche, le code-barres et les recettes manuelles fonctionnent quand même.", error: nil) {
            SecureField("Clé API Gemini (gratuite)", text: $gem)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
                .textFieldStyle(.roundedBorder)
            Link("Créer une clé gratuite (Google AI Studio)", destination: URL(string: "https://aistudio.google.com")!)
                .font(.inter(.footnote))
            Text("La clé est conservée dans le trousseau de votre iPhone, jamais en clair.")
                .font(.inter(.footnote)).foregroundStyle(.secondary)
        }
    }

    var basesTitle: String {
        if let n = store.profile?.firstName, !n.isEmpty { return "C'est parti, \(n) !" }
        return "Vos bases alimentaires"
    }

    @ViewBuilder var basesPage: some View {
        questionShell(title: basesTitle, subtitle: "La recherche combine deux sources, sans compte :", error: nil) {
            Label("CIQUAL 2025 (ANSES) : \(Ciqual.rows.count) aliments, hors ligne", systemImage: "leaf.fill")
            Label("Open Food Facts : produits du commerce, en ligne", systemImage: "barcode.viewfinder")
        }
    }
}




