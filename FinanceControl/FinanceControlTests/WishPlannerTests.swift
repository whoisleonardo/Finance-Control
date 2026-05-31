import XCTest
import SwiftData
@testable import FinanceControl

final class WishPlannerTests: XCTestCase {

    var container: ModelContainer!
    var context: ModelContext!
    private let catID = UUID()

    override func setUpWithError() throws {
        container = try ModelContainer(
            for: Transaction.self, InstallmentPlan.self,
                Account.self, Category.self, UserProfile.self, Wish.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        context = ModelContext(container)
    }

    override func tearDownWithError() throws {
        container = nil
        context = nil
    }

    private func makeWish(
        value: Decimal,
        saved: Decimal,
        pace: SavingPace = .balanced
    ) -> Wish {
        let w = Wish(title: "Test", value: value, saved: saved,
                     categoryID: catID, pace: pace)
        context.insert(w)
        return w
    }

    private func planner(
        income: Decimal = 8400,
        savePct: Double = 0.20
    ) -> WishPlanner {
        WishPlanner(monthlyIncome: income, savePct: savePct)
    }

    // income=8400, savePct=0.20 → saveBucket=1680
    // balanced pctOfSave=0.50 → monthly=840
    // remaining=9500−2380=7120 → ceil(7120/840)=ceil(8.476)=9
    func testPlanMonthsBalanced() {
        let wish = makeWish(value: 9_500, saved: 2_380, pace: .balanced)
        XCTAssertEqual(planner().plan(for: wish).months, 9)
    }

    func testPlanMonthsZeroWhenSaved() {
        let wish = makeWish(value: 1_000, saved: 1_000)
        XCTAssertEqual(planner().plan(for: wish).months, 0)
    }

    // saveBucket=1680, each wish at balanced monthly=840, 3 wishes=2520 > 1680
    func testOvercommitmentDetection() {
        let plnr = planner()
        let wishes = (0..<3).map { _ in makeWish(value: 5_000, saved: 0) }
        XCTAssertTrue(plnr.isOvercommitted(wishes))
    }

    func testProjectionLastPointReaches100() {
        let wish = makeWish(value: 9_500, saved: 2_380, pace: .balanced)
        let points = planner().projection(for: wish)
        XCTAssertFalse(points.isEmpty)
        XCTAssertEqual(points.last!.pct, 100.0, accuracy: 1.0)
    }
}
