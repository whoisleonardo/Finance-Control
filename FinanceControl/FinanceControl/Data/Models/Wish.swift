import Foundation
import SwiftData

@Model
final class Wish {
    @Attribute(.unique) var id: UUID
    var title: String
    var value: Decimal
    var saved: Decimal
    var categoryID: UUID
    var paceRaw: String
    var createdAt: Date
    var updatedAt: Date
    var syncedAt: Date?

    var pace: SavingPace {
        get { SavingPace(rawValue: paceRaw) ?? .balanced }
        set { paceRaw = newValue.rawValue; updatedAt = Date() }
    }

    init(
        id: UUID = UUID(),
        title: String,
        value: Decimal,
        saved: Decimal = 0,
        categoryID: UUID,
        pace: SavingPace = .balanced
    ) {
        self.id = id
        self.title = title
        self.value = value
        self.saved = saved
        self.categoryID = categoryID
        self.paceRaw = pace.rawValue
        self.createdAt = Date()
        self.updatedAt = Date()
        self.syncedAt = nil
    }
}
