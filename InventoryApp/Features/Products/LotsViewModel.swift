import Foundation

@MainActor
final class LotsViewModel: ObservableObject {

    private let repo: LotsRepository
    private let favRepo: FavoritesRepository
    private let cart: CartStore

    init(repo: LotsRepository, favRepo: FavoritesRepository, cart: CartStore) {
        self.repo = repo
        self.favRepo = favRepo
        self.cart = cart
    }

    @Published var items: [LotDto] = []
    @Published var isLoading = false
    @Published var alert: AlertItem?

    // filtros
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

    func loadMoreIfNeeded(current: LotDto?, force: Bool = false) async {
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
            let res = try await repo.listLots(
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

    func addToCart(lot: LotDto) {
        let name = lot.product?.name ?? "Producto"
        let price = lot.price ?? 0
        cart.add(lotId: lot.id, name: name, price: price, qty: 1)
    }

    func toggleFavorite(lot: LotDto, isFav: Bool) async {
        do {
            if isFav {
                _ = try await favRepo.deleteFavorite(lotId: lot.id)
            } else {
                _ = try await favRepo.addFavorite(lotId: lot.id)
            }
        } catch {
            alert = AlertItem(title: "Favoritos", message: error.localizedDescription)
        }
    }
}
