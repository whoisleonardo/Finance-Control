import SwiftUI
import SwiftData

struct WishDetailView: View {
    let wish: Wish
    let planner: WishPlanner

    @State private var selectedPace: SavingPace
    @Query private var categories: [Category]

    init(wish: Wish, planner: WishPlanner) {
        self.wish = wish
        self.planner = planner
        _selectedPace = State(initialValue: wish.pace)
    }

    private var category: Category? { categories.first { $0.id == wish.categoryID } }
    private var color: Color { Color(hex: category?.colorHex ?? "#5BB88A") }

    private var plan: WishPlan { planner.plan(for: wish, pace: selectedPace) }
    private var progressFraction: Double {
        guard wish.value > 0 else { return 0 }
        return NSDecimalNumber(decimal: wish.saved / wish.value).doubleValue
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                VStack(spacing: 12) {
                    CategoryGlyph(symbol: category?.sfSymbol ?? "star.fill",
                                  color: color, size: 72)
                    Text(wish.title)
                        .font(.appTitle)
                        .foregroundStyle(Color.textPrimary)
                        .multilineTextAlignment(.center)
                    if let cat = category {
                        Text(cat.name)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(color)
                            .padding(.horizontal, 10).padding(.vertical, 4)
                            .background(color.opacity(0.18))
                            .clipShape(Capsule())
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 8)

                progressCard.padding(.horizontal, 20)
                forecastCard.padding(.horizontal, 20)
                paceSwitcherCard.padding(.horizontal, 20)
                recommendationsCard.padding(.horizontal, 20)
                Color.clear.frame(height: 120)
            }
            .padding(.top, 8)
        }
        .background(Color.bgBase.ignoresSafeArea())
        .navigationTitle(wish.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu {
                    Button("Editar desejo", systemImage: "pencil") { }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
        .safeAreaInset(edge: .bottom) { actionBar }
    }

    // MARK: – Progress card (ring)

    private var progressCard: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.bgRaised, lineWidth: 8)
                Circle()
                    .trim(from: 0, to: min(1, progressFraction))
                    .stroke(color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.6), value: progressFraction)
                Text("\(Int((progressFraction * 100).rounded()))%")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.textPrimary)
            }
            .frame(width: 96, height: 96)

            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Faltam")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                    Text(Formatters.brl(plan.remaining))
                        .font(.currency(size: 22))
                        .foregroundStyle(Color.textPrimary)
                        .minimumScaleFactor(0.8)
                        .accessibilityValue(Formatters.brl(plan.remaining))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Guardado")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                    Text(Formatters.brl(wish.saved))
                        .font(.currency(size: 22))
                        .foregroundStyle(color)
                        .minimumScaleFactor(0.8)
                        .accessibilityValue(Formatters.brl(wish.saved))
                }
            }
        }
        .padding(20)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    // MARK: – Forecast card

    private var forecastCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Previsão")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textSecondary)
                Spacer()
                Text(selectedPace.label)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(selectedPace.color)
                    .padding(.horizontal, 8).padding(.vertical, 3)
                    .background(selectedPace.color.opacity(0.18))
                    .clipShape(Capsule())
            }

            HStack(alignment: .firstTextBaseline) {
                Text(monthsLabel(plan.months))
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.textPrimary)
                    .minimumScaleFactor(0.7)
                Spacer()
                Text(monthYear(plan.finishDate))
                    .font(.appFootnote)
                    .foregroundStyle(Color.textTertiary)
            }

            ProjectionChart(
                points: planner.projection(for: wish, pace: selectedPace),
                targetValue: wish.value
            )
        }
        .padding(20)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    // MARK: – Pace switcher

    private var paceSwitcherCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Ritmo")
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)

            let allPlans = Dictionary(uniqueKeysWithValues: SavingPace.allCases.map {
                ($0, planner.plan(for: wish, pace: $0))
            })
            PaceSelector(selection: $selectedPace, plans: allPlans)
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    // MARK: – Recommendations

    private var recommendationsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recomendações")
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)

            VStack(spacing: 8) {
                RecommendationRow(icon: "checkmark.circle.fill",
                                  text: "Sua renda suporta este plano",
                                  color: .save)
                if plan.months > 12 {
                    RecommendationRow(icon: "clock.badge.exclamationmark",
                                      text: "Plano longo (mais de 1 ano)",
                                      color: .warn)
                }
                if wish.saved > 0 {
                    RecommendationRow(icon: "arrow.up.right.circle.fill",
                                      text: "Você está no caminho",
                                      color: .needs)
                }
            }
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    // MARK: – Action bar

    private var actionBar: some View {
        VStack(spacing: 10) {
            PrimaryButton(title: "Adicionar valor", tint: .save, label: .white) {
                // DESIGN-DRIFT: "Adicionar valor" sheet not yet spec'd — placeholder
            }
            Button("Editar desejo") { }
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(.ultraThinMaterial)
        .background(Color.bgSurface.opacity(0.8))
    }

    private func monthsLabel(_ months: Int) -> String {
        months == 1 ? "1 mês" : "\(months) meses"
    }

    private func monthYear(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "MMM 'de' yyyy"
        return f.string(from: date).capitalized
    }
}

private struct RecommendationRow: View {
    let icon: String
    let text: String
    let color: Color

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .foregroundStyle(color)
                .font(.system(size: 16))
            Text(text)
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)
            Spacer()
        }
    }
}
