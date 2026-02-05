import SwiftUI

struct FavoritesView: View {

    @StateObject var vm: FavoritesViewModel
    @State private var showFilters = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.items) { fav in
                    FavoriteRow(
                        fav: fav,
                        onRemove: { Task { await vm.removeFavorite(fav: fav) } },
                        onAddToCart: { vm.addToCart(fav: fav) }
                    )
                    .onAppear { Task { await vm.loadMoreIfNeeded(current: fav) } }
                }

                if vm.isLoading {
                    HStack { Spacer(); ProgressView(); Spacer() }
                }
            }
            .navigationTitle("Favoritos")
            .toolbar {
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
                FavoritesFiltersSheet(
                    search: $vm.search,
                    inStock: $vm.inStock,
                    limit: $vm.limit,
                    onApply: { showFilters = false; Task { await vm.refresh() } },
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
}

private struct FavoriteRow: View {
    let fav: FavoriteDto
    let onRemove: () -> Void
    let onAddToCart: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(fav.product?.name ?? "Producto")
                .font(.headline)

            HStack(spacing: 10) {
                Text("Lote: \(fav.lotNumber ?? "—")")
                Text("Stock: \(fav.stock ?? 0)")
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)

            HStack {
                Text(String(format: "$%.2f", fav.price ?? 0))
                    .font(.subheadline)
                    .fontWeight(.semibold)

                Spacer()

                Button(role: .destructive, action: onRemove) {
                    Image(systemName: "trash")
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

private struct FavoritesFiltersSheet: View {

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
