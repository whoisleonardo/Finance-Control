import Foundation
import SwiftData

actor SyncEngine {
    private let pendingStore: PendingChangesStore
    private let authService: AuthService
    private let apiClient: APIClient
    private var isPushing = false
    private var jwtToken: String? { KeychainHelper.read(key: "jwt_token") }

    init(pendingStore: PendingChangesStore, authService: AuthService,
         baseURL: URL = {
             let raw = (Bundle.main.infoDictionary?["API_BASE_URL"] as? String) ?? "http://localhost:8080"
             return URL(string: raw) ?? URL(string: "http://localhost:8080")!
         }()) {
        self.pendingStore = pendingStore
        self.authService = authService
        self.apiClient = APIClient(baseURL: baseURL)
    }

    // MARK: - Push

    func pushPending(context: ModelContext) async throws {
        guard !isPushing else { return }
        isPushing = true
        defer { isPushing = false }

        let ids = await MainActor.run { Array(pendingStore.pendingIDs) }
        guard !ids.isEmpty else { return }

        // Fetch registros pendentes — fallback em memória por limitação do #Predicate com arrays
        let (transactionIds, wishIds): ([UUID], [UUID]) = await MainActor.run {
            let txIds = (try? context.fetch(FetchDescriptor<Transaction>(
                predicate: #Predicate { $0.syncedAt == nil }
            )))?.filter { ids.contains($0.id) }.map(\.id) ?? []

            let wishIds = (try? context.fetch(FetchDescriptor<Wish>(
                predicate: #Predicate { $0.syncedAt == nil }
            )))?.filter { ids.contains($0.id) }.map(\.id) ?? []

            return (txIds, wishIds)
        }

        let _: PushResponse = try await apiClient.request(
            .syncPush,
            body: PushRequest(transactionIds: transactionIds, wishIds: wishIds)
        )

        // Marca syncedAt e remove da fila
        await MainActor.run {
            let now = Date()
            let txSet = Set(transactionIds)
            let wishSet = Set(wishIds)

            (try? context.fetch(FetchDescriptor<Transaction>(
                predicate: #Predicate { $0.syncedAt == nil }
            )))?.filter { txSet.contains($0.id) }.forEach { $0.syncedAt = now }

            (try? context.fetch(FetchDescriptor<Wish>(
                predicate: #Predicate { $0.syncedAt == nil }
            )))?.filter { wishSet.contains($0.id) }.forEach { $0.syncedAt = now }

            pendingStore.dequeueAll(ids)
            try? context.save()
        }
        // APIError relança automaticamente (não tem catch aqui) — fila intacta
    }

    // MARK: - Pull

    func pullRemoteChanges(context: ModelContext) async throws {
        let since: Date? = await MainActor.run {
            (try? context.fetch(FetchDescriptor<UserProfile>()))?.first?.lastSyncAt
        }

        let response: PullResponse = try await apiClient.request(.syncPull(since: since))

        await MainActor.run {
            for dto in response.transactions { syncApplyTransaction(dto, context: context) }
            for dto in response.wishes       { syncApplyWish(dto, context: context) }

            // Deletes — batch fetch + filtro em memória (evita N+1)
            let deletedTxSet   = Set(response.deletedTransactionIds)
            let deletedWishSet = Set(response.deletedWishIds)

            if !deletedTxSet.isEmpty {
                (try? context.fetch(FetchDescriptor<Transaction>()))?
                    .filter { deletedTxSet.contains($0.id) }
                    .forEach { context.delete($0) }
            }

            if !deletedWishSet.isEmpty {
                (try? context.fetch(FetchDescriptor<Wish>()))?
                    .filter { deletedWishSet.contains($0.id) }
                    .forEach { context.delete($0) }
            }

            if let profile = (try? context.fetch(FetchDescriptor<UserProfile>()))?.first {
                profile.lastSyncAt = response.lastSyncAt
            }

            try? context.save()
        }
        // APIError relança automaticamente — offline-first
    }
}

// MARK: - @MainActor sync helpers (fora do actor — sem nonisolated, sem ambiguidade)

@MainActor
private func syncApplyTransaction(_ dto: TransactionResponse, context: ModelContext) {
    let dtoId = dto.id
    if let existing = (try? context.fetch(FetchDescriptor<Transaction>(
        predicate: #Predicate { $0.id == dtoId }
    )))?.first {
        existing.title      = dto.title
        existing.amount     = dto.amount
        existing.kind       = dto.kind
        existing.bucket     = dto.bucket
        existing.categoryID = dto.categoryId
        existing.accountID  = dto.accountId
        existing.date       = dto.date
        existing.note       = dto.note
        existing.isPaid     = dto.isPaid
        existing.isRecurring = dto.isRecurring
        existing.syncedAt   = dto.syncedAt
        existing.updatedAt  = dto.updatedAt
    } else {
        let tx = Transaction(
            id: dto.id, title: dto.title, amount: dto.amount,
            kind: TransactionKind(rawValue: dto.kind) ?? .expense,
            bucket: Budget50_30_20(rawValue: dto.bucket) ?? .needs,
            categoryID: dto.categoryId, accountID: dto.accountId,
            date: dto.date, note: dto.note,
            installmentPlanID: dto.installmentPlanId,
            installmentIndex: dto.installmentIndex,
            isPaid: dto.isPaid, isRecurring: dto.isRecurring
        )
        tx.syncedAt = dto.syncedAt
        context.insert(tx)
    }
}

@MainActor
private func syncApplyWish(_ dto: WishResponse, context: ModelContext) {
    let dtoId = dto.id
    if let existing = (try? context.fetch(FetchDescriptor<Wish>(
        predicate: #Predicate { $0.id == dtoId }
    )))?.first {
        existing.title      = dto.title
        existing.value      = dto.value
        existing.saved      = dto.saved
        existing.categoryID = dto.categoryId
        existing.paceRaw    = dto.paceRaw
        existing.syncedAt   = dto.syncedAt
        existing.updatedAt  = dto.updatedAt
    } else {
        let wish = Wish(
            id: dto.id, title: dto.title, value: dto.value, saved: dto.saved,
            categoryID: dto.categoryId,
            pace: SavingPace(rawValue: dto.paceRaw) ?? .balanced
        )
        wish.syncedAt = dto.syncedAt
        context.insert(wish)
    }
}
