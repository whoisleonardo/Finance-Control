import SwiftUI
import SwiftData

struct SyncSheet: View {
    @EnvironmentObject private var pendingStore: PendingChangesStore
    @EnvironmentObject private var syncCoordinator: SyncCoordinator
    @Environment(\.modelContext) private var context
    @Query private var profiles: [UserProfile]

    var body: some View {
        NavigationStack {
            ZStack {
                Color.bgBase.ignoresSafeArea()

                VStack(spacing: 32) {
                    Image(systemName: pendingStore.pendingCount == 0
                          ? "checkmark.icloud.fill" : "icloud.and.arrow.up.fill")
                        .font(.system(size: 72))
                        .foregroundStyle(pendingStore.pendingCount == 0 ? Color.save : Color.warn)
                        .symbolEffect(.pulse, isActive: pendingStore.pendingCount > 0)
                        .padding(.top, 40)

                    VStack(spacing: 8) {
                        Text(pendingStore.pendingCount == 0 ? "Tudo sincronizado" : "Aguardando envio")
                            .font(.appTitle).foregroundStyle(Color.textPrimary)
                        Text(pendingStore.pendingCount == 0
                             ? "Seus dados estão atualizados"
                             : "\(pendingStore.pendingCount) item(s) pendente(s)")
                            .font(.appBody).foregroundStyle(Color.textSecondary)
                    }

                    VStack(spacing: 0) {
                        statusRow(
                            "Última sincronização",
                            value: profiles.first.flatMap(\.lastSyncAt).map { relativeDate($0) } ?? "Nunca",
                            symbol: "clock.fill"
                        )
                        Divider().background(Color.separator)
                        statusRow("Pendentes", value: "\(pendingStore.pendingCount)", symbol: "arrow.triangle.2.circlepath")
                    }
                    .background(Color.bgSurface)
                    .clipShape(RoundedRectangle(cornerRadius: .r16))
                    .padding(.horizontal, 20)

                    if case .sessionExpired = syncCoordinator.lastError {
                        Text("Sessão expirada — faça login novamente")
                            .font(.appFootnote)
                            .foregroundStyle(Color.warn)
                            .padding(.horizontal, 20)
                    }

                    PrimaryButton(title: syncCoordinator.isSyncing ? "Sincronizando…" : "Sincronizar agora") {
                        Task { await syncCoordinator.syncNow(context: context) }
                    }
                    .disabled(syncCoordinator.isSyncing)
                    .padding(.horizontal, 20)

                    Spacer()
                }
            }
            .navigationTitle("Sincronização")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func statusRow(_ label: String, value: String, symbol: String) -> some View {
        HStack {
            Label(label, systemImage: symbol)
                .font(.appBody).foregroundStyle(Color.textPrimary)
            Spacer()
            Text(value).font(.appFootnote).foregroundStyle(Color.textSecondary)
        }
        .padding(.horizontal, 16).padding(.vertical, 12)
    }

    private func relativeDate(_ date: Date) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = Locale(identifier: "pt_BR")
        formatter.unitsStyle = .short
        return formatter.localizedString(for: date, relativeTo: Date())
    }
}
