import Foundation
import SwiftData

@Model
final class UserProfile {
    var monthlyIncome: Decimal
    var needsPct: Double
    var wantsPct: Double
    var savePct: Double
    var hasOnboarded: Bool
    var faceIDEnabled: Bool
    var notificationsEnabled: Bool
    var userName: String
    var email: String?              // local only, not synced
    var lastSyncAt: Date?

    init(monthlyIncome: Decimal = 0, userName: String = "Usuário", email: String? = nil) {
        self.monthlyIncome = monthlyIncome
        self.needsPct = 0.50
        self.wantsPct = 0.30
        self.savePct  = 0.20
        self.hasOnboarded = false
        self.faceIDEnabled = true
        self.notificationsEnabled = true
        self.userName = userName
        self.email = email
        self.lastSyncAt = nil
    }
}
