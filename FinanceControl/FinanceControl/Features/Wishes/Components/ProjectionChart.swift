import SwiftUI
import Charts

struct ProjectionChart: View {
    let points: [ProjectionPoint]
    let targetValue: Decimal

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Chart {
                ForEach(points) { pt in
                    AreaMark(
                        x: .value("Mês", pt.month),
                        y: .value("Acumulado",
                                  NSDecimalNumber(decimal: pt.accumulated).doubleValue)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [Color.save.opacity(0.35), Color.save.opacity(0.04)],
                            startPoint: .top, endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("Mês", pt.month),
                        y: .value("Acumulado",
                                  NSDecimalNumber(decimal: pt.accumulated).doubleValue)
                    )
                    .foregroundStyle(Color.save)
                    .lineStyle(StrokeStyle(lineWidth: 2))
                }

                RuleMark(y: .value(
                    "Meta",
                    NSDecimalNumber(decimal: targetValue).doubleValue
                ))
                .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 4]))
                .foregroundStyle(Color.save.opacity(0.4))
                .annotation(position: .topTrailing) {
                    Text("Meta")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.save.opacity(0.7))
                }

                if let last = points.last {
                    PointMark(
                        x: .value("Mês", last.month),
                        y: .value("Acumulado",
                                  NSDecimalNumber(decimal: last.accumulated).doubleValue)
                    )
                    .foregroundStyle(Color.save)
                    .symbolSize(CGSize(width: 10, height: 10))
                }
            }
            .chartXAxis {
                AxisMarks(values: .stride(by: .month, count: 3)) { _ in
                    AxisValueLabel(format: .dateTime.month(.abbreviated), centered: true)
                        .foregroundStyle(Color.textTertiary)
                }
            }
            .chartYAxis {
                AxisMarks { _ in
                    AxisGridLine().foregroundStyle(Color.hairline)
                }
            }
            .frame(height: 160)

            Text(voiceOverSummary)
                .font(.system(size: 11))
                .foregroundStyle(Color.textTertiary)
                .accessibilityHidden(false)
        }
    }

    private var voiceOverSummary: String {
        guard let last = points.last else { return "Sem projeção disponível" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "MMMM 'de' yyyy"
        return "Projeção: \(Formatters.brl(last.accumulated)) acumulado em \(f.string(from: last.month))"
    }
}
