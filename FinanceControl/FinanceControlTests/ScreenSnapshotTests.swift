import XCTest
import SwiftUI
import SwiftData
@testable import FinanceControl

final class ScreenSnapshotTests: XCTestCase {

    private func container() throws -> ModelContainer {
        try ModelContainer(
            for: Schema([
                Transaction.self, InstallmentPlan.self,
                Account.self, Category.self, UserProfile.self, Wish.self
            ]),
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    @MainActor
    private func render<V: View>(_ view: V, size: CGSize) -> UIImage {
        let controller = UIHostingController(rootView: view.preferredColorScheme(.dark))
        controller.view.frame = CGRect(origin: .zero, size: size)
        controller.view.layoutIfNeeded()
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { _ in
            controller.view.drawHierarchy(in: controller.view.bounds, afterScreenUpdates: true)
        }
    }

    @MainActor
    func test_dashboardRendersWithoutCrash() throws {
        let c = try container()
        let ctx = ModelContext(c)
        let profile = UserProfile(monthlyIncome: 8500, userName: "Rafael")
        ctx.insert(profile)
        SeedData.insertIfNeeded(context: ctx)

        let view = DashboardView()
            .modelContainer(c)
            .environmentObject(PendingChangesStore())

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "Dashboard"
        att.lifetime = .keepAlways
        add(att)
    }

    @MainActor
    func test_installmentsRendersWithoutCrash() throws {
        let c = try container()
        let ctx = ModelContext(c)
        let acc = Account(name: "Conta", type: .checking, balance: 5000, isDefault: true)
        ctx.insert(acc)
        let cat = Category(name: "Tecnologia", sfSymbol: "laptopcomputer",
                           defaultBucket: .wants, colorHex: "#B57FBF")
        ctx.insert(cat)
        try TransactionRepository.createInstallmentPlan(
            title: "MacBook", total: 4000, count: 10,
            bucket: .wants, categoryID: cat.id,
            accountID: acc.id, startDate: Date(), context: ctx
        )

        let view = InstallmentsView()
            .modelContainer(c)
            .environmentObject(PendingChangesStore())

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "Installments"
        att.lifetime = .keepAlways
        add(att)
    }

    @MainActor
    func test_reportsRendersWithoutCrash() throws {
        let c = try container()

        let view = ReportsView()
            .modelContainer(c)
            .environmentObject(PendingChangesStore())

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "Reports"
        att.lifetime = .keepAlways
        add(att)
    }

    @MainActor
    func test_wishesViewRendersWithSeedData() throws {
        let c = try container()
        let ctx = ModelContext(c)
        let profile = UserProfile(monthlyIncome: 8400, userName: "Test")
        ctx.insert(profile)
        SeedData.insertIfNeeded(context: ctx)

        let view = NavigationStack { WishesView() }
            .modelContainer(c)
            .environmentObject(PendingChangesStore())
            .preferredColorScheme(.dark)

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "WishesView-seeded"
        att.lifetime = .keepAlways
        add(att)
    }

    @MainActor
    func test_wishesViewEmptyRendersWithoutCrash() throws {
        let c = try container()
        let ctx = ModelContext(c)
        ctx.insert(UserProfile(monthlyIncome: 8400, userName: "Test"))
        try ctx.save()

        let view = NavigationStack { WishesView() }
            .modelContainer(c)
            .environmentObject(PendingChangesStore())
            .preferredColorScheme(.dark)

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "WishesView-empty"
        att.lifetime = .keepAlways
        add(att)
    }

    @MainActor
    func test_addWishSheetStep0RendersWithoutCrash() throws {
        let c = try container()
        let ctx = ModelContext(c)
        ctx.insert(UserProfile(monthlyIncome: 8400, userName: "Test"))
        SeedData.insertIfNeeded(context: ctx)

        let view = AddWishSheet()
            .modelContainer(c)
            .environmentObject(PendingChangesStore())
            .preferredColorScheme(.dark)

        let image = render(view, size: CGSize(width: 393, height: 852))
        XCTAssertFalse(image.size.width == 0)

        let att = XCTAttachment(image: image)
        att.name = "AddWishSheet-step0"
        att.lifetime = .keepAlways
        add(att)
    }
}
