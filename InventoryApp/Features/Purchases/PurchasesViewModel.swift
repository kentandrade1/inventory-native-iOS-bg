import Foundation

@MainActor
final class PurchasesViewModel: ObservableObject {

    private let repo: PurchasesRepository

    init(repo: PurchasesRepository) {
        self.repo = repo
    }

    @Published var items: [PurchaseDto] = []
    @Published var isLoading = false
    @Published var alert: AlertItem?

    // filtros
    @Published var status: String = ""   // CREATED, etc
    @Published var limit: Int = 20

    private var page = 1
    private var hasNext = true

    func refresh() async {
        page = 1
        hasNext = true
        items.removeAll()
        await loadMoreIfNeeded(current: nil, force: true)
    }

    func loadMoreIfNeeded(current: PurchaseDto?, force: Bool = false) async {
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
            let res = try await repo.listPurchases(
                page: page,
                limit: limit,
                status: status.isEmpty ? nil : status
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
}
