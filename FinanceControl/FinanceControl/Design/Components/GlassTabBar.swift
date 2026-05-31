import SwiftUI

struct GlassTabBar: View {
    @Binding var activeTab: Tab
    @Binding var showAdd: Bool

    var body: some View {
        HStack(spacing: 0) {
            TabItem(tab: .dashboard,    activeTab: $activeTab)
            TabItem(tab: .reports,      activeTab: $activeTab)

            Button {
                Haptics.medium()
                showAdd = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 20, weight: .bold))
                    .foregroundStyle(Color.bgBase)
                    .frame(width: 48, height: 48)
                    .background(Color.white)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 12)

            TabItem(tab: .wishes,   activeTab: $activeTab)
            TabItem(tab: .settings, activeTab: $activeTab)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(.ultraThinMaterial)
        .background(Color.bgSurface.opacity(0.5))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(Color.hairline, lineWidth: 1))
        .padding(.horizontal, 16)
        .sensoryFeedback(.selection, trigger: activeTab)
    }
}

private struct TabItem: View {
    let tab: Tab
    @Binding var activeTab: Tab

    var body: some View {
        Button {
            Haptics.light()
            activeTab = tab
        } label: {
            VStack(spacing: 3) {
                Image(systemName: tab.systemImage)
                    .font(.system(size: 20, weight: activeTab == tab ? .semibold : .regular))
                Text(tab.label)
                    .font(.system(size: 10, weight: .medium))
            }
            .foregroundStyle(activeTab == tab ? Color.textPrimary : Color.textTertiary)
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.plain)
    }
}
