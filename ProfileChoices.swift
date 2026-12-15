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
                    Text(title).font(.inter(.headline)).foregroundStyle(.primary)
                    if let detail {
                        Text(detail).font(.inter(.subheadline)).foregroundStyle(.secondary)
                    }
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                        .font(.inter(.title3))
                }
            }
            .padding(16)
            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(selected ? Color.green : Color.secondary.opacity(0.35), lineWidth: selected ? 2 : 1)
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

