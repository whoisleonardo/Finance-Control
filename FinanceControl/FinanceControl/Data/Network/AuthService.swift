import Foundation
import Combine

@MainActor
final class AuthService: ObservableObject {
    @Published private(set) var isAuthenticated: Bool

    private let client: APIClient

    init(client: APIClient = APIClient()) {
        self.isAuthenticated = KeychainHelper.read(key: "jwt_token") != nil
        self.client = client
    }

    // MARK: - Public

    func register(
        email: String,
        password: String,
        userName: String,
        monthlyIncome: Decimal,
        needsPct: Decimal = 0.50,
        wantsPct: Decimal = 0.30,
        savePct: Decimal = 0.20
    ) async throws -> AuthResponse {
        let response: AuthResponse = try await client.request(
            .register,
            body: RegisterRequest(
                email: email,
                password: password,
                userName: userName,
                monthlyIncome: monthlyIncome,
                needsPct: needsPct,
                wantsPct: wantsPct,
                savePct: savePct
            )
        )
        saveTokens(from: response)
        return response
    }

    func login(email: String, password: String) async throws -> AuthResponse {
        let response: AuthResponse = try await client.request(
            .login,
            body: LoginRequest(email: email, password: password)
        )
        saveTokens(from: response)
        return response
    }

    func logout() {
        KeychainHelper.delete(key: "jwt_token")
        KeychainHelper.delete(key: "refresh_token")
        isAuthenticated = false
    }

    // MARK: - Private

    private func saveTokens(from response: AuthResponse) {
        KeychainHelper.write(key: "jwt_token", value: response.accessToken)
        KeychainHelper.write(key: "refresh_token", value: response.refreshToken)
        isAuthenticated = true
    }
}
