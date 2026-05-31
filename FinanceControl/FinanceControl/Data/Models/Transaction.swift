import Foundation
import SwiftData

@Model
final class Transaction {
    @Attribute(.unique) var id: UUID
    var title: String
    var amount: Decimal
    var kind: String            // TransactionKind.rawValue
    var bucket: String          // Budget50_30_20.rawValue
    var categoryID: UUID
    var accountID: UUID
    var date: Date
    var note: String?
    var installmentPlanID: UUID?
    var installmentIndex: Int?  // 1-based; nil if not an installment
    var isPaid: Bool
    var isRecurring: Bool
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?         // nil = pending sync

    var transactionKind: TransactionKind {
        get { TransactionKind(rawValue: kind) ?? .expense }
        set { kind = newValue.rawValue; updatedAt = Date() }
    }

    var transactionBucket: Budget50_30_20 {
        get { Budget50_30_20(rawValue: bucket) ?? .none }
        set { bucket = newValue.rawValue; updatedAt = Date() }
    }

    init(
        id: UUID = UUID(),
        title: String,
        amount: Decimal,
        kind: TransactionKind = .expense,
        bucket: Budget50_30_20 = .needs,
        categoryID: UUID,
        accountID: UUID,
        date: Date = Date(),
        note: String? = nil,
        installmentPlanID: UUID? = nil,
        installmentIndex: Int? = nil,
        isPaid: Bool = true,
        isRecurring: Bool = false
    ) {
        self.id = id
        self.title = title
        self.amount = amount
        self.kind = kind.rawValue
        self.bucket = bucket.rawValue
        self.categoryID = categoryID
        self.accountID = accountID
        self.date = date
        self.note = note
        self.installmentPlanID = installmentPlanID
        self.installmentIndex = installmentIndex
        self.isPaid = isPaid
        self.isRecurring = isRecurring
        self.createdAt = Date()
        self.updatedAt = Date()
        self.syncedAt = nil
    }
}
