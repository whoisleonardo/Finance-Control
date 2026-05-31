import SwiftUI

struct BalanceCard: View {
    let balance: Decimal
    let needsSpent: Decimal
    let wantsSpent: Decimal
    let saveSpent: Decimal
    let income: Decimal

    private func fraction(_ spent: Decimal) -> Double {
        guard income > 0 else { return 0 }
        return Double(truncating: (spent / income) as NSDecimalNumber)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Saldo disponível")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textSecondary)
                Text(Formatters.brl(balance))
                    .font(.currency(size: 32))
                    .foregroundStyle(balance >= 0 ? Color.textPrimary : Color.danger)
            }

            StackBar(
                needsFraction: fraction(needsSpent),
                wantsFraction: fraction(wantsSpent),
                saveFraction:  fraction(saveSpent)
            )
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color(hex: "#1a1a22"), Color(hex: "#131318")],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: .r22))
        .overlay(RoundedRectangle(cornerRadius: .r22).stroke(Color.hairline, lineWidth: 1))
    }
}
