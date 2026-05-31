import SwiftUI
import SwiftData

@main
struct FinancasApp: App {

    let container: ModelContainer = {
        let schema = Schema([
            Transaction.self, InstallmentPlan.self,
            Account.self, Category.self, UserProfile.self, Wish.self
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do { return try ModelContainer(for: schema, configurations: [config]) }
        catch { fatalError("ModelContainer init failed: \(error)") }
    }()

    @StateObject private var authService: AuthService
    @StateObject private var syncCoordinator: SyncCoordinator

    @MainActor init() {
        let auth = AuthService()
        _authService = StateObject(wrappedValue: auth)
        _syncCoordinator = StateObject(wrappedValue: SyncCoordinator(authService: auth))
    }

    var body: some Scene {
        WindowGroup {
            AppEntry()
                .modelContainer(container)
                .preferredColorScheme(.dark)
                .environment(\.locale, Locale(identifier: "pt_BR"))
                .environmentObject(authService)
                .environmentObject(syncCoordinator)
                .environmentObject(syncCoordinator.pendingStore)
        }
    }
}

struct AppEntry: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var context
    @EnvironmentObject private var authService: AuthService
    @EnvironmentObject private var syncCoordinator: SyncCoordinator

    var body: some View {
        Group {
            if let profile = profiles.first, profile.hasOnboarded {
                RootView()
            } else if authService.isAuthenticated {
                // Tokens no Keychain mas sem perfil local — reinstalação
                LoginView()
            } else {
                OnboardingFlow()
            }
        }
        .onAppear {
            if profiles.isEmpty {
                let p = UserProfile(userName: "Rafael")
                context.insert(p)
                SeedData.insertIfNeeded(context: context)
            }
        }
        .task {
            await syncCoordinator.syncNow(context: context)
        }
    }
}
