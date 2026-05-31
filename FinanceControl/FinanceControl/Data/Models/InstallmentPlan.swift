import Foundation
import SwiftData

@Model
final class InstallmentPlan {
    @Attribute(.unique) var id: UUID
    var title: String
    var totalAmount: Decimal
    var monthlyAmount: Decimal
    var totalInstallments: Int
    var paidInstallments: Int
    var categoryID: UUID
    var firstDate: Date
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        totalAmount: Decimal,
        totalInstallments: Int,
        categoryID: UUID,
        firstDate: Date
    ) {
        self.id = id
        self.title = title
        self.totalAmount = totalAmount
        self.monthlyAmount = totalAmount / Decimal(totalInstallments)
        self.totalInstallments = totalInstallments
        self.paidInstallments = 0
        self.categoryID = categoryID
        self.firstDate = firstDate
        self.createdAt = Date()
    }
}
