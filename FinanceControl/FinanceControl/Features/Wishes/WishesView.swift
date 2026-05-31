import SwiftUI
import SwiftData

struct WishesView: View {
    @Query private var wishes: [Wish]
    @Query private var profiles: [UserProfile]
    @Query private var categories: [Category]
    @EnvironmentObject private var pendingStore: PendingChangesStore

    @State private var showAdd = false

    private var profile: UserProfile? { profiles.first }

    private var planner: WishPlanner {
        WishPlanner(
            monthlyIncome: profile?.monthlyIncome ?? 0,
            savePct: profile?.savePct ?? 0.20
        )
    }

    private var totalSaved: Decimal { wishes.reduce(.zero) { $0 + $1.saved } }
    private var totalValue: Decimal { wishes.reduce(.zero) { $0 + $1.value } }
    private var overallPct: Int {
        guard totalValue > 0 else { return 0 }
        return Int((NSDecimalNumber(decimal: totalSaved / totalValue).doubleValue * 100).rounded())
    }

    private func category(for id: UUID) -> Category? {
        categories.first { $0.id == id }
    }

    private func allocationSlices() -> [AllocationSlice] {
        let bucket = planner.saveBucket
        guard bucket > 0 else { return [] }
        return wishes.map { wish in
            let monthly = planner.plan(for: wish).monthly
            let fraction = NSDecimalNumber(decimal: monthly / bucket).doubleValue
            let cat = category(for: wish.categoryID)
            return AllocationSlice(
                id: wish.id,
                color: Color(hex: cat?.colorHex ?? "#5BB88A"),
                fraction: fraction
            )
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                header
                heroCard
                    .padding(.horizontal, 20)
                wishList
                addButton
                    .padding(.horizontal, 20)
                Color.clear.frame(height: 100)
            }
            .padding(.top, 20)
        }
        .background(Color.bgBase.ignoresSafeArea())
        .sheet(isPresented: $showAdd) {
            AddWishSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
        .navigationBarHidden(true)
    }

    // MARK: – Header

    private var header: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Desejos")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textTertiary)
                Text("Sonhos com plano")
                    .font(.appTitle)
                    .foregroundStyle(Color.textPrimary)
                Text("\(wishes.count) \(wishes.count == 1 ? "desejo" : "desejos") · poupança disponível \(Formatters.brl(planner.saveBucket))/mês")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textSecondary)
            }
            Spacer()
            Button { Haptics.light(); showAdd = true } label: {
                Image(systemName: "plus")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color.white)
                    .frame(width: 36, height: 36)
                    .background(Color.save)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
    }

    // MARK: – Hero card

    private var heroCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Total guardado")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                    Text(Formatters.brl(totalSaved))
                        .font(.currency(size: 36))
                        .foregroundStyle(Color.save)
                        .minimumScaleFactor(0.8)
                        .accessibilityValue(Formatters.brl(totalSaved))
                    Text("de \(Formatters.brl(totalValue))")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.textSecondary)
                }
                Spacer()
                Text("\(overallPct)%")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.save)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(Color.saveSoft)
                    .clipShape(Capsule())
            }

            AllocationBar(slices: allocationSlices())

            if planner.isOvercommitted(wishes) {
                Label(
                    "Compromissos mensais excedem o balde de poupança",
                    systemImage: "bell.badge"
                )
                .font(.appFootnote)
                .foregroundStyle(Color.warn)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Color.warnSoft)
                .clipShape(RoundedRectangle(cornerRadius: .r8))
            }
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.save.opacity(0.18), Color.bgSurface],
                startPoint: .top, endPoint: .bottom
            )
        )
        .clipShape(RoundedRectangle(cornerRadius: .r22))
        .overlay(RoundedRectangle(cornerRadius: .r22).stroke(Color.hairline, lineWidth: 1))
    }

    // MARK: – Wish list

    @ViewBuilder
    private var wishList: some View {
        if !wishes.isEmpty {
            VStack(alignment: .leading, spacing: 10) {
                Text("Seus desejos")
                    .font(.appTitle)
                    .foregroundStyle(Color.textPrimary)
                    .padding(.horizontal, 20)

                ForEach(wishes) { wish in
                    NavigationLink {
                        WishDetailView(wish: wish, planner: planner)
                    } label: {
                        WishCard(
                            wish: wish,
                            category: category(for: wish.categoryID),
                            plan: planner.plan(for: wish)
                        )
                        .padding(.horizontal, 20)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: – Dashed add button

    private var addButton: some View {
        Button { Haptics.light(); showAdd = true } label: {
            HStack(spacing: 6) {
                Image(systemName: "plus")
                Text("Adicionar novo desejo")
            }
            .font(.appFootnote)
            .foregroundStyle(Color.textSecondary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.bgSurface)
            .clipShape(RoundedRectangle(cornerRadius: .r16))
            .overlay(
                RoundedRectangle(cornerRadius: .r16)
                    .strokeBorder(
                        Color.separator,
                        style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
