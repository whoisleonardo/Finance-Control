import Foundation
import SwiftData

@Model
final class Category {
    @Attribute(.unique) var id: UUID
    var name: String
    var sfSymbol: String
    var defaultBucket: String   // Budget50_30_20.rawValue
    var colorHex: String

    var bucket: Budget50_30_20 {
        get { Budget50_30_20(rawValue: defaultBucket) ?? .needs }
        set { defaultBucket = newValue.rawValue }
    }

    init(id: UUID = UUID(), name: String, sfSymbol: String,
         defaultBucket: Budget50_30_20, colorHex: String) {
        self.id = id
        self.name = name
        self.sfSymbol = sfSymbol
        self.defaultBucket = defaultBucket.rawValue
        self.colorHex = colorHex
    }
}
