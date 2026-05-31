import SwiftUI
import SwiftData

@Observable
final class AddTransactionViewModel {
    var display = "0"
    var kind: TransactionKind = .expense
    var selectedBucket: Budget50_30_20 = .needs
    var title = ""
    var date = Date()
    var note = ""
    var installmentCount = 1
    var showInstallmentPicker = false

    var amount: Decimal {
        Decimal(string: display.replacingOccurrences(of: ",", with: ".")) ?? 0
    }
}

struct AddTransactionSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var accounts: [Account]
    @Query private var categories: [Category]
    @EnvironmentObject private var pendingStore: PendingChangesStore
    @EnvironmentObject private var syncCoordinator: SyncCoordinator

    @State private var vm = AddTransactionViewModel()

    private var defaultAccount: Account? { accounts.first(where: \.isDefault) ?? accounts.first }
    private var defaultCategory: Category? { categories.first }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgBase.ignoresSafeArea()

                VStack(spacing: 0) {
                    VStack(spacing: 8) {
                        SegmentedPicker(selection: $vm.kind)
                            .padding(.horizontal, 20)
                            .padding(.top, 20)

                        Text(Formatters.brl(vm.amount))
                            .font(.currency(size: 40))
                            .foregroundStyle(Color.textPrimary)
                            .padding(.top, 8)

                        if vm.kind == .expense {
                            HStack(spacing: 8) {
                                ForEach([Budget50_30_20.needs, .wants, .save], id: \.self) { b in
                                    BucketPill(bucket: b, isSelected: vm.selectedBucket == b) {
                                        vm.selectedBucket = b
                                    }
                                }
                            }
                        }
                    }
                    .padding(.bottom, 16)

                    TextField("Descrição", text: $vm.title)
                        .font(.appBody)
                        .foregroundStyle(Color.textPrimary)
                        .padding(14)
                        .background(Color.bgElevated)
                        .clipShape(RoundedRectangle(cornerRadius: .r12))
                        .padding(.horizontal, 20)
                        .padding(.bottom, 12)

                    HStack {
                        Button {
                            vm.showInstallmentPicker.toggle()
                        } label: {
                            Label(vm.installmentCount == 1 ? "À vista" : "\(vm.installmentCount)x",
                                  systemImage: "creditcard")
                                .font(.appFootnote)
                                .foregroundStyle(Color.textSecondary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                                .background(Color.bgElevated)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)

                        DatePicker("", selection: $vm.date, displayedComponents: .date)
                            .datePickerStyle(.compact)
                            .labelsHidden()

                        Spacer()
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)

                    if vm.showInstallmentPicker {
                        Stepper("Parcelas: \(vm.installmentCount)", value: $vm.installmentCount, in: 1...60)
                            .font(.appBody)
                            .foregroundStyle(Color.textPrimary)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 8)
                    }

                    Spacer()

                    CustomKeypad(display: $vm.display)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)

                    PrimaryButton(title: "Salvar") { save() }
                        .padding(.horizontal, 20)
                        .padding(.bottom, 32)
                }
            }
            .navigationTitle("Nova transação")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Color.textSecondary)
                }
            }
        }
    }

    private func save() {
        guard vm.amount > 0,
              let account = defaultAccount,
              let category = defaultCategory else { return }

        if vm.kind == .expense && vm.installmentCount > 1 {
            try? TransactionRepository.createInstallmentPlan(
                title: vm.title.isEmpty ? "Compra parcelada" : vm.title,
                total: vm.amount, count: vm.installmentCount,
                bucket: vm.selectedBucket, categoryID: category.id,
                accountID: account.id, startDate: vm.date, context: context
            )
        } else {
            let tx = Transaction(
                title: vm.title.isEmpty ? "Sem título" : vm.title,
                amount: vm.amount, kind: vm.kind,
                bucket: vm.kind == .expense ? vm.selectedBucket : .none,
                categoryID: category.id, accountID: account.id,
                date: vm.date
            )
            try? TransactionRepository.insert(tx, context: context)
            syncCoordinator.registerChange(id: tx.id, context: context)
        }

        Haptics.medium()
        dismiss()
    }
}

private struct BucketPill: View {
    let bucket: Budget50_30_20
    let isSelected: Bool
    let action: () -> Void

    private var color: Color { Color.bucketColor(for: bucket) }

    var body: some View {
        Button(action: { Haptics.light(); action() }) {
            Text(bucket.label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(isSelected ? color : Color.textTertiary)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? color.opacity(0.18) : Color.bgElevated)
                .clipShape(Capsule())
                .overlay(Capsule().stroke(isSelected ? color.opacity(0.4) : Color.clear, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }
}
