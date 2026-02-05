import Foundation

final class AuthRepository {
    private let tokenStore: TokenStore

    init(tokenStore: TokenStore) {
        self.tokenStore = tokenStore

        // ✅ para que APIClient pueda leer el token automáticamente
        APIClient.shared.tokenProvider = { [weak tokenStore] in
            tokenStore?.getToken()
        }
    }

    // endpoint login
    func login(email: String, password: String) async throws {
        let res: ApiResponse<LoginData> = try await APIClient.shared.request(
            "/api/auth/login",
            method: .POST, // ✅ antes "POST"
            body: LoginRequest(email: email, password: password)
        )

        guard res.success else {
            throw ApiError.message(res.message ?? "Login falló")
        }

        let token = res.data?.token
        tokenStore.saveToken(token)
    }

    func restoreSession() -> Bool {
        let token = tokenStore.getToken()
        return !(token?.isEmpty ?? true)
    }

    func logout() {
        tokenStore.saveToken(nil)
    }
}
