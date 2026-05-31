import SwiftUI
import SwiftData
import Charts

struct ReportsView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var allTx: [Transaction]
    @Query private var profiles: [UserProfile]

    private var income: Decimal { profiles.first?.monthlyIncome ?? 0 }

    private func spent(_ b: Budget50_30_20, month: Date = Date()) -> Decimal {
        let (s, e) = BudgetCalculator.monthRange(for: month)
        return allTx.filter { $0.transactionBucket == b && $0.transactionKind == .expense && $0.date >= s && $0.date <= e }
                    .reduce(.zero) { $0 + $1.amount }
    }

    private var score: Int {
        guard income > 0 else { return 0 }
        var t = 0
        for b in [Budget50_30_20.needs, .wants, .save] {
            let lim = income * Decimal(b.percentage)
            let used = spent(b)
            let r = lim > 0 ? Double(truncating: (used / lim) as NSDecimalNumber) : 0
            t += r <= 1.0 ? 33 : r <= 1.2 ? 15 : 0
        }
        return min(100, t)
    }

    private var trend: [(month: Date, total: Decimal)] {
        let cal = Calendar.current; let now = Date()
        return (-5...0).map { offset -> (Date, Decimal) in
            let month = cal.date(byAdding: .month, value: offset, to: now)!
            let (s, e) = BudgetCalculator.monthRange(for: month)
            let total = allTx.filter { $0.transactionKind == .expense && $0.date >= s && $0.date <= e }
                             .reduce(Decimal.zero) { $0 + $1.amount }
            return (month, total)
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Text("Relatórios")
                    .font(.appTitle).foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.top, 20)

                HStack(spacing: 20) {
                    BudgetRing(
                        needsFraction: income > 0 ? Double(truncating: (spent(.needs) / income) as NSDecimalNumber) : 0,
                        wantsFraction: income > 0 ? Double(truncating: (spent(.wants) / income) as NSDecimalNumber) : 0,
                        saveFraction:  income > 0 ? Double(truncating: (spent(.save)  / income) as NSDecimalNumber) : 0,
                        size: 100
                    )

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Score financeiro")
                            .font(.appFootnote).foregroundStyle(Color.textSecondary)
                        Text("\(score)")
                            .font(.currency(size: 40))
                            .foregroundStyle(score >= 70 ? Color.save : score >= 40 ? Color.warn : Color.danger)
                        Text(score >= 70 ? "Ótimo" : score >= 40 ? "Atenção" : "Revisar gastos")
                            .font(.appFootnote).foregroundStyle(Color.textTertiary)
                    }
                    Spacer()
                }
                .padding(20)
                .background(Color.bgSurface)
                .clipShape(RoundedRectangle(cornerRadius: .r16))
                .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Gastos — últimos 6 meses")
                        .font(.appFootnote).foregroundStyle(Color.textSecondary)

                    Chart(trend, id: \.month) { p in
                        AreaMark(
                            x: .value("Mês", p.month, unit: .month),
                            y: .value("Total", Double(truncating: p.total as NSDecimalNumber))
                        )
                        .foregroundStyle(LinearGradient(colors: [Color.needs.opacity(0.3), .clear],
                                                        startPoint: .top, endPoint: .bottom))

                        LineMark(
                            x: .value("Mês", p.month, unit: .month),
                            y: .value("Total", Double(truncating: p.total as NSDecimalNumber))
                        )
                        .foregroundStyle(Color.needs)
                        .lineStyle(StrokeStyle(lineWidth: 2))
                    }
                    .chartXAxis {
                        AxisMarks(values: .stride(by: .month)) { _ in
                            AxisValueLabel(format: .dateTime.month(.abbreviated))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                    .chartYAxis { AxisMarks { _ in AxisGridLine().foregroundStyle(Color.hairline) } }
                    .frame(height: 160)
                }
                .padding(16)
                .background(Color.bgSurface)
                .clipShape(RoundedRectangle(cornerRadius: .r16))
                .padding(.horizontal, 20)

                VStack(spacing: 0) {
                    ForEach([Budget50_30_20.needs, .wants, .save], id: \.self) { b in
                        let s = spent(b)
                        let lim = income * Decimal(b.percentage)
                        HStack {
                            Circle().fill(Color.bucketColor(for: b)).frame(width: 8, height: 8)
                            Text(b.label).font(.appBody).foregroundStyle(Color.textPrimary)
                            Spacer()
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(Formatters.brl(s)).font(.currency(size: 15)).foregroundStyle(Color.textPrimary)
                                Text("de \(Formatters.brl(lim))").font(.appFootnote).foregroundStyle(Color.textTertiary)
                            }
                        }
                        .padding(.horizontal, 16).padding(.vertical, 12)
                        if b != .save { Divider().background(Color.separator) }
                    }
                }
                .background(Color.bgSurface)
                .clipShape(RoundedRectangle(cornerRadius: .r16))
                .padding(.horizontal, 20)
                .padding(.bottom, 120)
            }
        }
        .background(Color.bgBase.ignoresSafeArea())
    }
}
