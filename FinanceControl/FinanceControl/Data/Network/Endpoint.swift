import Foundation

enum Endpoint {
    case register
    case login
    case refresh
    case logout
    case syncPush
    case syncPull(since: Date?)

    var path: String {
        switch self {
        case .register:
            return "/api/v1/auth/register"
        case .login:
            return "/api/v1/auth/login"
        case .refresh:
            return "/api/v1/auth/refresh"
        case .logout:
            return "/api/v1/auth/logout"
        case .syncPush:
            return "/api/v1/sync/push"
        case .syncPull:
            return "/api/v1/sync/pull"
        }
    }

    var method: String {
        switch self {
        case .register, .login, .refresh, .logout, .syncPush:
            return "POST"
        case .syncPull:
            return "GET"
        }
    }

    var requiresAuth: Bool {
        switch self {
        case .register, .login, .refresh, .logout:
            return false
        case .syncPush, .syncPull:
            return true
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .syncPull(let since):
            guard let since else { return nil }
            return [URLQueryItem(name: "since", value: ISO8601DateFormatter().string(from: since))]
        default:
            return nil
        }
    }
}
