import Foundation

@MainActor
final class FavoritesViewModel: ObservableObject {

    private let repo: FavoritesRepository
    private let cart: CartStore

    init(repo: FavoritesRepository, cart: CartStore) {
        self.repo = repo
        self.cart = cart
    }

    @Published var items: [FavoriteDto] = []
    @Published var isLoading = false
    @Published var alert: AlertItem?

    @Published var search: String = ""
    @Published var inStock: Bool = false
    @Published var limit: Int = 20

    private var page = 1
    private var hasNext = true

    func refresh() async {
        page = 1
        hasNext = true
        items.removeAll()
        await loadMoreIfNeeded(current: nil, force: true)
    }

    func loadMoreIfNeeded(current: FavoriteDto?, force: Bool = false) async {
        guard !isLoading else { return }
        if !force {
            guard hasNext else { return }
            if let current {
                guard items.last?.id == current.id else { return }
            }
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let res = try await repo.listFavorites(
                page: page,
                limit: limit,
                search: search.isEmpty ? nil : search,
                inStock: inStock ? true : nil
            )

            let newItems = res.data ?? []
            if page == 1 { items = newItems }
            else { items.append(contentsOf: newItems) }

            hasNext = res.meta?.hasNext ?? false
            page += 1
        } catch {
            alert = AlertItem(title: "Error", message: error.localizedDescription)
        }
    }

    func removeFavorite(fav: FavoriteDto) async {
        guard let lotId = fav.productSupplierLotId else { return }
        do {
            _ = try await repo.deleteFavorite(lotId: lotId)
            await refresh()
        } catch {
            alert = AlertItem(title: "Favoritos", message: error.localizedDescription)
        }
    }

    func addToCart(fav: FavoriteDto) {
        guard let lotId = fav.productSupplierLotId else { return }
        let name = fav.product?.name ?? "Producto"
        let price = fav.price ?? 0
        cart.add(lotId: lotId, name: name, price: price, qty: 1)
    }
}
