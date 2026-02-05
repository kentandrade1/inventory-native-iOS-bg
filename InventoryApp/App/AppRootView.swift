import SwiftUI

struct AppRootView: View {

    let tokenStore: TokenStore

    @StateObject private var cart = CartStore()

    // ✅ VM de login (si ya tienes uno creado fuera, ajústalo)
    @StateObject private var loginVM: LoginViewModel

    // repos
    private let lotsRepo = LotsRepository()
    private let favRepo = FavoritesRepository()
    private let purchasesRepo = PurchasesRepository()

    // viewmodels
    @StateObject private var lotsVM: LotsViewModel
    @StateObject private var favVM: FavoritesViewModel
    @StateObject private var purVM: PurchasesViewModel

    // ✅ sesión
    @State private var checkedSession = false
    @State private var isLoggedIn = false
    @State private var tokenText: String? = nil

    // ✅ para forzar refresh de tabs al loguear/desloguear
    @State private var refreshKey = UUID()

    init(tokenStore: TokenStore) {
        self.tokenStore = tokenStore

        // cart
        let cart = CartStore()
        _cart = StateObject(wrappedValue: cart)

        // repos
        let lotsRepo = LotsRepository()
        let favRepo = FavoritesRepository()
        let purchasesRepo = PurchasesRepository()

        // vms
        _lotsVM = StateObject(wrappedValue: LotsViewModel(repo: lotsRepo, favRepo: favRepo, cart: cart))
        _favVM  = StateObject(wrappedValue: FavoritesViewModel(repo: favRepo, cart: cart))
        _purVM  = StateObject(wrappedValue: PurchasesViewModel(repo: purchasesRepo))

        // login vm (usa tu AuthRepository real)
        let authRepo = AuthRepository(tokenStore: tokenStore)
        _loginVM = StateObject(wrappedValue: LoginViewModel(authRepo: authRepo))

        // ✅ IMPORTANTÍSIMO: tokenProvider global para TODAS las requests
        APIClient.shared.tokenProvider = { tokenStore.getToken() }

        // ✅ si APIClient detecta 401, forzar logout
        APIClient.shared.onUnauthorized = {
            DispatchQueue.main.async {
                NotificationCenter.default.post(name: .forceLogout, object: nil)
            }
        }
    }

    var body: some View {
        Group {
            if !checkedSession {
                ProgressView("Cargando…")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !isLoggedIn {
                // ✅ Login
                LoginView(vm: loginVM) {
                    // onSuccess
                    syncSessionState()
                    refreshKey = UUID()
                }
            } else {
                // ✅ Tabs (ya logueado)
                tabs
                    .id(refreshKey)
            }
        }
        .onAppear {
            syncSessionState()
            checkedSession = true
        }
        .onReceive(NotificationCenter.default.publisher(for: .tokenChanged)) { _ in
            syncSessionState()
        }
        .onReceive(NotificationCenter.default.publisher(for: .forceLogout)) { _ in
            doLogout()
        }
    }

    private var tabs: some View {
        TabView {
            LotsView(
                vm: lotsVM,
                token: tokenText,
                onLogout: { doLogout() }
            )
            .tabItem { Label("Lotes", systemImage: "shippingbox") }

            FavoritesView(vm: favVM)
                .tabItem { Label("Favoritos", systemImage: "heart") }

            PurchasesView(vm: purVM)
                .tabItem { Label("Compras", systemImage: "doc.plaintext") }

            CartView(cart: cart)
                .tabItem { Label("Carrito", systemImage: "cart") }
                .badge(cart.totalCount)
        }
    }

    private func syncSessionState() {
        let t = tokenStore.getToken()
        tokenText = t
        isLoggedIn = !(t?.isEmpty ?? true)
    }

    private func doLogout() {
        tokenStore.clear()
        cart.clear()
        isLoggedIn = false
        tokenText = nil
        refreshKey = UUID()
    }
}
