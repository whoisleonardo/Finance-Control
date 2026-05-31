import Foundation

// MARK: - API Envelope

struct ApiResponse<T: Decodable>: Decodable {
    let success: Bool
    let data: T?
    let message: String?
}

// MARK: - Auth DTOs

struct RegisterRequest: Encodable {
    let email: String
    let password: String
    let userName: String
    let monthlyIncome: Decimal
    let needsPct: Decimal
    let wantsPct: Decimal
    let savePct: Decimal
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct RefreshRequest: Encodable {
    let refreshToken: String
}

struct AuthResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let userId: UUID
    let email: String
    let userName: String
    let monthlyIncome: Decimal
    let needsPct: Decimal
    let wantsPct: Decimal
    let savePct: Decimal
}

// MARK: - Sync DTOs

struct PushRequest: Encodable {
    let transactionIds: [UUID]
    let wishIds: [UUID]
}

struct PushResponse: Decodable {
    let syncedTransactions: Int
    let syncedWishes: Int
    let syncedAt: Date
}

struct PullResponse: Decodable {
    let transactions: [TransactionResponse]
    let wishes: [WishResponse]
    let deletedTransactionIds: [UUID]
    let deletedWishIds: [UUID]
    let lastSyncAt: Date
}

struct TransactionResponse: Decodable {
    let id: UUID
    let title: String
    let amount: Decimal
    let kind: String           // TransactionKind.rawValue: expense/income/transfer
    let bucket: String         // Budget50_30_20.rawValue: needs/wants/save/none
    let categoryId: UUID
    let accountId: UUID
    let date: Date
    let note: String?
    let installmentPlanId: UUID?
    let installmentIndex: Int?
    let isPaid: Bool
    let isRecurring: Bool
    let syncedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}

struct WishResponse: Decodable {
    let id: UUID
    let title: String
    let value: Decimal
    let saved: Decimal
    let categoryId: UUID
    let paceRaw: String  // Stored as String, convert to SavingPace enum as needed
    let syncedAt: Date?
    let createdAt: Date
    let updatedAt: Date
}
