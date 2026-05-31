import SwiftUI

struct BucketCard: View {
    let bucket: Budget50_30_20
    let spent: Decimal
    let limit: Decimal

    private var color: Color {
        Color.bucketColor(for: bucket)
    }

    private var fraction: Double {
        guard limit > 0 else { return 0 }
        return min(1.0, Double(truncating: (spent / limit) as NSDecimalNumber))
    }

    private var isOver: Bool { spent > limit }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 4) {
                Circle().fill(color).frame(width: 7, height: 7)
                Text(bucket.label)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                    .lineLimit(1)
            }

            Text(Formatters.brl(limit - spent))
                .font(.currency(size: 16))
                .foregroundStyle(isOver ? Color.danger : Color.textPrimary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(color.opacity(0.18))
                    Capsule()
                        .fill(isOver ? Color.danger : color)
                        .frame(width: geo.size.width * fraction)
                }
            }
            .frame(height: 3)

            Text("\(Int(bucket.percentage * 100))% da renda")
                .font(.system(size: 10))
                .foregroundStyle(Color.textTertiary)
        }
        .padding(14)
        .background(Color.bgElevated)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
        .overlay(RoundedRectangle(cornerRadius: .r16).stroke(Color.hairline, lineWidth: 1))
    }
}
