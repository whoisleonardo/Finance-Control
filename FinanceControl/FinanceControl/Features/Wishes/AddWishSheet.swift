import SwiftUI
import SwiftData

struct AddWishSheet: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var categories: [Category]
    @Query private var profiles: [UserProfile]
    @EnvironmentObject private var pendingStore: PendingChangesStore
    @EnvironmentObject private var syncCoordinator: SyncCoordinator

    @State private var step = 0
    @State private var title = ""
    @State private var selectedCategoryID: UUID? = nil
    @State private var display = "0"
    @State private var pace: SavingPace = .balanced

    private var amount: Decimal {
        Decimal(string: display.replacingOccurrences(of: ",", with: ".")) ?? 0
    }
    private var profile: UserProfile? { profiles.first }
    private var planner: WishPlanner {
        WishPlanner(monthlyIncome: profile?.monthlyIncome ?? 0,
                    savePct: profile?.savePct ?? 0.20)
    }

    private var wishCategories: [Category] {
        let priority = ["Tecnologia", "Lazer", "Transporte",
                        "Alimentação", "Saúde", "Moradia"]
        let sorted = priority.compactMap { n in categories.first { $0.name == n } }
        let rest    = categories.filter { !priority.contains($0.name) }
        return Array((sorted + rest).prefix(6))
    }

    private var canAdvance: Bool {
        switch step {
        case 0: return !title.isEmpty && selectedCategoryID != nil
        case 1: return amount > 0
        default: return true
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                Color.bgBase.ignoresSafeArea()

                VStack(spacing: 0) {
                    progressStrip
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                        .padding(.bottom, 24)

                    stepContent
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }

                VStack(spacing: 0) {
                    Spacer()
                    PrimaryButton(
                        title: step == 2 ? "Criar plano" : "Continuar",
                        tint: .save,
                        label: .white,
                        action: advance
                    )
                    .disabled(!canAdvance)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 32)
                }
            }
            .navigationTitle("Novo desejo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                        .foregroundStyle(Color.textSecondary)
                }
                ToolbarItem(placement: .primaryAction) {
                    Text("\(step + 1)/3")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
    }

    // MARK: – Progress strip

    private var progressStrip: some View {
        HStack(spacing: 4) {
            ForEach(0..<3, id: \.self) { i in
                Capsule()
                    .fill(i <= step ? Color.save : Color.bgRaised)
                    .frame(height: 4)
                    .animation(.easeOut(duration: 0.25), value: step)
            }
        }
    }

    // MARK: – Step routing

    @ViewBuilder
    private var stepContent: some View {
        switch step {
        case 0: step0
        case 1: step1
        case 2: step2
        default: EmptyView()
        }
    }

    // MARK: – Step 0: Title + Category

    private var step0: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("Nome do desejo")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 20)

                TextField("Ex: iPhone 17 Pro, Viagem para o Japão…", text: $title)
                    .font(.appBody)
                    .foregroundStyle(Color.textPrimary)
                    .padding(14)
                    .background(Color.bgElevated)
                    .clipShape(RoundedRectangle(cornerRadius: .r12))
                    .padding(.horizontal, 20)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Categoria")
                    .font(.appFootnote)
                    .foregroundStyle(Color.textSecondary)
                    .padding(.horizontal, 20)

                LazyVGrid(
                    columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())],
                    spacing: 10
                ) {
                    ForEach(wishCategories) { cat in
                        CategoryPickerCell(
                            category: cat,
                            isSelected: selectedCategoryID == cat.id
                        ) { selectedCategoryID = cat.id }
                    }
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: – Step 1: Value entry

    private var step1: some View {
        VStack(spacing: 20) {
            Text(Formatters.brl(amount))
                .font(.system(size: 56, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(Color.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
                .padding(.horizontal, 20)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([500, 1000, 2500, 5000, 10000], id: \.self) { preset in
                        Button {
                            Haptics.light()
                            display = String(preset)
                        } label: {
                            Text(Formatters.brl(Decimal(preset)))
                                .font(.system(size: 13, weight: .medium))
                                .foregroundStyle(Color.textSecondary)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                                .background(Color.bgElevated)
                                .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }

            CustomKeypad(display: $display)
                .padding(.horizontal, 20)
        }
    }

    // MARK: – Step 2: Plan preview

    private var step2: some View {
        let w = Wish(title: title, value: amount, saved: 0,
                     categoryID: selectedCategoryID ?? UUID(), pace: pace)
        let plan = planner.plan(for: w)
        let allPlans = Dictionary(uniqueKeysWithValues: SavingPace.allCases.map {
            ($0, planner.plan(for: w, pace: $0))
        })

        return ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Você conquista em \(monthsLabel(plan.months))")
                        .font(.appTitle)
                        .foregroundStyle(Color.textPrimary)
                        .multilineTextAlignment(.center)
                    Text("Pronto em \(monthYear(plan.finishDate)) com \(Formatters.brl(plan.monthly))/mês")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(
                    LinearGradient(
                        colors: [Color.save.opacity(0.18), Color.bgSurface],
                        startPoint: .top, endPoint: .bottom
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: .r16))
                .padding(.horizontal, 20)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Ritmo de poupança")
                        .font(.appFootnote)
                        .foregroundStyle(Color.textSecondary)
                    PaceSelector(selection: $pace, plans: allPlans)
                }
                .padding(.horizontal, 20)

                impactCard(plan: plan)
                    .padding(.horizontal, 20)

                Color.clear.frame(height: 100)
            }
        }
    }

    private func impactCard(plan: WishPlan) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Impacto na sua poupança")
                .font(.appFootnote)
                .foregroundStyle(Color.textSecondary)

            let bucket = planner.saveBucket
            let used = bucket > 0
                ? NSDecimalNumber(decimal: plan.monthly / bucket).doubleValue
                : 0.0

            GeometryReader { geo in
                HStack(spacing: 2) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.save)
                        .frame(width: geo.size.width * min(1, used))
                    RoundedRectangle(cornerRadius: 2)
                        .fill(Color.bgRaised)
                }
            }
            .frame(height: 8)

            HStack {
                HStack(spacing: 4) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 11))
                    Text(Formatters.brl(plan.monthly))
                }
                .foregroundStyle(Color.save)
                .font(.appFootnote)
                Spacer()
                Text(Formatters.brl(bucket))
                    .font(.appFootnote)
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(16)
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    // MARK: – Actions

    private func advance() {
        if step < 2 {
            withAnimation(.easeOut(duration: 0.25)) { step += 1 }
        } else {
            save()
        }
    }

    private func save() {
        guard !title.isEmpty, amount > 0, let catID = selectedCategoryID else { return }
        let wish = Wish(title: title, value: amount, saved: 0, categoryID: catID, pace: pace)
        context.insert(wish)
        try? context.save()
        syncCoordinator.registerChange(id: wish.id, context: context)
        Haptics.success()
        dismiss()
    }

    private func monthsLabel(_ months: Int) -> String {
        months == 1 ? "1 mês" : "\(months) meses"
    }

    private func monthYear(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "pt_BR")
        f.dateFormat = "MMMM 'de' yyyy"
        return f.string(from: date)
    }
}

// MARK: – Category picker cell

private struct CategoryPickerCell: View {
    let category: Category
    let isSelected: Bool
    let action: () -> Void

    private var color: Color { Color(hex: category.colorHex) }

    var body: some View {
        Button(action: { Haptics.light(); action() }) {
            VStack(spacing: 6) {
                CategoryGlyph(symbol: category.sfSymbol, color: color, size: 36)
                Text(category.name)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(isSelected ? color : Color.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(isSelected ? color.opacity(0.12) : Color.bgElevated)
            .clipShape(RoundedRectangle(cornerRadius: .r12))
            .overlay(
                RoundedRectangle(cornerRadius: .r12)
                    .stroke(isSelected ? color.opacity(0.5) : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
