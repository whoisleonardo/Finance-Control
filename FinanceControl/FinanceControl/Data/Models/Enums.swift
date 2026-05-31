import SwiftUI

enum TransactionKind: String, Codable, CaseIterable {
    case expense, income, transfer

    var label: String {
        switch self {
        case .expense:  return "Gasto"
        case .income:   return "Receita"
        case .transfer: return "Transferência"
        }
    }
}

enum Budget50_30_20: String, Codable, CaseIterable {
    case needs, wants, save, none

    var label: String {
        switch self {
        case .needs: return "Necessidades"
        case .wants: return "Desejos"
        case .save:  return "Poupança"
        case .none:  return "—"
        }
    }

    var percentage: Double {
        switch self {
        case .needs: return 0.50
        case .wants: return 0.30
        case .save:  return 0.20
        case .none:  return 0
        }
    }
}

enum AccountType: String, Codable, CaseIterable {
    case checking, savings, credit, investment
}

enum Tab: CaseIterable, Hashable {
    case dashboard, reports, installments, wishes, settings

    var label: String {
        switch self {
        case .dashboard:    return "Início"
        case .reports:      return "Relatórios"
        case .installments: return "Parcelas"
        case .wishes:       return "Desejos"
        case .settings:     return "Ajustes"
        }
    }

    var systemImage: String {
        switch self {
        case .dashboard:    return "house.fill"
        case .reports:      return "chart.bar.fill"
        case .installments: return "creditcard.fill"
        case .wishes:       return "star.fill"
        case .settings:     return "gearshape.fill"
        }
    }
}

// Allows child views (e.g. DashboardView) to switch tabs without a @Binding param.
struct ActiveTabKey: EnvironmentKey {
    static let defaultValue: Binding<Tab> = .constant(.dashboard)
}

extension EnvironmentValues {
    var activeTabBinding: Binding<Tab> {
        get { self[ActiveTabKey.self] }
        set { self[ActiveTabKey.self] = newValue }
    }
}
