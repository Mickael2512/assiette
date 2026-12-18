import SwiftUI

/// Carte de choix (titre + détail facultatif), bordure verte quand sélectionnée.
/// Même langage visuel pour le sexe, l'activité et l'objectif,
/// dans l'onboarding comme dans Réglages.
struct ChoiceCard: View {
    var title: String
    var detail: String?
    var selected: Bool
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(LocalizedStringKey(title)).font(.inter(.headline)).foregroundStyle(Palette.ink)
                    if let detail {
                        Text(LocalizedStringKey(detail)).font(.inter(.subheadline)).foregroundStyle(Color(red: 0.37, green: 0.35, blue: 0.32))
                    }
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(Palette.primary)
                        .font(.inter(.title3))
                }
            }
            .padding(16)
            .background(Color.white, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .stroke(selected ? Palette.primary : Palette.ink.opacity(0.08), lineWidth: selected ? 2 : 1)
            )
        }
        .buttonStyle(.plain)
    }
}

/// Sélecteur d'activité en grandes cartes (façon Yazio).
struct ActivityCardPicker: View {
    @Binding var selection: ActivityLevel

    var body: some View {
        VStack(spacing: 12) {
            ForEach(ActivityLevel.allCases) { level in
                ChoiceCard(title: level.title, detail: level.detail, selected: selection == level) {
                    selection = level
                }
            }
        }
    }
}

/// Sélecteur d'objectif en grandes cartes (façon Yazio).
struct GoalCardPicker: View {
    @Binding var selection: Goal

    var body: some View {
        VStack(spacing: 12) {
            ForEach(Goal.allCases) { goal in
                ChoiceCard(title: goal.title, detail: goal.detail, selected: selection == goal) {
                    selection = goal
                }
            }
        }
    }
}


