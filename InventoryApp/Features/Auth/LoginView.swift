import SwiftUI

struct LoginView: View {
    @ObservedObject var vm: LoginViewModel
    let onSuccess: () -> Void

    // 🎨 Paleta blanco + magenta
    private let magenta = Color(red: 0.86, green: 0.10, blue: 0.55) // puedes ajustar
    private let bgTop = Color.white
    private let bgBottom = Color(red: 0.98, green: 0.94, blue: 0.98)

    // ✅ mostrar/ocultar contraseña
    @State private var showPassword: Bool = false

    var body: some View {
        ZStack {
            // Fondo suave
            LinearGradient(
                colors: [bgTop, bgBottom],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                header
                card
                footerHint
            }
            .padding(16)
            .frame(maxWidth: 520) // se ve bien en iPad también
        }
        .alert(vm.alertTitle, isPresented: $vm.showAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(vm.alertMessage)
        }
        .onChange(of: vm.success) { _, ok in
            if ok { onSuccess() }
        }
    }

    private var header: some View {
        VStack(spacing: 8) {
            ZStack {
                Circle()
                    .fill(magenta.opacity(0.12))
                    .frame(width: 82, height: 82)

                Image(systemName: "shippingbox.fill")
                    .font(.system(size: 34, weight: .semibold))
                    .foregroundStyle(magenta)
            }

            Text("InventoryApp")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(.black)

            Text("Inicia sesión para continuar")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.black.opacity(0.55))
        }
        .padding(.top, 10)
    }

    private var card: some View {
        VStack(spacing: 14) {
            field(
                title: "Correo",
                systemImage: "envelope.fill",
                placeholder: "correo@ejemplo.com",
                text: $vm.email,
                isSecure: false
            )

            field(
                title: "Contraseña",
                systemImage: "lock.fill",
                placeholder: "••••••••",
                text: $vm.password,
                isSecure: true
            )

            Button {
                vm.submit()
            } label: {
                ZStack {
                    if vm.isLoading {
                        ProgressView()
                            .tint(.white)
                    } else {
                        Text("Entrar")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 50)
                .background(
                    LinearGradient(
                        colors: [magenta, magenta.opacity(0.78)],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .shadow(color: magenta.opacity(0.25), radius: 12, x: 0, y: 6)
            }
            .disabled(vm.isLoading)
            .opacity(vm.isLoading ? 0.85 : 1)
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.10), radius: 18, x: 0, y: 10)
        .padding(.top, 8)
    }

    private var footerHint: some View {
        Text("Si tienes problemas para ingresar, revisa tu conexión o credenciales.")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .multilineTextAlignment(.center)
            .padding(.top, 2)
    }

    // MARK: - Field UI
    private func field(
        title: String,
        systemImage: String,
        placeholder: String,
        text: Binding<String>,
        isSecure: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(.black.opacity(0.75))

            HStack(spacing: 10) {
                Image(systemName: systemImage)
                    .foregroundStyle(magenta)
                    .frame(width: 18)

                if isSecure {
                    // ✅ alterna entre SecureField y TextField
                    Group {
                        if showPassword {
                            TextField(placeholder, text: text)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .foregroundStyle(.black)
                                .tint(magenta)
                        } else {
                            SecureField(placeholder, text: text)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                                .foregroundStyle(.black)
                                .tint(magenta)
                        }
                    }

                    // ✅ botón ojo
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                            .foregroundStyle(Color.black.opacity(0.55))
                            .padding(.leading, 6)
                    }
                    .buttonStyle(.plain)

                } else {
                    TextField(placeholder, text: text)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled(true)
                        .foregroundStyle(.black)
                        .tint(magenta)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.black.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.black.opacity(0.10), lineWidth: 1)
            )
        }
    }
}
