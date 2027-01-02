import SwiftUI
import Combine

/// Mode cuisine : une étape à la fois, en gros caractères, avec minuteur
/// quand l'étape mentionne une durée (ex. « 10 min », « 1 h 30 », « 45 s »).
/// Page 0 = ingrédients, pages 1...N = étapes. Les minuteurs sont gardés
/// par index d'étape : ils continuent de tourner quand on change de page
/// et restent visibles dans un bandeau au-dessus des boutons de navigation.
/// Un minuteur en cours est une date de fin, pas un compteur décrémenté :
/// le temps passé en arrière-plan (autre app, écran verrouillé) est compté
/// au retour au premier plan tant que le processus vit. Rien n'est
/// persisté : app fermée = relancement sur l'accueil, comportement voulu.
struct CookingModeView: View {
    let recipe: Recipe
    @Environment(Store.self) var store
    @Environment(\.dismiss) var dismiss
    @Environment(\.scenePhase) private var scenePhase

    /// Page 0 = ingrédients, pages 1...N = étapes (étape = page - 1).
    @State private var page = 0
    /// Minuteurs par index d'étape.
    @State private var timers: [Int: StepTimer] = [:]
    /// Horloge d'affichage, rafraîchie chaque seconde et au retour
    /// au premier plan : les restes sont recalculés depuis les
    /// dates de fin, jamais décrémentés tick par tick.
    @State private var now = Date()
    @State private var ticker = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    struct StepTimer {
        var total: Int
        /// Reste figé quand le minuteur est en pause (ou terminé).
        var remainingWhenPaused: Int
        /// Date de fin quand il tourne ; nil en pause/terminé.
        var endDate: Date?

        var isRunning: Bool { endDate != nil }

        /// Secondes restantes à un instant donné, arrière-plan
        /// compris : une date de fin dépassée vaut 0, terminé.
        func remaining(at date: Date) -> Int {
            guard let endDate else { return remainingWhenPaused }
            return max(0, Int(endDate.timeIntervalSince(date).rounded(.up)))
        }
    }

    var stepCount: Int { recipe.steps.count }
    var isLastPage: Bool { page == stepCount }
    /// Index de l'étape courante (0-based), -1 sur la page ingrédients.
    var currentStep: Int { page - 1 }

    // MARK: - Détection des durées

    /// Extrait le groupe n d'un match sous forme d'entier, ou nil.
    func int(_ m: NSTextCheckingResult, _ group: Int, _ text: String) -> Int? {
        guard m.range(at: group).location != NSNotFound,
              let r = Range(m.range(at: group), in: text) else { return nil }
        return Int(text[r])
    }

    /// Durée en secondes de la première durée mentionnée dans le texte
    /// (ordre du texte respecté : on garde le motif le plus à gauche).
    /// Reconnus : « 1 h 30 », « 1h30 », « 2 h », « 1 heure », « 1 heure 30 »,
    /// « 10 min », « 20 minutes », « 15 mn », « 45 s », « 30 secondes », « 30 sec ».
    func firstDurationMatch(in text: String) -> Int? {
        let patterns: [(pattern: String, seconds: (NSTextCheckingResult, String) -> Int?)] = [
            (#"(\d+)\s*(?:h|heure)s?(?=\s*\d|\s|$|[.,;:!?])(?:\s*(\d+))?"#, { m, s in
                guard let h = int(m, 1, s) else { return nil }
                return h * 3600 + (int(m, 2, s) ?? 0) * 60
            }),
            (#"(\d+)\s*(?:min(?:ute)?s?|mn)\b"#, { m, s in
                guard let v = int(m, 1, s) else { return nil }
                return v * 60
            }),
            (#"(\d+)\s*(?:secondes?|sec|s)\b"#, { m, s in
                int(m, 1, s)
            }),
        ]
        var best: (seconds: Int, location: Int)?
        for (pattern, compute) in patterns {
            guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
                  let m = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
                  let seconds = compute(m, text), seconds > 0 else { continue }
            if best == nil || m.range.location < best!.location {
                best = (seconds, m.range.location)
            }
        }
        return best?.seconds
    }

    /// Durée (en secondes) de l'étape courante, ou nil.
    var durationSeconds: Int? {
        guard currentStep >= 0, currentStep < recipe.steps.count else { return nil }
        return firstDurationMatch(in: recipe.steps[currentStep])
    }

    // MARK: - Minuteur

    func startPauseTimer() {
        let step = currentStep
        guard let seconds = durationSeconds, seconds > 0 else { return }
        now = Date()
        if var t = timers[step] {
            if t.isRunning {
                t.remainingWhenPaused = t.remaining(at: now)
                t.endDate = nil
            } else if t.remainingWhenPaused > 0 {
                t.endDate = now.addingTimeInterval(TimeInterval(t.remainingWhenPaused))
            }
            timers[step] = t
        } else {
            timers[step] = StepTimer(total: seconds, remainingWhenPaused: seconds,
                                     endDate: now.addingTimeInterval(TimeInterval(seconds)))
        }
    }

    func resetTimer() {
        let step = currentStep
        guard let seconds = durationSeconds else { return }
        timers[step] = StepTimer(total: seconds, remainingWhenPaused: seconds, endDate: nil)
    }

    /// Pause / reprise d'un minuteur depuis le bandeau (n'importe quelle étape).
    func pauseResumeTimer(_ step: Int) {
        guard var t = timers[step] else { return }
        now = Date()
        if t.isRunning {
            t.remainingWhenPaused = t.remaining(at: now)
            t.endDate = nil
        } else if t.remainingWhenPaused > 0 {
            t.endDate = now.addingTimeInterval(TimeInterval(t.remainingWhenPaused))
        } else {
            return
        }
        timers[step] = t
    }

    /// Rafraîchit l'horloge d'affichage et fige les minuteurs dont
    /// la date de fin est passée (y compris pendant l'arrière-plan,
    /// où aucun tick n'a eu lieu) : affichés terminés, pas fantômes.
    func tick() {
        now = Date()
        for key in Array(timers.keys) {
            guard var t = timers[key], let endDate = t.endDate, endDate <= now else { continue }
            t.remainingWhenPaused = 0
            t.endDate = nil
            timers[key] = t
        }
    }

    /// « 1 h 30 », « 20 min », « 45 s ».
    func durationLabel(_ seconds: Int) -> String {
        if seconds >= 3600 {
            let h = seconds / 3600, m = (seconds % 3600) / 60
            return m > 0 ? "\(h) h \(String(format: "%02d", m))" : "\(h) h"
        }
        if seconds >= 60 { return "\(seconds / 60) min" }
        return "\(seconds) s"
    }

    /// « 1:05:30 » ou « 09:30 ».
    func countdown(_ seconds: Int) -> String {
        if seconds >= 3600 {
            return String(format: "%d:%02d:%02d", seconds / 3600, (seconds % 3600) / 60, seconds % 60)
        }
        return String(format: "%02d:%02d", seconds / 60, seconds % 60)
    }

    // MARK: - Navigation

    func advance() {
        if isLastPage { finish() } else { page += 1 }
    }

    func finish() {
        var r = recipe
        r.cooked += 1
        r.lastCooked = Date()
        store.put(r)
        dismiss()
    }

    // MARK: - Vues

    var progressTitle: String {
        page == 0 ? String(localized: "Ingrédients") : String(format: String(localized: "Étape %lld / %lld"), page, stepCount)
    }

    var bottomLabel: String {
        if page == 0 { return String(localized: "Commencer") }
        return isLastPage ? String(localized: "Terminer") : String(localized: "Suivant")
    }

    func timerCard(_ seconds: Int) -> some View {
        let t = timers[currentStep]
        let remaining = t?.remaining(at: now) ?? seconds
        let running = t?.isRunning ?? false
        let finished = t != nil && remaining == 0
        let startLabel = t == nil ? String(localized: "Démarrer") : (running ? String(localized: "Pause") : String(localized: "Reprendre"))
        return VStack(spacing: 14) {
            HStack {
                Image(systemName: "timer").font(.inter(.title2))
                Text("Minuteur · \(durationLabel(seconds))").font(.inter(.headline))
                Spacer()
            }
            if finished {
                Label("Temps écoulé !", systemImage: "checkmark.circle.fill")
                    .font(.inter(.title2, .bold))
                    .foregroundStyle(Palette.primary)
            } else {
                Text(countdown(remaining))
                    .font(.inter(size: 56, weight: .bold).monospacedDigit())
            }
            HStack(spacing: 12) {
                Button(startLabel) { startPauseTimer() }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                    .disabled(finished)
                Button("Réinitialiser") { resetTimer() }
                    .buttonStyle(.bordered).controlSize(.large)
            }
        }
        .padding(18)
        .card()
    }

    var ingredientsPage: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Ingrédients").font(.inter(.largeTitle, .bold))
            Text(String(localized: "Pour \(recipe.servings) portion"))
                .font(.inter(.subheadline)).foregroundStyle(Palette.muted)
            VStack(alignment: .leading, spacing: 10) {
                if recipe.ingredients.isEmpty {
                    Text("Aucun ingrédient listé.").foregroundStyle(Palette.muted)
                } else {
                    ForEach(recipe.ingredients, id: \.self) { Text("• \($0)") }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(18)
            .card()
        }
        .padding()
    }

    var stepPage: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text(recipe.steps[currentStep])
                .font(.inter(.title2, .semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
            if let seconds = durationSeconds {
                timerCard(seconds)
            }
        }
        .padding()
    }

    /// Bandeau des minuteurs démarrés, visible sur toutes les pages
    /// (ingrédients comprise) : une ligne par minuteur, triée par index
    /// d'étape, avec compte à rebours et pause/reprise. N'apparaît que
    /// s'il y a au moins un minuteur démarré.
    @ViewBuilder var activeTimersBanner: some View {
        if !timers.isEmpty {
            VStack(spacing: 8) {
                ForEach(timers.keys.sorted(), id: \.self) { step in
                    if let t = timers[step] {
                        HStack(spacing: 10) {
                            Image(systemName: "timer").font(.inter(.headline))
                            Text("Étape \(step + 1)").font(.inter(.headline))
                            Spacer()
                            if t.remaining(at: now) == 0 {
                                Text("Temps écoulé !")
                                    .font(.inter(.headline))
                                    .foregroundStyle(Palette.primary)
                            } else {
                                Text(countdown(t.remaining(at: now)))
                                    .font(.inter(.headline).monospacedDigit())
                                Button { pauseResumeTimer(step) } label: {
                                    Image(systemName: t.isRunning ? "pause.fill" : "play.fill")
                                        .frame(minWidth: 44, minHeight: 44)
                                }
                                .buttonStyle(.bordered)
                                .accessibilityLabel(t.isRunning ? String(localized: "Mettre le minuteur en pause") : String(localized: "Reprendre le minuteur"))
                            }
                        }
                    }
                }
            }
            .padding(12)
            .card()
            .padding(.horizontal)
            .padding(.top, 8)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack {
                        Text(progressTitle).font(.inter(.headline))
                        Spacer()
                        Text("\(page) / \(stepCount)").font(.inter(.subheadline).monospacedDigit()).foregroundStyle(Palette.muted)
                    }
                    ProgressView(value: Double(page), total: Double(max(1, stepCount)))
                }
                .padding()
                ScrollView {
                    Group {
                        if page == 0 { ingredientsPage } else { stepPage }
                    }.readableWidth()
                }
                activeTimersBanner
                HStack(spacing: 12) {
                    Button { if page > 0 { page -= 1 } } label: {
                        Label("Précédent", systemImage: "chevron.left").frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered).controlSize(.large)
                    .disabled(page == 0)
                    Button { advance() } label: {
                        Label(bottomLabel, systemImage: isLastPage ? "checkmark" : "chevron.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent).controlSize(.large)
                }
                .padding()
            }
            .navigationTitle(recipe.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Fermer") { dismiss() }
                }
            }
            .onReceive(ticker) { _ in tick() }
            .onAppear { tick() }
            .onChange(of: scenePhase) { _, phase in
                // Retour au premier plan : même étape, minuteurs
                // recalculés depuis leurs dates de fin (le temps
                // en arrière-plan est compté).
                if phase == .active { tick() }
            }
        }
    }
}



