import SwiftUI

struct PurchasesView: View {

    @StateObject var vm: PurchasesViewModel
    @State private var showFilters = false

    var body: some View {
        NavigationStack {
            List {
                ForEach(vm.items) { p in
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Compra")
                                .font(.headline)
                            Spacer()
                            Text(p.status ?? "—")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }

                        HStack {
                            Text("Items: \(p.itemsCount ?? 0)")
                            Spacer()
                            Text(String(format: "$%.2f", p.total ?? 0))
                                .fontWeight(.semibold)
                        }
                        .font(.subheadline)

                        Text(p.createdAt ?? "")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 6)
                    .onAppear { Task { await vm.loadMoreIfNeeded(current: p) } }
                }

                if vm.isLoading {
                    HStack { Spacer(); ProgressView(); Spacer() }
                }
            }
            .navigationTitle("Compras")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showFilters = true } label: {
                        Image(systemName: "line.3.horizontal.decrease.circle")
                    }
                }
            }
            .refreshable { await vm.refresh() }
            .task { await vm.refresh() }
            .sheet(isPresented: $showFilters) {
                PurchasesFiltersSheet(
                    status: $vm.status,
                    limit: $vm.limit,
                    onApply: { showFilters = false; Task { await vm.refresh() } },
                    onClear: {
                        vm.status = ""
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

private struct PurchasesFiltersSheet: View {

    @Binding var status: String
    @Binding var limit: Int

    let onApply: () -> Void
    let onClear: () -> Void

    @State private var openMain = true
    @State private var openPaging = true

    var body: some View {
        NavigationStack {
            Form {
                DisclosureGroup("Estado", isExpanded: $openMain) {
                    TextField("CREATED / ...", text: $status)
                        .textInputAutocapitalization(.characters)
                }
                DisclosureGroup("Paginación", isExpanded: $openPaging) {
                    Stepper("Límite: \(limit)", value: $limit, in: 5...50, step: 5)
                }
            }
            .navigationTitle("Filtros")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Limpiar", action: onClear) }
                ToolbarItem(placement: .topBarTrailing) { Button("Aplicar", action: onApply).fontWeight(.semibold) }
            }
        }
    }
}
