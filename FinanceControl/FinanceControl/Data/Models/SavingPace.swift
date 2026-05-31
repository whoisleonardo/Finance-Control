import SwiftUI

enum SavingPace: String, CaseIterable, Identifiable {
    case slow, balanced, fast

    var id: String { rawValue }

    var label: String {
        switch self {
        case .slow:     "Tranquilo"
        case .balanced: "Equilibrado"
        case .fast:     "Acelerado"
        }
    }

    var subtitle: String {
        switch self {
        case .slow:     "Sem pressa"
        case .balanced: "Recomendado"
        case .fast:     "Foco total"
        }
    }

    var pctOfSave: Double {
        switch self {
        case .slow:     0.20
        case .balanced: 0.50
        case .fast:     0.85
        }
    }

    var color: Color {
        switch self {
        case .slow:     .needs
        case .balanced: .save
        case .fast:     .wants
        }
    }

    var iconName: String {
        switch self {
        case .slow:     "flag"
        case .balanced: "checkmark"
        case .fast:     "bolt.fill"
        }
    }
}
