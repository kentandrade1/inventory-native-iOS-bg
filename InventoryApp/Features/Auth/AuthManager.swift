import Foundation

@MainActor
final class AuthManager: ObservableObject {
    @Published var forceLogout: Bool = false

    func triggerLogout() {
        forceLogout = true
    }

    func reset() {
        forceLogout = false
    }
}
