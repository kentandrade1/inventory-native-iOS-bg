import Foundation

struct CartItem: Identifiable, Hashable {
    let id: String              // lotId
    let name: String
    let price: Double
    var qty: Int
}

final class CartStore: ObservableObject {

    @Published private(set) var items: [CartItem] = []

    var totalCount: Int { items.reduce(0) { $0 + $1.qty } }
    var totalPrice: Double { items.reduce(0) { $0 + (Double($1.qty) * $1.price) } }

    func add(lotId: String, name: String, price: Double, qty: Int = 1) {
        if let i = items.firstIndex(where: { $0.id == lotId }) {
            items[i].qty += qty
        } else {
            items.append(.init(id: lotId, name: name, price: price, qty: qty))
        }
    }

    func dec(lotId: String) {
        guard let i = items.firstIndex(where: { $0.id == lotId }) else { return }
        items[i].qty -= 1
        if items[i].qty <= 0 { items.remove(at: i) }
    }

    func clear() { items.removeAll() }

    func toPurchaseItems() -> [CreatePurchaseItem] {
        items.map { CreatePurchaseItem(productSupplierLotId: $0.id, quantity: $0.qty) }
    }
}
