import Foundation

actor APIClient {

    // MARK: - Properties

    private let baseURL: URL
    private var isRefreshing = false

    // MARK: - Shared Encoder / Decoder

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.keyEncodingStrategy = .convertToSnakeCase
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        d.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let str = try container.decode(String.self)
            if let date = ISO8601Formatters.fractional.date(from: str)
                ?? ISO8601Formatters.plain.date(from: str) {
                return date
            }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Data ISO-8601 inválida: \(str)"
            )
        }
        return d
    }()

    // MARK: - Init

    init(baseURL: URL = {
        let raw = (Bundle.main.infoDictionary?["API_BASE_URL"] as? String) ?? "http://localhost:8080"
        return URL(string: raw) ?? URL(string: "http://localhost:8080")!
    }()) {
        self.baseURL = baseURL
    }

    // MARK: - Public API

    /// Executes a typed network request against the given endpoint.
    /// - Parameters:
    ///   - endpoint: The `Endpoint` describing path, method, auth requirements, and query items.
    ///   - body: Optional `Encodable` payload that will be JSON-encoded as the request body.
    /// - Returns: The decoded value of type `T` extracted from `ApiResponse<T>.data`.
    /// - Throws: `APIError` on any failure (network, HTTP, decoding, session expiry).
    func request<T: Decodable>(_ endpoint: Endpoint, body: (any Encodable)? = nil) async throws -> T {
        let urlRequest = try buildRequest(endpoint, body: body)
        let (data, response) = try await performDataTask(urlRequest)
        let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

        switch statusCode {
        case 200...299:
            return try decode(data: data, statusCode: statusCode)

        case 401:
            // Refresh endpoint returning 401 → session is truly expired, no retry possible
            if case .refresh = endpoint {
                throw APIError.sessionExpired
            }
            // Attempt a transparent token refresh then replay the original request once
            return try await refreshAndRetry(endpoint: endpoint, body: body)

        default:
            let message = (try? APIClient.decoder.decode(ApiResponse<EmptyData>.self, from: data))?.message
            throw APIError.server(status: statusCode, message: message)
        }
    }

    // MARK: - Private helpers

    /// Wraps `URLSession.shared.data(for:)` and maps network errors to `APIError.transport`.
    private func performDataTask(_ urlRequest: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await URLSession.shared.data(for: urlRequest)
        } catch {
            throw APIError.transport(error)
        }
    }

    /// Builds a `URLRequest` for the given endpoint and optional body.
    private func buildRequest(_ endpoint: Endpoint, body: (any Encodable)?) throws -> URLRequest {
        // 1. Build URL — append path directly via URLComponents to avoid appendingPathComponent
        //    stripping base path segments when endpoint.path starts with "/".
        var urlComponents = URLComponents(url: baseURL, resolvingAgainstBaseURL: false)
            ?? URLComponents()
        urlComponents.path = (urlComponents.path + endpoint.path)
            .replacingOccurrences(of: "//", with: "/")
        if let items = endpoint.queryItems {
            urlComponents.queryItems = items
        }

        guard let url = urlComponents.url else {
            throw APIError.transport(URLError(.badURL))
        }

        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method

        // 2. Encode body if present
        if let body {
            request.httpBody = try APIClient.encoder.encode(AnyEncodable(body))
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }

        // 3. Attach bearer token if endpoint requires authentication
        if endpoint.requiresAuth {
            if let token = KeychainHelper.read(key: "jwt_token") {
                request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
            }
        }

        return request
    }

    /// Decodes `ApiResponse<T>` and unwraps `.data`, throwing on nil data.
    private func decode<T: Decodable>(data: Data, statusCode: Int) throws -> T {
        do {
            let envelope = try APIClient.decoder.decode(ApiResponse<T>.self, from: data)
            guard let payload = envelope.data else {
                throw APIError.server(status: statusCode, message: envelope.message)
            }
            return payload
        } catch let apiError as APIError {
            throw apiError
        } catch {
            throw APIError.decoding(error)
        }
    }

    /// Performs a single token-refresh cycle and replays the original request once.
    ///
    /// The original `body` is forwarded to the retry so that POST/PUT requests with
    /// payloads are replayed correctly after the token is refreshed.
    private func refreshAndRetry<T: Decodable>(endpoint: Endpoint,
                                               body: (any Encodable)?) async throws -> T {
        // Guard against concurrent refresh attempts inside the actor
        guard !isRefreshing else { throw APIError.sessionExpired }
        isRefreshing = true
        defer { isRefreshing = false }

        // Read the stored refresh token
        guard let storedRefreshToken = KeychainHelper.read(key: "refresh_token") else {
            throw APIError.sessionExpired
        }

        // Perform the refresh request (does NOT go through `request<T>` to avoid retry loops)
        let refreshBody = RefreshRequest(refreshToken: storedRefreshToken)
        let refreshURLRequest = try buildRequest(.refresh, body: refreshBody)
        let (refreshData, refreshResponse) = try await {
            do { return try await URLSession.shared.data(for: refreshURLRequest) }
            catch let urlError as URLError { throw APIError.transport(urlError) }
            catch { throw APIError.sessionExpired }
        }()

        let refreshStatus = (refreshResponse as? HTTPURLResponse)?.statusCode ?? 0
        guard (200...299).contains(refreshStatus) else { throw APIError.sessionExpired }

        let authResponse: AuthResponse
        do {
            authResponse = try decode(data: refreshData, statusCode: refreshStatus)
        } catch {
            throw APIError.sessionExpired
        }

        // Persist the new tokens
        KeychainHelper.write(key: "jwt_token",     value: authResponse.accessToken)
        KeychainHelper.write(key: "refresh_token", value: authResponse.refreshToken)

        // Rebuild the original request (now picks up the new access token) and execute once
        let retryRequest = try buildRequest(endpoint, body: body)
        let (retryData, retryResponse) = try await performDataTask(retryRequest)
        let retryStatus = (retryResponse as? HTTPURLResponse)?.statusCode ?? 0

        guard (200...299).contains(retryStatus) else {
            if retryStatus == 401 { throw APIError.sessionExpired }
            let message = (try? APIClient.decoder.decode(ApiResponse<EmptyData>.self,
                                                         from: retryData))?.message
            throw APIError.server(status: retryStatus, message: message)
        }

        return try decode(data: retryData, statusCode: retryStatus)
    }
}

// MARK: - Type-erased Encodable wrapper

/// Bridges `any Encodable` to `JSONEncoder.encode(_:)`, which requires a concrete generic type.
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void

    init(_ value: any Encodable) {
        _encode = value.encode(to:)
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

// MARK: - Sentinel for decoding error envelopes

/// Used only to decode the `message` field from error responses that carry no typed data payload.
private struct EmptyData: Decodable {}

// MARK: - ISO-8601 formatters (com e sem frações de segundo)

private enum ISO8601Formatters {
    static let fractional: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return f
    }()
    static let plain: ISO8601DateFormatter = {
        let f = ISO8601DateFormatter()
        f.formatOptions = [.withInternetDateTime]
        return f
    }()
}
