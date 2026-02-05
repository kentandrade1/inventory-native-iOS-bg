import SwiftUI

struct LotsView: View {

    @StateObject var vm: LotsViewModel

    /// ✅ token para mostrar cuando no hay items
    let token: String?

    /// ✅ cerrar sesión (lo manejas en AppRootView)
    let onLogout: () -> Void

    @State private var showFilters = false

    // estado local de favoritos (simple): guardamos lotIds marcados para UI inmediata
    @State private var favSet: Set<String> = []

    var body: some View {
        NavigationStack {
            Group {
                // ✅ EMPTY STATE cuando NO hay productos y NO está cargando
                if vm.items.isEmpty && !vm.isLoading {
                    emptyState
                } else {
                    lotsList
                }
            }
            .navigationTitle("Lotes")
            .toolbar {
                // si quieres, puedes dejar filtros incluso en emptyState
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showFilters = true
                    } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .refreshable { await vm.refresh() }
            .task { await vm.refresh() }
            .sheet(isPresented: $showFilters) {
                LotsFiltersSheet(
                    search: $vm.search,
                    inStock: $vm.inStock,
                    limit: $vm.limit,
                    onApply: {
                        showFilters = false
                        Task { await vm.refresh() }
                    },
                    onClear: {
                        vm.search = ""
                        vm.inStock = false
                        vm.limit = 20
                        showFilters = false
                        Task { await vm.refresh() }
                    }
                )
                .presentationDetents([.medium, .large])
            }
            .alert(item: $vm.alert) { a in
                Alert(title: Text(a.title), message: Text(a.message), dismissButton: .default(Text("OK")))
            }
        }
    }

    // MARK: - Lista normal
    private var lotsList: some View {
        List {
            ForEach(vm.items) { lot in
                LotRow(
                    lot: lot,
                    isFavorite: favSet.contains(lot.id),
                    onToggleFav: {
                        let nowFav = favSet.contains(lot.id)
                        if nowFav { favSet.remove(lot.id) } else { favSet.insert(lot.id) }
                        Task { await vm.toggleFavorite(lot: lot, isFav: nowFav) }
                    },
                    onAddToCart: { vm.addToCart(lot: lot) }
                )
                .onAppear { Task { await vm.loadMoreIfNeeded(current: lot) } }
            }

            if vm.isLoading {
                HStack { Spacer(); ProgressView(); Spacer() }
            }
        }
    }

    // MARK: - Empty State
    private var emptyState: some View {
        VStack(spacing: 14) {
            Image(systemName: "shippingbox")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(.secondary)

            Text("No hay productos para mostrar")
                .font(.title3)
                .fontWeight(.semibold)

            Text("Revisa filtros, conexión o sesión.")
                .foregroundStyle(.secondary)

            tokenCard

            VStack(spacing: 10) {
                Button {
                    Task { await vm.refresh() }
                } label: {
                    Label("Reintentar", systemImage: "arrow.clockwise")
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                }
                .buttonStyle(.borderedProminent)

                Button(role: .destructive) {
                    onLogout()
                } label: {
                    Label("Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right")
                        .frame(maxWidth: .infinity)
                        .frame(height: 46)
                }
                .buttonStyle(.bordered)
            }
            .padding(.top, 6)

            Spacer()
        }
        .padding(16)
    }

    private var tokenCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Token actual")
                .font(.footnote)
                .foregroundStyle(.secondary)

            HStack(alignment: .top, spacing: 10) {
                Text(token ?? "—")
                    .font(.system(.footnote, design: .monospaced))
                    .textSelection(.enabled)
                    .lineLimit(3)
                    .frame(maxWidth: .infinity, alignment: .leading)

                Button {
                    UIPasteboard.general.string = token ?? ""
                } label: {
                    Image(systemName: "doc.on.doc")
                }
                .buttonStyle(.borderless)
                .disabled((token ?? "").isEmpty)
            }
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.black.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.black.opacity(0.08), lineWidth: 1)
        )
        .padding(.top, 8)
    }
}

private struct LotRow: View {
    let lot: LotDto
    let isFavorite: Bool
    let onToggleFav: () -> Void
    let onAddToCart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(lot.product?.name ?? "Producto")
                .font(.headline)

            HStack(spacing: 10) {
                Text("Lote: \(lot.lotNumber ?? "—")")
                Text("Stock: \(lot.stock ?? 0)")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack {
                Text(String(format: "$%.2f", lot.price ?? 0))
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Spacer()

                Button(action: onToggleFav) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .foregroundStyle(isFavorite ? .pink : .secondary)
                }
                .buttonStyle(.plain)

                Button(action: onAddToCart) {
                    Label("Carrito", systemImage: "cart.badge.plus")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding(.vertical, 6)
    }
}

private struct LotsFiltersSheet: View {

    @Binding var search: String
    @Binding var inStock: Bool
    @Binding var limit: Int

    let onApply: () -> Void
    let onClear: () -> Void

    @State private var openMain = true
    @State private var openPaging = true

    var body: some View {
        NavigationStack {
            Form {
                DisclosureGroup("Búsqueda", isExpanded: $openMain) {
                    TextField("Buscar…", text: $search)
                    Toggle("Solo con stock", isOn: $inStock)
                }

                DisclosureGroup("Paginación", isExpanded: $openPaging) {
                    Stepper("Límite: \(limit)", value: $limit, in: 5...50, step: 5)
                }
            }
            .navigationTitle("Filtros")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Limpiar", action: onClear)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Aplicar", action: onApply).fontWeight(.semibold)
                }
            }
        }
    }
}
