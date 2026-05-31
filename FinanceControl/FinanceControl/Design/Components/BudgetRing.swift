import SwiftUI
import Charts

struct BudgetRing: View {
    let needsFraction: Double
    let wantsFraction: Double
    let saveFraction: Double
    var size: CGFloat = 80

    private struct Slice: Identifiable {
        let id = UUID()
        let label: String
        let value: Double
        let color: Color
    }

    private var slices: [Slice] {
        let used = needsFraction + wantsFraction + saveFraction
        return [
            Slice(label: "Necessidades", value: needsFraction,  color: .needs),
            Slice(label: "Desejos",      value: wantsFraction,  color: .wants),
            Slice(label: "Poupança",     value: saveFraction,   color: .save),
            Slice(label: "Livre",        value: max(0, 1 - used), color: .bgRaised)
        ]
    }

    var body: some View {
        Chart(slices) { s in
            SectorMark(
                angle: .value(s.label, s.value),
                innerRadius: .ratio(0.6),
                angularInset: 1.5
            )
            .foregroundStyle(s.color)
        }
        .frame(width: size, height: size)
        .animation(.easeOut(duration: 0.6), value: needsFraction)
    }
}
