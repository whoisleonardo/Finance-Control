import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var context
    @State private var showSync = false

    private var profile: UserProfile? { profiles.first }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                Text("Ajustes")
                    .font(.appTitle).foregroundStyle(Color.textPrimary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20).padding(.top, 20)

                if let p = profile {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack(spacing: 12) {
                            ZStack {
                                Circle().fill(Color.needs.opacity(0.18)).frame(width: 52, height: 52)
                                Text(String(p.userName.prefix(1)).uppercased())
                                    .font(.title2.bold()).foregroundStyle(Color.needs)
                            }
                            VStack(alignment: .leading, spacing: 2) {
                                Text(p.userName).font(.appTitle).foregroundStyle(Color.textPrimary)
                                Text(Formatters.brl(p.monthlyIncome) + " / mês")
                                    .font(.appFootnote).foregroundStyle(Color.textSecondary)
                            }
                        }

                        StackBar(
                            needsFraction: p.needsPct,
                            wantsFraction: p.wantsPct,
                            saveFraction:  p.savePct
                        )
                    }
                    .padding(16)
                    .background(Color.bgSurface)
                    .clipShape(RoundedRectangle(cornerRadius: .r16))
                    .padding(.horizontal, 20)
                }

                settingCard("Preferências") {
                    if let p = profile {
                        Toggle(isOn: Binding(
                            get: { p.notificationsEnabled },
                            set: { p.notificationsEnabled = $0; try? context.save() }
                        )) {
                            Label("Notificações", systemImage: "bell.fill")
                        }
                        .tint(Color.needs)

                        Divider().background(Color.separator)

                        Toggle(isOn: Binding(
                            get: { p.faceIDEnabled },
                            set: { p.faceIDEnabled = $0; try? context.save() }
                        )) {
                            Label("Face ID", systemImage: "faceid")
                        }
                        .tint(Color.needs)
                    }
                }
                .padding(.horizontal, 20)

                settingCard("Orçamento 50/30/20") {
                    if let p = profile {
                        percentRow("Necessidades", value: p.needsPct, color: .needs)
                        Divider().background(Color.separator)
                        percentRow("Desejos", value: p.wantsPct, color: .wants)
                        Divider().background(Color.separator)
                        percentRow("Poupança", value: p.savePct, color: .save)
                    }
                }
                .padding(.horizontal, 20)

                Button {
                    showSync = true
                } label: {
                    Label("Sincronização", systemImage: "arrow.triangle.2.circlepath")
                        .font(.appBody).foregroundStyle(Color.textPrimary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(Color.bgSurface)
                        .clipShape(RoundedRectangle(cornerRadius: .r16))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .sheet(isPresented: $showSync) {
                    SyncSheet()
                        .presentationDetents([.medium, .large])
                }

                Color.clear.frame(height: 120)
            }
        }
        .background(Color.bgBase.ignoresSafeArea())
    }

    private func settingCard<C: View>(_ title: String, @ViewBuilder content: () -> C) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(title).font(.appFootnote).foregroundStyle(Color.textSecondary)
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 4)
            content()
                .padding(.horizontal, 16).padding(.bottom, 12)
        }
        .background(Color.bgSurface)
        .clipShape(RoundedRectangle(cornerRadius: .r16))
    }

    private func percentRow(_ label: String, value: Double, color: Color) -> some View {
        HStack {
            Circle().fill(color).frame(width: 8, height: 8)
            Text(label).font(.appBody).foregroundStyle(Color.textPrimary)
            Spacer()
            Text("\(Int(value * 100))%").font(.currency(size: 15)).foregroundStyle(Color.textSecondary)
        }
        .padding(.vertical, 10)
    }
}
