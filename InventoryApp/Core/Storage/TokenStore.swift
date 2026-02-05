import Foundation

final class TokenStore {
    private let key = "auth_token"

    func saveToken(_ token: String?) {
        if let token, !token.isEmpty {
            UserDefaults.standard.set(token, forKey: key)
        } else {
            UserDefaults.standard.removeObject(forKey: key)
        }

        // ✅ avisa a la app que cambió el token
        NotificationCenter.default.post(name: .tokenChanged, object: nil)
    }

    func getToken() -> String? {
        UserDefaults.standard.string(forKey: key)
    }

    func clear() {
        UserDefaults.standard.removeObject(forKey: key)
        NotificationCenter.default.post(name: .tokenChanged, object: nil)
    }
}
