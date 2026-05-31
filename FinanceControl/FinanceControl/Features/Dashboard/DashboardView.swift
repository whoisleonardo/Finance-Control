import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @Query(sort: \Transaction.date, order: .reverse) private var allTx: [Transaction]
    @Query private var profiles: [UserProfile]
    @Query private var categories: [Category]
    @Query private var wishes: [Wish]
    @Environment(\.activeTabBinding) private var activeTabBinding
    @EnvironmentObject private var pendingStore: PendingChangesStore

    private var profile: UserProfile? { profiles.first }
    private var income: Decimal { profile?.monthlyIncome ?? 0 }

    private var thisMonth: [Transaction] {
        let (s, e) = BudgetCalculator.monthRange(for: Date())
        return allTx.filter { $0.date >= s && $0.date <= e }
    }

    private var needsSpent: Decimal { spent(.needs) }
    private var wantsSpent: Decimal { spent(.wants) }
    private var saveSpent:  Decimal { spent(.save) }
    private var balance:    Decimal { income - needsSpent - wantsSpent - saveSpent }

    private func spent(_ b: Budget50_30_20) -> Decimal {
        thisMonth.filter { $0.transactionBucket == b && $0.transactionKind == .expense }
                 .reduce(.zero) { $0 + $1.amount }
    }

    private func category(for id: UUID) -> Category? {
        categories.first { $0.id == id }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Olá, \(profile?.userName ?? "Rafael")")
                            .font(.appTitle)
                            .foregroundStyle(Color.textPrimary)

                        if pendingStore.pendingCount > 0 {
                            Label("\(pendingStore.pendingCount) pendentes",
                                  systemImage: "arrow.triangle.2.circlepath")
                                .font(.appFootnote)
                                .foregroundStyle(Color.warn)
                                .padding(.horizontal, 8).padding(.vertical, 3)
                                .background(Color.warnSoft)
                                .clipShape(Capsule())
                        } else {
                            Text("Sincronizado")
                                .font(.appFootnote)
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)

                BalanceCard(balance: balance, needsSpent: needsSpent,
                            wantsSpent: wantsSpent, saveSpent: saveSpent, income: income)
                    .padding(.horizontal, 20)

                HStack(spacing: 10) {
                    BucketCard(bucket: .needs, spent: needsSpent, limit: income * Decimal(0.5))
                    BucketCard(bucket: .wants, spent: wantsSpent, limit: income * Decimal(0.3))
                    BucketCard(bucket: .save,  spent: saveSpent,  limit: income * Decimal(0.2))
                }
                .padding(.horizontal, 20)

                if !wishes.isEmpty {
                    WishesPreviewCard(
                        wishes: wishes,
                        categories: categories,
                        planner: WishPlanner(monthlyIncome: income, savePct: profile?.savePct ?? 0.20)
                    )
                    .padding(.horizontal, 20)
                    .onTapGesture {
                        Haptics.light()
                        activeTabBinding.wrappedValue = .wishes
                    }
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Recentes")
                        .font(.appTitle)
                        .foregroundStyle(Color.textPrimary)
                        .padding(.horizontal, 20)

                    ForEach(groupedRecent, id: \.label) { group in
                        VStack(alignment: .leading, spacing: 0) {
                            Text(group.label)
                                .font(.appFootnote)
                                .foregroundStyle(Color.textTertiary)
                                .padding(.horizontal, 20)
                                .padding(.bottom, 8)

                            VStack(spacing: 0) {
                                ForEach(group.items) { tx in
                                    TransactionRow(transaction: tx,
                                                   category: category(for: tx.categoryID))
                                        .padding(.horizontal, 16)
                                        .padding(.vertical, 10)
                                    if tx.id != group.items.last?.id {
                                        Divider().background(Color.separator).padding(.leading, 60)
                                    }
                                }
                            }
                            .background(Color.bgSurface)
                            .clipShape(RoundedRectangle(cornerRadius: .r16))
                            .padding(.horizontal, 20)
                        }
                    }
                }
            }
            .padding(.top, 20)
            .padding(.bottom, 120)
        }
        .background(Color.bgBase.ignoresSafeArea())
    }

    private var groupedRecent: [(label: String, items: [Transaction])] {
        let recent = Array(thisMonth.sorted { $0.date > $1.date }.prefix(15))
        let cal = Calendar.current
        let today = cal.startOfDay(for: Date())
        let yesterday = cal.date(byAdding: .day, value: -1, to: today)!
        let fmt: DateFormatter = {
            let f = DateFormatter()
            f.locale = Locale(identifier: "pt_BR")
            f.dateFormat = "d 'de' MMMM"
            return f
        }()

        var groups: [(label: String, items: [Transaction])] = []
        var seen: Set<String> = []

        for tx in recent {
            let txDay = cal.startOfDay(for: tx.date)
            let label: String
            if txDay == today          { label = "Hoje" }
            else if txDay == yesterday { label = "Ontem" }
            else                       { label = fmt.string(from: tx.date) }

            if !seen.contains(label) { seen.insert(label); groups.append((label, [])) }
            if let i = groups.firstIndex(where: { $0.label == label }) {
                groups[i].items.append(tx)
            }
        }
        return groups
    }
}

private struct WishesPreviewCard: View {
    let wishes: [Wish]
    let categories: [Category]
    let planner: WishPlanner

    private var totalSaved: Decimal { wishes.reduce(.zero) { $0 + $1.saved } }
    private var totalValue: Decimal { wishes.reduce(.zero) { $0 + $1.value } }

    private func cat(for id: UUID) -> Category? { categories.first { $0.id == id } }

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: "star.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color.save)
                    .frame(width: 42, height: 42)
                    .background(Color.saveSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 12))

                VStack(alignment: .leading, spacing: 2) {
                    Text("Seus desejos")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                    Text(Formatters.brl(totalSaved))
                        .font(.currency(size: 20))
                        .foregroundStyle(Color.save)
                        .minimumScaleFactor(0.8)
                    Text("de \(Formatters.brl(totalValue)) · \(wishes.count) sonho\(wishes.count == 1 ? "" : "s") em andamento")
                        .font(.system(size: 11))
                        .foregroundStyle(Color.textTertiary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)
            }

            // First 3 wish chips
            HStack(spacing: 8) {
                ForEach(wishes.prefix(3)) { wish in
                    let c = cat(for: wish.categoryID)
                    let color = Color(hex: c?.colorHex ?? "#5BB88A")
                    let pct: Double = wish.value > 0
                        ? NSDecimalNumber(decimal: wish.saved / wish.value).doubleValue
                        : 0

                    VStack(alignment: .leading, spacing: 4) {
                        HStack(spacing: 5) {
                            CategoryGlyph(symbol: c?.sfSymbol ?? "star.fill",
                                          color: color, size: 22)
                            Text(wish.title)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundStyle(Color.textPrimary)
                                .lineLimit(1)
                        }
                        GeometryReader { geo in
                            ZStack(alignment: .leading) {
                                Capsule().fill(Color.bgRaised)
                                Capsule()
                                    .fill(color)
                                    .frame(width: geo.size.width * pct)
                            }
                        }
                        .frame(height: 3)
                        Text("\(Int((pct * 100).rounded()))%")
                            .font(.system(size: 10))
                            .foregroundStyle(color)
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
        .overlay(RoundedRectangle(cornerRadius: .r16).stroke(Color.hairline, lineWidth: 1))
    }
}
