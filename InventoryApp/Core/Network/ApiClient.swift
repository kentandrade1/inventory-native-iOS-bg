import Foundation

enum HTTPMethod: String {
    case GET, POST, PUT, DELETE
}

enum ApiError: Error, LocalizedError {
    case message(String)

    var errorDescription: String? {
        switch self {
        case .message(let msg): return msg
        }
    }
}

final class APIClient {
    static let shared = APIClient()

    var tokenProvider: (() -> String?)?

    /// ✅ callback global para cuando el backend responda 401
    var onUnauthorized: (() -> Void)?

    private let baseURL = URL(string: "http://192.168.100.67:5242")!

    /// ✅ Request normal: decodifica JSON a un Decodable
    func request<T: Decodable>(
        _ path: String,
        method: HTTPMethod,
        query: [URLQueryItem]? = nil,
        body: Encodable? = nil
    ) async throws -> T {

        let cleanPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        var url = baseURL
        url.appendPathComponent(cleanPath)

        var comps = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        if let query { comps.queryItems = query }

        var req = URLRequest(url: comps.url!)
        req.httpMethod = method.rawValue
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        if let token = tokenProvider?(), !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (data, resp) = try await URLSession.shared.data(for: req)

        guard let http = resp as? HTTPURLResponse else {
            throw ApiError.message("Respuesta inválida del servidor")
        }

        // ✅ si es 401 => logout global + error
        if http.statusCode == 401 {
            onUnauthorized?()
            throw ApiError.message("401: sesión expirada o token inválido")
        }

        if !(200...299).contains(http.statusCode) {
            throw ApiError.message("HTTP \(http.statusCode)")
        }

        return try JSONDecoder().decode(T.self, from: data)
    }

    /// ✅ Request sin contenido: ideal para DELETE/204 o respuestas no-JSON
    func requestNoContent(
        _ path: String,
        method: HTTPMethod,
        query: [URLQueryItem]? = nil,
        body: Encodable? = nil
    ) async throws {

        let cleanPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        var url = baseURL
        url.appendPathComponent(cleanPath)

        var comps = URLComponents(url: url, resolvingAgainstBaseURL: false)!
        if let query { comps.queryItems = query }

        var req = URLRequest(url: comps.url!)
        req.httpMethod = method.rawValue
        req.setValue("application/json", forHTTPHeaderField: "Accept")

        if let body {
            req.setValue("application/json", forHTTPHeaderField: "Content-Type")
            req.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }

        if let token = tokenProvider?(), !token.isEmpty {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let (_, resp) = try await URLSession.shared.data(for: req)

        guard let http = resp as? HTTPURLResponse else {
            throw ApiError.message("Respuesta inválida del servidor")
        }

        if http.statusCode == 401 {
            onUnauthorized?()
            throw ApiError.message("401: sesión expirada o token inválido")
        }

        if !(200...299).contains(http.statusCode) {
            throw ApiError.message("HTTP \(http.statusCode)")
        }
    }
}

/// Helper para poder encodear Encodable en runtime
struct AnyEncodable: Encodable {
    private let encodeFunc: (Encoder) throws -> Void
    init(_ wrapped: Encodable) { self.encodeFunc = wrapped.encode }
    func encode(to encoder: Encoder) throws { try encodeFunc(encoder) }
}
