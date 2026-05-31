import Foundation

enum APIError: Error {
    /// HTTP 401 — dispara tentativa de refresh de token.
    case unauthorized
    /// Refresh token expirado ou inválido — requer novo login.
    case sessionExpired
    case server(status: Int, message: String?)
    case decoding(Error)
    case transport(Error)
}

extension APIError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .unauthorized:         return "Sessão inválida. Faça login novamente."
        case .sessionExpired:       return "Sua sessão expirou. Faça login novamente."
        case .server(_, let msg):   return msg ?? "Erro no servidor."
        case .decoding:             return "Falha ao processar resposta do servidor."
        case .transport(let e):     return e.localizedDescription
        }
    }
}
