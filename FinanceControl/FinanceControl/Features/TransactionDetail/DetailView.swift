import SwiftUI
import SwiftData

struct DetailView: View {
    let transaction: Transaction
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var categories: [Category]

    private var category: Category? {
        categories.first { $0.id == transaction.categoryID }
    }

    private var bucketColor: Color {
        Color.bucketColor(for: transaction.transactionBucket)
    }

    private var siblings: [Transaction] {
        guard let planID = transaction.installmentPlanID else { return [] }
        return (try? TransactionRepository.fetchInstallmentSiblings(planID: planID, context: context)) ?? []
    }

    var body: some View {
        ZStack {
            Color.bgBase.ignoresSafeArea()

            ScrollView {
                VStack(spacing: 24) {
                    VStack(spacing: 12) {
                        CategoryGlyph(symbol: category?.sfSymbol ?? "questionmark.circle",
                                      color: bucketColor, size: 72)
                        Text(Formatters.brl(transaction.amount))
                            .font(.currency(size: 36))
                            .foregroundStyle(Color.textPrimary)
                        Text(transaction.title)
                            .font(.appTitle)
                            .foregroundStyle(Color.textSecondary)
                    }
                    .padding(.top, 32)

                    VStack(spacing: 0) {
                        metaRow("Categoria", value: category?.name ?? "—")
                        Divider().background(Color.separator)
                        metaRow("Tipo", value: transaction.transactionKind.label)
                        Divider().background(Color.separator)
                        metaRow("Bucket", value: transaction.transactionBucket.label)
                        Divider().background(Color.separator)
                        metaRow("Data", value: transaction.date.formatted(.dateTime.day().month().year()))
                        if let note = transaction.note, !note.isEmpty {
                            Divider().background(Color.separator)
                            metaRow("Nota", value: note)
                        }
                    }
                    .background(Color.bgSurface)
                    .clipShape(RoundedRectangle(cornerRadius: .r16))
                    .padding(.horizontal, 20)

                    if !siblings.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Parcelas")
                                .font(.appFootnote)
                                .foregroundStyle(Color.textSecondary)

                            let total = siblings.count
                            let paid  = siblings.filter(\.isPaid).count
                            LazyVGrid(columns: Array(repeating: .init(.flexible(), spacing: 4), count: 12), spacing: 4) {
                                ForEach(1...total, id: \.self) { i in
                                    Capsule()
                                        .fill(i <= paid ? bucketColor : Color.bgRaised)
                                        .frame(height: 6)
                                }
                            }

                            Text("\(paid) de \(total) pagas")
                                .font(.appFootnote)
                                .foregroundStyle(Color.textTertiary)
                        }
                        .padding(16)
                        .background(Color.bgSurface)
                        .clipShape(RoundedRectangle(cornerRadius: .r16))
                        .padding(.horizontal, 20)
                    }

                    Button(role: .destructive) {
                        try? TransactionRepository.delete(transaction, context: context)
                        dismiss()
                    } label: {
                        Label("Excluir transação", systemImage: "trash")
                            .font(.appFootnote)
                            .foregroundStyle(Color.danger)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color.dangerSoft)
                            .clipShape(RoundedRectangle(cornerRadius: .r12))
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private func metaRow(_ label: String, value: String) -> some View {
        HStack {
            Text(label).font(.appFootnote).foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value).font(.appBody).foregroundStyle(Color.textPrimary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }
}
