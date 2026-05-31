import Foundation
import SwiftData

enum TransactionRepository {

    static func insert(_ tx: Transaction, context: ModelContext) throws {
        context.insert(tx)
        try context.save()
    }

    static func delete(_ tx: Transaction, context: ModelContext) throws {
        context.delete(tx)
        try context.save()
    }

    @discardableResult
    static func createInstallmentPlan(
        title: String,
        total: Decimal,
        count: Int,
        bucket: Budget50_30_20,
        categoryID: UUID,
        accountID: UUID,
        startDate: Date,
        context: ModelContext
    ) throws -> InstallmentPlan {
        let plan = InstallmentPlan(
            title: title,
            totalAmount: total,
            totalInstallments: count,
            categoryID: categoryID,
            firstDate: startDate
        )
        context.insert(plan)

        let monthly = total / Decimal(count)
        let cal = Calendar.current

        for i in 0..<count {
            let date = cal.date(byAdding: .month, value: i, to: startDate)!
            let tx = Transaction(
                title: "\(title) \(i + 1)/\(count)",
                amount: monthly,
                kind: .expense,
                bucket: bucket,
                categoryID: categoryID,
                accountID: accountID,
                date: date,
                installmentPlanID: plan.id,
                installmentIndex: i + 1,
                isPaid: i == 0
            )
            context.insert(tx)
        }

        try context.save()
        return plan
    }

    static func fetchThisMonth(context: ModelContext) throws -> [Transaction] {
        let (start, end) = BudgetCalculator.monthRange(for: Date())
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { t in
                t.date >= start && t.date <= end
            },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }

    static func fetchRecent(limit: Int = 20, context: ModelContext) throws -> [Transaction] {
        var d = FetchDescriptor<Transaction>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        d.fetchLimit = limit
        return try context.fetch(d)
    }

    static func fetchInstallmentSiblings(planID: UUID, context: ModelContext) throws -> [Transaction] {
        let descriptor = FetchDescriptor<Transaction>(
            predicate: #Predicate<Transaction> { t in t.installmentPlanID == planID },
            sortBy: [SortDescriptor(\.installmentIndex)]
        )
        return try context.fetch(descriptor)
    }
}
