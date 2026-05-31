import SwiftUI

struct CategoryGlyph: View {
    let symbol: String
    let color: Color
    var size: CGFloat = 36

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: size * 0.28)
                .fill(color.opacity(0.18))
                .frame(width: size, height: size)
            Image(systemName: symbol)
                .font(.system(size: size * 0.45, weight: .semibold))
                .foregroundStyle(color)
        }
        .frame(minWidth: 44, minHeight: 44)
    }
}
