import SwiftUI

struct CartView: View {

    @ObservedObject var cart: CartStore
    private let purchasesRepo = PurchasesRepository()

    @State private var isCreating = false
    @State private var alert: AlertItem?

    var body: some View {
        NavigationStack {
            List {
                if cart.items.isEmpty {
                    Text("Tu carrito está vacío.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(cart.items) { item in
                        HStack {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(item.name).font(.headline)
                                Text(String(format: "$%.2f c/u", item.price))
                                    .font(.footnote).foregroundStyle(.secondary)
                            }

                            Spacer()

                            HStack(spacing: 10) {
                                Button { cart.dec(lotId: item.id) } label: {
                                    Image(systemName: "minus.circle")
                                }

                                Text("\(item.qty)")
                                    .frame(minWidth: 24)

                                Button { cart.add(lotId: item.id, name: item.name, price: item.price, qty: 1) } label: {
                                    Image(systemName: "plus.circle")
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Section {
                        HStack {
                            Text("Total")
                            Spacer()
                            Text(String(format: "$%.2f", cart.totalPrice))
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            .navigationTitle("Carrito")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Vaciar") { cart.clear() }
                        .disabled(cart.items.isEmpty || isCreating)
                }
            }
            .safeAreaInset(edge: .bottom) {
                Button {
                    Task { await createPurchase() }
                } label: {
                    ZStack {
                        if isCreating {
                            ProgressView().tint(.white)
                        } else {
                            Text("Finalizar compra")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                }
                .buttonStyle(.borderedProminent)
                .padding()
                .disabled(cart.items.isEmpty || isCreating)
            }
            .alert(item: $alert) { a in
                Alert(title: Text(a.title), message: Text(a.message), dismissButton: .default(Text("OK")))
            }
        }
    }

    private func createPurchase() async {
        guard !cart.items.isEmpty else { return }
        isCreating = true
        defer { isCreating = false }

        do {
            let body = CreatePurchaseRequest(items: cart.toPurchaseItems())

            // Si tu API devuelve PurchaseDto directo, perfecto.
            // Si devuelve lista o algo distinto, me avisas y lo ajustamos.
            let res: ApiResponse<PurchaseDto> = try await APIClient.shared.request(
                "api/purchases",
                method: .POST,
                body: body
            )

            let id = res.data?.id ?? ""
            cart.clear()
            alert = AlertItem(title: "Compra creada", message: "Listo ✅ \(id)")
        } catch {
            alert = AlertItem(title: "Error", message: error.localizedDescription)
        }
    }
}
