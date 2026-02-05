import Foundation

@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published var isLoading: Bool = false
    @Published var success: Bool = false

    // ✅ Alertas mejor manejadas
    @Published var showAlert: Bool = false
    @Published var alertTitle: String = "Error"
    @Published var alertMessage: String = ""

    private let authRepo: AuthRepository

    init(authRepo: AuthRepository) {
        self.authRepo = authRepo
    }

    private func showError(_ msg: String, title: String = "Error") {
        alertTitle = title
        alertMessage = msg
        showAlert = true
    }

    func submit() {
        success = false

        let cleanEmail = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanPass = password.trimmingCharacters(in: .whitespacesAndNewlines)

        guard !cleanEmail.isEmpty else {
            showError("Ingresa tu correo.")
            return
        }
        guard cleanEmail.contains("@") else {
            showError("El correo no parece válido.")
            return
        }
        guard !cleanPass.isEmpty else {
            showError("Ingresa tu contraseña.")
            return
        }

        isLoading = true

        Task {
            do {
                try await authRepo.login(email: cleanEmail, password: cleanPass)
                success = true
            } catch {
                // si viene ApiError.http, suele traer el body con info
                showError(error.localizedDescription)
            }
            isLoading = false
        }
    }
}
