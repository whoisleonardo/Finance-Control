import Foundation
import SwiftData

@Model
final class Account {
    @Attribute(.unique) var id: UUID
    var name: String
    var type: String      // AccountType.rawValue
    var balance: Decimal
    var currency: String
    var isDefault: Bool

    var accountType: AccountType {
        get { AccountType(rawValue: type) ?? .checking }
        set { type = newValue.rawValue }
    }

    init(id: UUID = UUID(), name: String, type: AccountType = .checking,
         balance: Decimal = 0, isDefault: Bool = false) {
        self.id = id
        self.name = name
        self.type = type.rawValue
        self.balance = balance
        self.currency = "BRL"
        self.isDefault = isDefault
    }
}
