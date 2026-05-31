import SwiftUI

// MARK: - Colors
extension Color {
    static let bgBase      = Color(hex: "#08080A")
    static let bgSurface   = Color(hex: "#131318")
    static let bgElevated  = Color(hex: "#1C1C22")
    static let bgRaised    = Color(hex: "#26262E")

    static let textPrimary     = Color.white.opacity(0.96)
    static let textSecondary   = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.62)
    static let textTertiary    = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.32)
    static let textQuaternary  = Color(red: 235/255, green: 235/255, blue: 245/255).opacity(0.18)

    static let separator = Color(red: 120/255, green: 120/255, blue: 128/255).opacity(0.30)
    static let hairline  = Color.white.opacity(0.06)

    // 50/30/20 — OKLCH → approximate sRGB
    static let needs  = Color(hex: "#5B8FD6")
    static let wants  = Color(hex: "#B57FBF")
    static let save   = Color(hex: "#5BB88A")
    static let warn   = Color(hex: "#D4A843")
    static let danger = Color(hex: "#C9604A")

    static let needsSoft  = Color.needs.opacity(0.18)
    static let wantsSoft  = Color.wants.opacity(0.18)
    static let saveSoft   = Color.save.opacity(0.18)
    static let warnSoft   = Color.warn.opacity(0.18)
    static let dangerSoft = Color.danger.opacity(0.18)

    init(hex: String) {
        let h = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: h).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch h.count {
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 255, 255, 255)
        }
        self.init(.sRGB,
                  red: Double(r) / 255,
                  green: Double(g) / 255,
                  blue: Double(b) / 255,
                  opacity: Double(a) / 255)
    }

    static func bucketColor(for bucket: Budget50_30_20) -> Color {
        switch bucket {
        case .needs: return .needs
        case .wants: return .wants
        case .save:  return .save
        case .none:  return .textSecondary
        }
    }
}

// MARK: - Radii
extension CGFloat {
    static let r8:    CGFloat = 8
    static let r12:   CGFloat = 12
    static let r16:   CGFloat = 16
    static let r22:   CGFloat = 22
    static let r28:   CGFloat = 28
    static let rFull: CGFloat = 9999
}

// MARK: - Fonts
extension Font {
    static let display: Font     = .system(size: 32, weight: .bold, design: .default)
    static let appTitle: Font    = .system(size: 22, weight: .semibold, design: .default)
    static let appBody: Font     = .system(size: 17, weight: .regular, design: .default)
    static let appFootnote: Font = .system(size: 13, weight: .medium, design: .default)
    static func currency(size: CGFloat = 32) -> Font {
        Font.system(size: size, weight: .bold, design: .rounded).monospacedDigit()
    }
}

// MARK: - Formatters
@MainActor
enum Formatters {
    static let brl: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "pt_BR")
        f.currencyCode = "BRL"
        f.currencySymbol = "R$"
        f.minimumFractionDigits = 2
        f.maximumFractionDigits = 2
        return f
    }()

    static func brl(_ value: Decimal) -> String {
        brl.string(from: value as NSDecimalNumber) ?? "R$ 0,00"
    }
}
