import SwiftUI

/// Configuration de départ, refaite le 16/12/2026 dans la charte
/// affranchi (crème, vert citron doux, Inter, pilules noires) :
/// une question par écran, clavier propre sans boutons répétés,
/// aucune clé à saisir, aucune source alimentaire affichée.
/// Parcours : bienvenue, prénom, sexe, naissance, taille, poids,
/// activité, objectif, rythme si besoin, pays, objectifs calculés,
/// Apple Santé, consentement IA, Premium doux, c'est parti.
struct OnboardingView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasOnboarded") private var done = false
    @AppStorage("foodCountry") private var foodCountry = "auto"
    @State private var page = 0
    @FocusState private var fieldFocused: Bool
    @State private var showPaywall = false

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
    @State private var healthChoice: String? // nil = pas encore choisi
    @State private var healthBusy = false
    @State private var aiChoice: Bool?

    enum Step {
        case welcome, firstName, sex, birth, height, weight, activity,
             goal, pace, country, recap, health, aiConsent, premium, done
    }
    var steps: [Step] {
        var s: [Step] = [.welcome, .firstName, .sex, .birth, .height,
                         .weight, .activity, .goal]
        if goal.needsPace { s.append(.pace) }
        s += [.country, .recap, .health, .aiConsent, .premium, .done]
        return s
    }
    var currentStep: Step { steps[min(page, steps.count - 1)] }
    var isLastPage: Bool { page >= steps.count - 1 }

    // MARK: - Validation
    var parsedHeight: Double? { Units.heightCm(fromInput: heightText) }
    var parsedWeight: Double? { Units.parseDecimal(weightText).map { Units.weightKg(fromDisplay: $0) } }
    var parsedTargetWeight: Double? {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty else { return nil }
        return Units.parseDecimal(t).map { Units.weightKg(fromDisplay: $0) }
    }
    var targetWeightFieldValid: Bool {
        let t = targetWeightText.trimmingCharacters(in: .whitespaces)
        if t.isEmpty { return true }
        guard let v = parsedTargetWeight, (30...250).contains(v) else { return false }
        return true
    }
    var profileAge: Int { NutritionCalc.age(birthDate: birthDate) }
    var nameTrimmed: String { firstName.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// Erreur à afficher seulement si le champ a été touché.
    func stepError(_ step: Step) -> String? {
        switch step {
        case .firstName:
            return nameTrimmed.isEmpty && !firstName.isEmpty ? String(localized: "Indiquez votre prénom.") : nil
        case .birth:
            return (birthDate > Date() || profileAge < 16 || profileAge > 100)
                ? String(localized: "assiette est réservée aux 16 ans et plus. Vérifiez la date de naissance (âge entre 16 et 100 ans).") : nil
        case .height:
            if heightText.isEmpty { return nil }
            guard let h = parsedHeight, (120...230).contains(h) else { return String(format: String(localized: "Indiquez une taille entre %@ et %@."), Units.heightText(120), Units.heightText(230)) }
            return nil
        case .weight:
            if weightText.isEmpty { return nil }
            guard let w = parsedWeight, (30...250).contains(w) else { return String(format: String(localized: "Indiquez un poids entre %@ et %@."), Units.weightText(30), Units.weightText(250)) }
            return nil
        case .pace:
            return targetWeightFieldValid ? nil : String(format: String(localized: "Indiquez un poids cible entre %@ et %@ (ou laissez vide)."), Units.weightText(30), Units.weightText(250))
        default:
            return nil
        }
    }

    func isStepValid(_ step: Step) -> Bool {
        switch step {
        case .firstName: return !nameTrimmed.isEmpty
        case .birth: return !(birthDate > Date() || profileAge < 16 || profileAge > 100)
        case .height: guard let h = parsedHeight else { return false }; return (120...230).contains(h)
        case .weight: guard let w = parsedWeight else { return false }; return (30...250).contains(w)
        case .pace: return targetWeightFieldValid
        case .health: return healthChoice != nil
        case .aiConsent: return aiChoice != nil
        default: return true
        }
    }
    var currentStepValid: Bool { isStepValid(currentStep) }

    var builtProfile: UserProfile? {
        guard let h = parsedHeight, (120...230).contains(h),
              let w = parsedWeight, (30...250).contains(w),
              targetWeightFieldValid, !nameTrimmed.isEmpty,
              !(birthDate > Date() || profileAge < 16 || profileAge > 100) else { return nil }
        return UserProfile(firstName: nameTrimmed, birthDate: birthDate, sex: sex,
                           heightCm: h, weightKg: w, activity: activity, goal: goal,
                           paceKgPerWeek: pace, targetWeightKg: parsedTargetWeight)
    }

    func applyProfileAndGoals() {
        guard let p = builtProfile else { return }
        store.updateProfile(p)
        let m = NutritionCalc.recommendedGoal(p)
        store.goal = m
        store.save()
        recommendation = m
    }

    func goNext() {
        fieldFocused = false
        if isLastPage { finish(); return }
        let next = min(page + 1, steps.count - 1)
        if steps[next] == .recap { applyProfileAndGoals() }
        withAnimation(.easeInOut(duration: 0.25)) { page = next }
    }

    func finish() {
        // Consentement IA et Premium déjà présentés ici : ne pas les
        // représenter en feuilles juste après la configuration.
        if let aiChoice { AIConsent.set(aiChoice) }
        UserDefaults.standard.set(true, forKey: "paywallShownAfterOnboarding")
        store.save()
        done = true
        dismiss()
    }

    // MARK: - Coquille

    var body: some View {
        ZStack {
            Palette.cream.ignoresSafeArea()
            VStack(spacing: 0) {
                header
                ScrollView {
                    stepView(currentStep)
                        .frame(maxWidth: 680, alignment: .leading)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.horizontal, 20)
                        .padding(.top, 12)
                        .padding(.bottom, 24)
                        .id(page)
                        .transition(.opacity)
                }
                .scrollDismissesKeyboard(.interactively)
                bottomBar
            }
        }
        .preferredColorScheme(.light)
        .sheet(isPresented: $showPaywall) {
            NavigationStack { PaywallView() }.font(.inter(.body))
        }
        .onChange(of: steps.count) { _, count in
            if page >= count { page = count - 1 }
        }
        .task {
            guard !prefilled, let p = store.profile else { return }
            prefilled = true
            firstName = p.firstName; birthDate = p.birthDate; sex = p.sex
            heightText = Units.heightInputText(p.heightCm); weightText = Units.decimal(Units.weightValue(p.weightKg), digits: 1)
            activity = p.activity; goal = p.goal
            pace = p.paceKgPerWeek
            targetWeightText = p.targetWeightKg.map { Units.decimal(Units.weightValue($0), digits: 1) } ?? ""
        }
    }

    var header: some View {
        VStack(spacing: 14) {
            HStack {
                Text("assiette").font(.inter(.headline, .heavy)).foregroundStyle(Palette.ink)
                Spacer()
                if page > 0 && !isLastPage {
                    Button("Passer la configuration") { finish() }
                        .font(.inter(.subheadline, .semibold))
                        .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                }
            }
            // Progression : barre verte citron sur fond encre à 8 %.
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Palette.ink.opacity(0.08))
                    Capsule().fill(Palette.primary)
                        .frame(width: geo.size.width * CGFloat(page + 1) / CGFloat(steps.count))
                }
            }
            .frame(height: 6)
            .animation(.easeInOut(duration: 0.25), value: page)
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 8)
        .readableWidth(720)
    }

    var bottomBar: some View {
        VStack(spacing: 10) {
            Button(action: goNext) {
                Text(isLastPage ? "Commencer" : currentStep == .premium ? "Continuer gratuitement" : "Continuer")
                    .font(.inter(.headline, .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(currentStepValid ? Palette.ink : Palette.ink.opacity(0.25),
                                in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(!currentStepValid)
            HStack {
                if page > 0 {
                    Button("Retour") {
                        fieldFocused = false
                        withAnimation(.easeInOut(duration: 0.25)) { page -= 1 }
                    }
                    .font(.inter(.subheadline, .semibold))
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                }
                Spacer()
                Text("Étape \(page + 1) sur \(steps.count)")
                    .font(.inter(.footnote))
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
        .padding(.bottom, 14)
        .readableWidth(720)
        .background(Palette.cream)
    }

    // MARK: - Pages

    @ViewBuilder func question(title: String, subtitle: String, error: String?,
                               @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            Text(LocalizedStringKey(title)).font(.inter(.largeTitle, .heavy)).foregroundStyle(Palette.ink)
            Text(LocalizedStringKey(subtitle)).font(.inter(.body))
                .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            content()
            if let error {
                Text(error).font(.inter(.footnote, .semibold)).foregroundStyle(Palette.coral)
            }
        }
    }

    /// Champ de saisie en carte blanche arrondie, charte graphique.
    @ViewBuilder func bigField(_ placeholder: String, text: Binding<String>,
                               unit: String?, keyboard: UIKeyboardType) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            TextField(placeholder, text: text)
                .keyboardType(keyboard)
                .autocorrectionDisabled()
                .focused($fieldFocused)
                .submitLabel(.continue)
                .onSubmit { if currentStepValid { goNext() } }
                .font(.inter(size: 34, weight: .bold).monospacedDigit())
                .foregroundStyle(Palette.ink)
                .multilineTextAlignment(unit == nil ? .leading : .center)
            if let unit {
                Text(unit).font(.inter(.title3, .semibold))
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            }
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 16)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
            .stroke(fieldFocused ? Palette.primary : Palette.ink.opacity(0.08),
                    lineWidth: fieldFocused ? 2 : 1))
    }

    @ViewBuilder func stepView(_ step: Step) -> some View {
        switch step {
        case .welcome: welcomePage
        case .firstName: firstNamePage
        case .sex: sexPage
        case .birth: birthPage
        case .height: heightPage
        case .weight: weightPage
        case .activity: activityPage
        case .goal: goalPage
        case .pace: pacePage
        case .country: countryPage
        case .recap: recapPage
        case .health: healthPage
        case .aiConsent: aiConsentPage
        case .premium: premiumPage
        case .done: donePage
        }
    }

    @ViewBuilder var welcomePage: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("🍋").font(.inter(size: 56, weight: .bold))
            Text("Bienvenue dans assiette")
                .font(.inter(.largeTitle, .heavy)).foregroundStyle(Palette.ink)
            Text("Le suivi alimentaire simple : photo du plat, code-barres, recettes du web importées en un tap.")
                .font(.inter(.body)).foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            VStack(alignment: .leading, spacing: 12) {
                Label("Utilisable gratuitement, sans compte", systemImage: "checkmark.circle.fill")
                Label("Vos données restent sur votre iPhone", systemImage: "lock.fill")
                Label("Premium à moins de 2 € par mois, si vous le souhaitez", systemImage: "crown.fill")
            }
            .font(.inter(.callout, .semibold)).foregroundStyle(Palette.ink)
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            Text("Quelques questions pour calculer vos objectifs. Tout est modifiable ensuite dans Réglages.")
                .font(.inter(.footnote)).foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
        }
    }

    @ViewBuilder var firstNamePage: some View {
        question(title: "Comment vous appelez-vous ?",
                 subtitle: "L'app vous saluera par votre prénom.",
                 error: stepError(.firstName)) {
            bigField(String(localized: "Prénom"), text: $firstName, unit: nil, keyboard: .default)
        }
    }

    @ViewBuilder var sexPage: some View {
        question(title: "Vous êtes…",
                 subtitle: "Le calcul du métabolisme de base diffère légèrement entre hommes et femmes.",
                 error: nil) {
            VStack(spacing: 12) {
                ChoiceCard(title: "Homme", detail: nil, selected: sex == .homme) { sex = .homme }
                ChoiceCard(title: "Femme", detail: nil, selected: sex == .femme) { sex = .femme }
            }
        }
    }

    @ViewBuilder var birthPage: some View {
        question(title: "Quelle est votre date de naissance ?",
                 subtitle: "Elle sert à calculer votre âge, donc votre métabolisme de base.",
                 error: stepError(.birth)) {
            DatePicker("Date de naissance", selection: $birthDate, in: ...Date(),
                       displayedComponents: .date)
                .datePickerStyle(.graphical)
                .labelsHidden()
                .tint(Palette.primary)
                .padding(8)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    @ViewBuilder var heightPage: some View {
        question(title: "Quelle est votre taille ?", subtitle: String(format: String(localized: "Entre %@ et %@."), Units.heightText(120), Units.heightText(230)),
                 error: stepError(.height)) {
            bigField(Units.height == "in" ? "5'11" : "180", text: $heightText, unit: Units.heightLabel, keyboard: Units.height == "in" ? .numbersAndPunctuation : .decimalPad)
        }
    }

    @ViewBuilder var weightPage: some View {
        question(title: "Quel est votre poids ?",
                 subtitle: String(format: String(localized: "Entre %@ et %@. Vous pourrez le mettre à jour à chaque pesée."), Units.weightText(30), Units.weightText(250)),
                 error: stepError(.weight)) {
            bigField(Units.weight == "lb" ? "176" : "80", text: $weightText, unit: Units.weight, keyboard: .decimalPad)
        }
    }

    @ViewBuilder var activityPage: some View {
        question(title: "Quel est votre niveau d'activité ?",
                 subtitle: "Il sert à estimer vos dépenses quotidiennes.", error: nil) {
            ActivityCardPicker(selection: $activity)
        }
    }

    @ViewBuilder var goalPage: some View {
        question(title: "Quel est votre objectif ?",
                 subtitle: "Il détermine vos calories et vos macros.", error: nil) {
            GoalCardPicker(selection: $goal)
        }
    }

    @ViewBuilder var pacePage: some View {
        question(title: "À quel rythme ?",
                 subtitle: goal == .lose ? "Un rythme doux est plus facile à tenir sur la durée."
                                          : "Une prise progressive limite la prise de graisse.",
                 error: stepError(.pace)) {
            VStack(spacing: 12) {
                ForEach([0.25, 0.5, 0.75], id: \.self) { value in
                    ChoiceCard(title: Units.paceText(value),
                               detail: value == 0.5 ? String(localized: "Le rythme le plus courant") : nil,
                               selected: pace == value) { pace = value }
                }
            }
            bigField(String(localized: "Poids cible (facultatif)"), text: $targetWeightText,
                     unit: Units.weight, keyboard: .decimalPad)
        }
    }

    @ViewBuilder var countryPage: some View {
        question(title: String(localized: "Dans quel pays mangez-vous ?"),
                 subtitle: String(localized: "Les aliments proposés en premier seront ceux de ce pays. Automatique suit le pays de votre iPhone, puis sa langue."),
                 error: nil) {
            VStack(spacing: 12) {
                ForEach(FoodCountry.allCases, id: \.rawValue) { country in
                    ChoiceCard(title: country.title,
                               detail: country == .auto ? String(localized: "Selon le pays de l'iPhone") : nil,
                               selected: foodCountry == country.rawValue) {
                        foodCountry = country.rawValue
                        Ciqual.load()
                    }
                }
            }
        }
    }

    @ViewBuilder var recapPage: some View {
        question(title: "Vos objectifs",
                 subtitle: String(localized: "Calculés d'après votre profil. Modifiables à tout moment dans Réglages."),
                 error: nil) {
            if let r = recommendation, let p = builtProfile {
                VStack(alignment: .leading, spacing: 14) {
                    Text(String(format: String(localized: "%@ par jour"), Units.energyText(r.kcal)))
                        .font(.inter(size: 34, weight: .heavy).monospacedDigit())
                        .foregroundStyle(Palette.ink)
                    HStack(spacing: 10) {
                        macroChip(String(localized: "Protéines"), Int(r.p), Palette.coral)
                        macroChip(String(localized: "Lipides"), Int(r.l), Palette.amber)
                        macroChip(String(localized: "Glucides"), Int(r.g), Palette.teal)
                    }
                    Text(String(format: String(localized: "Dépense estimée : %@ par jour."), Units.energyText(NutritionCalc.tdee(p))))
                        .font(.inter(.footnote))
                        .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                    if let weeks = p.estimatedWeeksToTarget, let target = p.targetWeightKg {
                        Text(String(format: String(localized: "À ce rythme, environ %lld semaine pour atteindre %@."), weeks, Units.weightText(target)))
                            .font(.inter(.footnote))
                            .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                    }
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            } else {
                Text("Complétez les questions précédentes pour voir vos objectifs calculés.")
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            }
        }
    }

    @ViewBuilder func macroChip(_ label: String, _ grams: Int, _ color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(grams) g").font(.inter(.headline, .bold).monospacedDigit())
                .foregroundStyle(Palette.ink)
            Text(label).font(.inter(.caption, .semibold))
                .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
        }
        .padding(.horizontal, 12).padding(.vertical, 10)
        .background(color.opacity(0.14), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    // MARK: - Apple Santé

    @ViewBuilder var healthPage: some View {
        question(title: String(localized: "Connecter Apple Santé ?"),
                 subtitle: String(localized: "assiette écrira dans Santé vos repas en détail (calories, macros, fibres, vitamines et minéraux connus), votre eau, vos pesées et votre taille, et lira votre poids et votre activité (pas, distance, calories brûlées, exercices). Rien n'est utilisé pour la publicité, et vous pourrez révoquer l'accès à tout moment."),
                 error: nil) {
            VStack(spacing: 12) {
                Button {
                    healthBusy = true
                    Task {
                        await HealthKitManager.shared.requestAuthorization()
                        healthBusy = false
                        if HealthKitManager.shared.status == .authorized {
                            UserDefaults.standard.set(true, forKey: "healthSyncEnabled")
                            healthChoice = "connected"
                            store.syncHealthWeights()
                        } else {
                            UserDefaults.standard.set(false, forKey: "healthSyncEnabled")
                            healthChoice = "denied"
                        }
                    }
                } label: {
                    HStack {
                        Image(systemName: "heart.fill").foregroundStyle(Palette.coral)
                        Text(healthBusy ? "Connexion…" : String(localized: "Connecter Apple Santé"))
                            .font(.inter(.headline, .bold)).foregroundStyle(Palette.ink)
                        Spacer()
                        if healthChoice == "connected" {
                            Image(systemName: "checkmark.circle.fill").foregroundStyle(Palette.primary)
                        }
                    }
                    .padding(18)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
                    .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .stroke(healthChoice == "connected" ? Palette.primary : Palette.ink.opacity(0.08),
                                lineWidth: healthChoice == "connected" ? 2 : 1))
                }
                .buttonStyle(.plain)
                .disabled(healthBusy)
                ChoiceCard(title: String(localized: "Plus tard"),
                           detail: String(localized: "Vous pourrez l'activer dans Réglages → Apple Santé"),
                           selected: healthChoice == "later") {
                    UserDefaults.standard.set(false, forKey: "healthSyncEnabled")
                    healthChoice = "later"
                }
                if healthChoice == "denied" {
                    Text("L'autorisation n'a pas été accordée. L'app fonctionne normalement sans Santé, et vous pourrez réessayer dans Réglages → Apple Santé.")
                        .font(.inter(.footnote, .semibold)).foregroundStyle(Palette.coral)
                }
            }
        }
    }

    // MARK: - Consentement IA

    @ViewBuilder var aiConsentPage: some View {
        question(title: "L'intelligence artificielle",
                 subtitle: String(localized: "Photo de plat, texte décrivant un repas, texte ou photo de recette à importer, résumé de votre journée ou de votre semaine avec vos objectifs pour l'analyse : le contenu que vous soumettez est envoyé, via notre serveur relais hébergé chez Cloudflare, à l'un des prestataires suivants, selon celui qui répond : Google (Gemini), Z.ai (GLM), Cloudflare Workers AI (modèles Llama de Meta) et, s'il est activé, Groq, uniquement pour produire la réponse. Sur iPhone compatible, le texte peut aussi être traité sur l'appareil par le modèle d'Apple, sans envoi. Selon le service qui répond, il peut être conservé temporairement conformément à ses conditions, et certains services gratuits peuvent utiliser les données pour améliorer leurs modèles. Jamais de publicité, jamais de vente de données. Aucune clé à saisir. N'envoyez pas d'informations sensibles ou identifiantes."),
                 error: nil) {
            VStack(spacing: 12) {
                ChoiceCard(title: "J'accepte",
                           detail: String(localized: "Les fonctions d'IA seront disponibles avec Premium"),
                           selected: aiChoice == true) { aiChoice = true }
                ChoiceCard(title: "Je refuse",
                           detail: String(localized: "L'IA sera désactivée, le reste de l'app fonctionne normalement"),
                           selected: aiChoice == false) { aiChoice = false }
                Text(healthDisclaimer)
                    .font(.inter(.footnote))
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            }
        }
    }

    // MARK: - Premium doux

    @ViewBuilder var premiumPage: some View {
        question(title: "assiette premium",
                 subtitle: String(localized: "Le journal, la recherche, le code-barres et le suivi restent gratuits, avec 10 recettes incluses. Premium débloque l'estimation par photo du plat ou texte, les analyses, le partage de recettes depuis les réseaux sociaux, les recettes illimitées et le résumé hebdomadaire. Prix en France ci-dessous, selon le pays."),
                 error: nil) {
            VStack(alignment: .leading, spacing: 14) {
                HStack(spacing: 10) {
                    VStack(spacing: 2) {
                        Text("19,99 €").font(.inter(.headline, .bold)).foregroundStyle(Palette.ink)
                        Text("par an").font(.inter(.caption, .semibold))
                            .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Palette.primary.opacity(0.14),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    VStack(spacing: 2) {
                        Text("1,99 €").font(.inter(.headline, .bold)).foregroundStyle(Palette.ink)
                        Text("par mois").font(.inter(.caption, .semibold))
                            .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                    }
                    .padding(.horizontal, 12).padding(.vertical, 10)
                    .background(Palette.primary.opacity(0.14),
                                in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                }
                Button { showPaywall = true } label: {
                    Text("Découvrir Premium")
                        .font(.inter(.headline, .bold)).foregroundStyle(Palette.primary)
                }
                .buttonStyle(.plain)
                Text("Sans engagement, annulable à tout moment dans les réglages de votre compte Apple. Vous pouvez aussi continuer gratuitement.")
                    .font(.inter(.footnote))
                    .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
    }

    @ViewBuilder var donePage: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("🍋").font(.inter(size: 56, weight: .bold))
            Text(nameTrimmed.isEmpty ? String(localized: "C'est parti !") : String(format: String(localized: "C'est parti, %@ !"), nameTrimmed))
                .font(.inter(.largeTitle, .heavy)).foregroundStyle(Palette.ink)
            Text("Ajoutez votre premier repas : recherche, photo, code-barres ou description en texte.")
                .font(.inter(.body)).foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
            Text("fait avec 💛 par affranchi.app")
                .font(.inter(.footnote))
                .foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
        }
    }
}





