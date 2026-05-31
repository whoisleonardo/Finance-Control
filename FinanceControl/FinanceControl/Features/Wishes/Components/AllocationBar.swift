import SwiftUI

struct AllocationSlice: Identifiable {
    let id: UUID
    let color: Color
    let fraction: Double   // fraction of total saveBucket (0.0 – 1.0)
}

struct AllocationBar: View {
    let slices: [AllocationSlice]
    @State private var animated = false

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.bgRaised)
                HStack(spacing: 2) {
                    ForEach(slices) { slice in
                        RoundedRectangle(cornerRadius: 2)
                            .fill(slice.color)
                            .frame(width: max(0, geo.size.width * (animated ? min(1, slice.fraction) : 0)))
                    }
                }
            }
        }
        .frame(height: 8)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) { animated = true }
        }
    }
}
