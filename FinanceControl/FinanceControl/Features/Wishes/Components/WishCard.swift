import SwiftUI

struct WishCard: View {
    let wish: Wish
    let category: Category?
    let plan: WishPlan

    private var color: Color {
        Color(hex: category?.colorHex ?? "#5BB88A")
    }
    private var progress: Double {
        guard wish.value > 0 else { return 0 }
        return NSDecimalNumber(decimal: wish.saved / wish.value).doubleValue
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 12) {
                CategoryGlyph(
                    symbol: category?.sfSymbol ?? "star.fill",
                    color: color, size: 44
                )

                VStack(alignment: .leading, spacing: 2) {
                    Text(wish.title)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                        .lineLimit(1)
                    Text(Formatters.brl(wish.value))
                        .font(.currency(size: 15))
                        .foregroundStyle(Color.textPrimary)
                        .minimumScaleFactor(0.8)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text(Formatters.brl(wish.saved))
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                        .minimumScaleFactor(0.8)
                    Text(plan.months == 0 ? "Conquistado" : "\(plan.months) meses")
                        .font(.appFootnote)
                        .foregroundStyle(plan.months == 0 ? Color.save : Color.textSecondary)
                }
            }

            WishProgressBar(progress: progress, color: color)

            HStack(spacing: 6) {
                PacePill(pace: wish.pace)
                Text("\(Formatters.brl(plan.monthly))/mês")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                if plan.months > 0 {
                    Text("até \(monthYear(plan.finishDate))")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
        .overlay(RoundedRectangle(cornerRadius: .r16).stroke(Color.hairline, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(wish.title), \(Formatters.brl(wish.value))")
        .accessibilityValue("\(plan.months == 0 ? "Conquistado" : "\(plan.months) meses restantes"), \(Formatters.brl(plan.monthly)) por mês")
    }

    private func monthYear(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "MMM yyyy"
        return f.string(from: date).capitalized
    }
}

struct WishProgressBar: View {
    let progress: Double
    let color: Color
    @State private var animated = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.bgRaised)
                Capsule()
                    .fill(color)
                    .frame(width: geo.size.width * (animated ? min(1, max(0, progress)) : 0))
            }
        }
        .frame(height: 6)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { animated = true }
        }
    }
}

struct PacePill: View {
    let pace: SavingPace

    var body: some View {
        HStack(spacing: 3) {
            Image(systemName: pace.iconName)
                .font(.system(size: 9, weight: .semibold))
            Text(pace.label)
                .font(.system(size: 11, weight: .medium))
        }
        .foregroundStyle(pace.color)
        .padding(.horizontal, 7)
        .padding(.vertical, 3)
        .background(pace.color.opacity(0.18))
        .clipShape(Capsule())
    }
}
