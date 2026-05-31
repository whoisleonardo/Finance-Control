import SwiftUI

struct PaceSelector: View {
    @Binding var selection: SavingPace
    let plans: [SavingPace: WishPlan]

    var body: some View {
        VStack(spacing: 8) {
            ForEach(SavingPace.allCases) { pace in
                PaceCard(
                    pace: pace,
                    plan: plans[pace],
                    isSelected: selection == pace
                ) {
                    Haptics.light()
                    selection = pace
                }
            }
        }
    }
}

private struct PaceCard: View {
    let pace: SavingPace
    let plan: WishPlan?
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: pace.iconName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isSelected ? pace.color : Color.textTertiary)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(pace.label)
                        .font(.appFootnote.bold())
                        .foregroundStyle(isSelected ? Color.textPrimary : Color.textSecondary)
                    Text(pace.subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(Color.textTertiary)
                }

                Spacer()

                if let plan {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(monthsLabel(plan.months))
                            .font(.appFootnote.bold())
                            .foregroundStyle(isSelected ? pace.color : Color.textSecondary)
                        Text("\(Formatters.brl(plan.monthly))/mês · \(pace.subtitle)")
                            .font(.system(size: 11))
                            .foregroundStyle(Color.textTertiary)
                            .lineLimit(1)
                    }
                }
            }
            .padding(12)
            .background(isSelected ? pace.color.opacity(0.10) : Color.bgElevated)
            .clipShape(RoundedRectangle(cornerRadius: .r12))
            .overlay(
                RoundedRectangle(cornerRadius: .r12)
                    .stroke(isSelected ? pace.color.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(
            "Ritmo \(pace.label), \(plan.map { monthsLabel($0.months) } ?? ""), \(plan.map { Formatters.brl($0.monthly) } ?? "") por mês, \(pace.subtitle)"
        )
    }

    private func monthsLabel(_ months: Int) -> String {
        months == 1 ? "1 mês" : "\(months) meses"
    }
}
