import XCTest
import SwiftData
@testable import FinanceControl

final class TransactionRepositoryTests: XCTestCase {

    var container: ModelContainer!
    var context: ModelContext!
    let accountID = UUID()
    let categoryID = UUID()

    override func setUpWithError() throws {
        container = try ModelContainer(
            for: Transaction.self, InstallmentPlan.self,
                Account.self, Category.self, UserProfile.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
    }

    override func tearDownWithError() throws {
        container = nil
        context = nil
    }

    func test_createInstallmentPlan_creates10Transactions() throws {
        let plan = try TransactionRepository.createInstallmentPlan(
            title: "MacBook", total: 4000, count: 10,
            bucket: .wants, categoryID: categoryID,
            accountID: accountID, startDate: Date(), context: context
        )

        let siblings = try TransactionRepository.fetchInstallmentSiblings(
            planID: plan.id, context: context)

        XCTAssertEqual(siblings.count, 10)
        XCTAssertEqual(siblings.first?.installmentIndex, 1)
        XCTAssertEqual(siblings.last?.installmentIndex, 10)
    }

    func test_createInstallmentPlan_monthlyAmountIsCorrect() throws {
        let plan = try TransactionRepository.createInstallmentPlan(
            title: "MacBook", total: 4000, count: 10,
            bucket: .wants, categoryID: categoryID,
            accountID: accountID, startDate: Date(), context: context
        )

        XCTAssertEqual(plan.monthlyAmount, 400)
    }

    func test_createInstallmentPlan_datesSpreadAcrossMonths() throws {
        let start = Calendar.current.date(from: DateComponents(year: 2026, month: 5, day: 1))!
        try TransactionRepository.createInstallmentPlan(
            title: "TV", total: 3000, count: 3,
            bucket: .wants, categoryID: categoryID,
            accountID: accountID, startDate: start, context: context
        )

        let plan = try context.fetch(FetchDescriptor<InstallmentPlan>()).first!
        let siblings = try TransactionRepository.fetchInstallmentSiblings(
            planID: plan.id, context: context)

        let months = siblings.map { Calendar.current.component(.month, from: $0.date) }
        XCTAssertEqual(months, [5, 6, 7])
    }

    func test_delete_removesTransaction() throws {
        let tx = Transaction(title: "Test", amount: 100, kind: .expense,
                             bucket: .needs, categoryID: categoryID,
                             accountID: accountID)
        try TransactionRepository.insert(tx, context: context)
        try TransactionRepository.delete(tx, context: context)

        let all = try context.fetch(FetchDescriptor<Transaction>())
        XCTAssertTrue(all.isEmpty)
    }
}
