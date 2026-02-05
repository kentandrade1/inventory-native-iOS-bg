import SwiftUI

struct HomeTabsView: View {
    let onLogout: () -> Void

    @State private var showLogoutConfirm = false

    var body: some View {
        TabView {
            NavigationStack {
                VStack(spacing: 12) {
                    Text("Productos (pendiente)")

                    // (Opcional) botón dentro del contenido
                    Button("Cerrar sesión") {
                        showLogoutConfirm = true
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .navigationTitle("Productos")
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            showLogoutConfirm = true
                        } label: {
                            Image(systemName: "rectangle.portrait.and.arrow.right")
                        }
                        .tint(.pink)
                        .accessibilityLabel("Cerrar sesión")
                    }
                }
                .alert("Cerrar sesión", isPresented: $showLogoutConfirm) {
                    Button("Cancelar", role: .cancel) {}
                    Button("Salir", role: .destructive) {
                        onLogout()
                    }
                } message: {
                    Text("¿Seguro que quieres salir?")
                }
            }
            .tabItem { Label("Productos", systemImage: "shippingbox") }

            NavigationStack {
                Text("Favoritos (pendiente)")
                    .padding()
                    .navigationTitle("Favoritos")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showLogoutConfirm = true } label: {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                            }
                            .tint(.pink)
                        }
                    }
                    .alert("Cerrar sesión", isPresented: $showLogoutConfirm) {
                        Button("Cancelar", role: .cancel) {}
                        Button("Salir", role: .destructive) { onLogout() }
                    } message: {
                        Text("¿Seguro que quieres salir?")
                    }
            }
            .tabItem { Label("Favoritos", systemImage: "heart") }

            NavigationStack {
                Text("Carrito (pendiente)")
                    .padding()
                    .navigationTitle("Carrito")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showLogoutConfirm = true } label: {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                            }
                            .tint(.pink)
                        }
                    }
                    .alert("Cerrar sesión", isPresented: $showLogoutConfirm) {
                        Button("Cancelar", role: .cancel) {}
                        Button("Salir", role: .destructive) { onLogout() }
                    } message: {
                        Text("¿Seguro que quieres salir?")
                    }
            }
            .tabItem { Label("Carrito", systemImage: "cart") }

            NavigationStack {
                Text("Compras (pendiente)")
                    .padding()
                    .navigationTitle("Compras")
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { showLogoutConfirm = true } label: {
                                Image(systemName: "rectangle.portrait.and.arrow.right")
                            }
                            .tint(.pink)
                        }
                    }
                    .alert("Cerrar sesión", isPresented: $showLogoutConfirm) {
                        Button("Cancelar", role: .cancel) {}
                        Button("Salir", role: .destructive) { onLogout() }
                    } message: {
                        Text("¿Seguro que quieres salir?")
                    }
            }
            .tabItem { Label("Compras", systemImage: "list.bullet") }
        }
    }
}
