import SwiftUI

struct StackBar: View {
    let needsFraction: Double
    let wantsFraction: Double
    let saveFraction: Double

    @State private var animated = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.bgRaised)

                HStack(spacing: 2) {
                    segment(color: .needs,
                            width: geo.size.width * (animated ? needsFraction : 0))
                    segment(color: .wants,
                            width: geo.size.width * (animated ? wantsFraction : 0))
                    segment(color: .save,
                            width: geo.size.width * (animated ? saveFraction : 0))
                }
            }
        }
        .frame(height: 4)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { animated = true }
        }
    }

    private func segment(color: Color, width: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(color)
            .frame(width: max(0, width), height: 4)
    }
}
