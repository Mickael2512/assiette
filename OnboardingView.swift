import SwiftUI

/// Écran de premier lancement : objectifs, clé Gemini (optionnelle), bases alimentaires.
struct OnboardingView: View {
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @AppStorage("hasOnboarded") private var done = false
    @State private var page = 0
    @State private var gem = Keychain.get() ?? ""

    var body: some View {
        NavigationStack {
            TabView(selection: $page) {
                goalsPage.tag(0)
                aiPage.tag(1)
                basesPage.tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .always))
            .navigationTitle("Bienvenue dans Assiette")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if page < 2 { Button("Passer") { finish() } }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(page < 2 ? "Suivant" : "Commencer") {
                        if page < 2 { withAnimation { page += 1 } } else { finish() }
                    }
                    .buttonStyle(.borderedProminent)
                }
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

    @ViewBuilder var goalsPage: some View {
        @Bindable var s = store
        VStack(alignment: .leading, spacing: 20) {
            Text("Vos objectifs").font(.largeTitle.bold())
            Text("Ils servent à calculer vos anneaux et vos bilans. Modifiables à tout moment dans Réglages.")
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
