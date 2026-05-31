import Foundation
import SwiftData
import Combine

@MainActor
final class SyncCoordinator: ObservableObject {
    @Published private(set) var isSyncing = false
    @Published private(set) var lastError: APIError? = nil

    let pendingStore: PendingChangesStore
    private let engine: SyncEngine
    private let authService: AuthService

    init(authService: AuthService) {
        let store = PendingChangesStore()
        self.authService = authService
        self.pendingStore = store
        self.engine = SyncEngine(pendingStore: store, authService: authService)
    }

    func syncNow(context: ModelContext) async {
        guard authService.isAuthenticated, !isSyncing else { return }
        isSyncing = true
        defer { isSyncing = false }
        lastError = nil
        do {
            try await engine.pullRemoteChanges(context: context)
            try await engine.pushPending(context: context)
        } catch let apiError as APIError {
            lastError = apiError
        } catch {
            // outros erros — silencioso
        }
    }

    func registerChange(id: UUID, context: ModelContext) {
        pendingStore.enqueue(id)
        Task {
            do {
                try await engine.pushPending(context: context)
            } catch let apiError as APIError {
                lastError = apiError
            } catch {
                // erro de rede — silencioso
            }
        }
    }
}
