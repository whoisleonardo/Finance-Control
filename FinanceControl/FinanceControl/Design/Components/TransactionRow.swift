import SwiftUI

struct TransactionRow: View {
    let transaction: Transaction
    var category: Category?

    private var bucketColor: Color {
        Color.bucketColor(for: transaction.transactionBucket)
    }

    var body: some View {
        HStack(spacing: 12) {
            CategoryGlyph(
                symbol: category?.sfSymbol ?? "questionmark.circle",
                color: bucketColor
            )

            VStack(alignment: .leading, spacing: 2) {
                Text(transaction.title)
                    .font(.appBody)
                    .foregroundStyle(Color.textPrimary)
                    .lineLimit(1)

                if let idx = transaction.installmentIndex,
                   transaction.installmentPlanID != nil {
                    Text("Parcela \(idx)")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textTertiary)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                let prefix = transaction.transactionKind == .income ? "+" : "-"
                Text("\(prefix) \(Formatters.brl(transaction.amount))")
                    .font(.currency(size: 15))
                    .foregroundStyle(transaction.transactionKind == .income ? Color.save : Color.textPrimary)

                if transaction.transactionBucket != .none {
                    Text(transaction.transactionBucket.label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(bucketColor)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(bucketColor.opacity(0.18))
                        .clipShape(Capsule())
                }
            }
        }
        .padding(.vertical, 4)
    }
}
