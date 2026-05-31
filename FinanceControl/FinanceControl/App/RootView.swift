import SwiftUI

struct RootView: View {
    @State private var activeTab: Tab = .dashboard
    @State private var showAdd = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch activeTab {
                case .dashboard:
                    DashboardView()
                        .environment(\.activeTabBinding, $activeTab)
                case .reports:
                    ReportsView()
                case .installments:
                    InstallmentsView()
                case .wishes:
                    NavigationStack { WishesView() }
                case .settings:
                    SettingsView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            VStack(spacing: 0) {
                Spacer()
                GlassTabBar(activeTab: $activeTab, showAdd: $showAdd)
                    .padding(.bottom, 12)
            }
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showAdd) {
            AddTransactionSheet()
                .presentationDetents([.large])
                .presentationDragIndicator(.visible)
        }
    }
}
