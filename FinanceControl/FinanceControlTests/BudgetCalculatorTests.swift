import XCTest
import SwiftData
@testable import FinanceControl

final class BudgetCalculatorTests: XCTestCase {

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

    func makeTx(amount: Decimal, bucket: Budget50_30_20,
                date: Date = Date()) -> Transaction {
        Transaction(title: "Test", amount: amount, kind: .expense,
                    bucket: bucket, categoryID: categoryID,
                    accountID: accountID, date: date)
    }

    func test_spent_returnsZero_whenNoTransactions() {
        let result = BudgetCalculator.spent(in: .needs, month: Date(), context: context)
        XCTAssertEqual(result, .zero)
    }

    func test_spent_sumsExpensesInBucket() throws {
        context.insert(makeTx(amount: 100, bucket: .needs))
        context.insert(makeTx(amount: 200, bucket: .needs))
        context.insert(makeTx(amount: 999, bucket: .wants))
        try context.save()

        let result = BudgetCalculator.spent(in: .needs, month: Date(), context: context)
        XCTAssertEqual(result, 300)
    }

    func test_remaining_returnsLimitMinusSpent() throws {
        context.insert(makeTx(amount: 1000, bucket: .needs))
        try context.save()

        // income=5000, needs limit=2500
        let result = BudgetCalculator.remaining(in: .needs, month: Date(),
                                                income: 5000, context: context)
        XCTAssertEqual(result, 1500)
    }

    func test_score_returns99_whenNothingSpent() {
        let s = BudgetCalculator.score(month: Date(), income: 5000, context: context)
        XCTAssertEqual(s, 99)  // 33×3 = 99 (capped at 100 but 99 is correct)
    }

    func test_score_returns0_whenAllBucketsOver120pct() throws {
        // needs limit 2500 → spend 3001 (>120%)
        context.insert(makeTx(amount: 3001, bucket: .needs))
        // wants limit 1500 → spend 1801
        context.insert(makeTx(amount: 1801, bucket: .wants))
        // save limit 1000 → spend 1201
        context.insert(makeTx(amount: 1201, bucket: .save))
        try context.save()

        let s = BudgetCalculator.score(month: Date(), income: 5000, context: context)
        XCTAssertEqual(s, 0)
    }
}
