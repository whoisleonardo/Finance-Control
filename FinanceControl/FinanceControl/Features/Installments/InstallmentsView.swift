import SwiftUI
import SwiftData
import Charts

struct InstallmentsView: View {
    @Query private var plans: [InstallmentPlan]
    @Query private var transactions: [Transaction]
    @Query private var categories: [Category]
    @Environment(\.modelContext) private var context

    private func siblings(of plan: InstallmentPlan) -> [Transaction] {
        transactions.filter { $0.installmentPlanID == plan.id }
                    .sorted { ($0.installmentIndex ?? 0) < ($1.installmentIndex ?? 0) }
    }

    private var forecast: [(month: Date, total: Decimal)] {
        let cal = Calendar.current; let now = Date()
        return (0..<12).map { offset -> (Date, Decimal) in
            let month = cal.date(byAdding: .month, value: offset, to: now)!
            let (s, e) = BudgetCalculator.monthRange(for: month)
            let total = transactions
                .filter { $0.installmentPlanID != nil && $0.date >= s && $0.date <= e }
                .reduce(Decimal.zero) { $0 + $1.amount }
            return (month, total)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Text("Parcelas")
                    .font(.appTitle)
                    .foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 20)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Impacto nos próximos 12 meses")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)

                    Chart(forecast, id: \.month) { point in
                        BarMark(
                            x: .value("Mês", point.month, unit: .month),
                            y: .value("Total", Double(truncating: point.total as NSDecimalNumber))
                        )
                        .foregroundStyle(
                            Calendar.current.isDate(point.month, equalTo: Date(), toGranularity: .month)
                            ? Color.wants : Color.wants.opacity(0.35)
                        )
                        .cornerRadius(4)
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated), centered: true)
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                    .chartYAxis { AxisMarks { _ in AxisGridLine().foregroundStyle(Color.hairline) } }
                    .frame(height: 140)
                    .animation(.easeOut(duration: 0.6), value: forecast.count)
                }
                .padding(16)
                .background(Color.bgSurface)
                .clipShape(RoundedRectangle(cornerRadius: .r16))
                .padding(.horizontal, 20)

                ForEach(plans) { plan in
                    InstallmentPlanCard(plan: plan,
                                        siblings: siblings(of: plan),
                                        category: categories.first { $0.id == plan.categoryID })
                        .padding(.horizontal, 20)
                }

                Color.clear.frame(height: 100)
            }
        }
        .background(Color.bgBase.ignoresSafeArea())
    }
}

private struct InstallmentPlanCard: View {
    let plan: InstallmentPlan
    let siblings: [Transaction]
    let category: Category?

    private var paid: Int { siblings.filter(\.isPaid).count }
    private var color: Color { Color.bucketColor(for: category?.bucket ?? .wants) }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                CategoryGlyph(symbol: category?.sfSymbol ?? "creditcard.fill", color: color)
                VStack(alignment: .leading, spacing: 2) {
                    Text(plan.title)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                    Text("\(paid) de \(plan.totalInstallments) pagas · \(Formatters.brl(plan.monthlyAmount))/mês")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer()
                Text(Formatters.brl(plan.totalAmount))
                    .font(.currency(size: 15))
                    .foregroundStyle(Color.textPrimary)
            }

            let total = plan.totalInstallments
            LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 3), count: min(total, 12)), spacing: 3) {
                ForEach(1...max(1, total), id: \.self) { i in
                    Capsule()
                        .fill(i <= paid ? color : Color.bgRaised)
                        .frame(height: 5)
                }
            }
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
        .overlay(RoundedRectangle(cornerRadius: .r16).stroke(Color.hairline, lineWidth: 1))
    }
}
