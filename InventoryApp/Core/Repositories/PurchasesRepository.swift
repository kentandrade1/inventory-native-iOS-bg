import Foundation

final class PurchasesRepository {

    func listPurchases(
        page: Int,
        limit: Int,
        status: String? = nil,
        fromDate: String? = nil,
        untilDate: String? = nil,
        userId: String? = nil,
        sortBy: String? = "createdat",
        sortDir: String? = "desc"
    ) async throws -> ApiResponse<[PurchaseDto]> {

        var q: [URLQueryItem] = [
            .init(name: "page", value: String(page)),
            .init(name: "limit", value: String(limit))
        ]

        func add(_ name: String, _ value: String?) {
            if let v = value, !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                q.append(.init(name: name, value: v))
            }
        }

        add("status", status)
        add("fromDate", fromDate)
        add("untilDate", untilDate)
        add("userId", userId)
        add("sortBy", sortBy)
        add("sortDir", sortDir)

        return try await APIClient.shared.request("/api/purchases", method: .GET, query: q)
    }

    func createPurchase(items: [CreatePurchaseItem]) async throws -> ApiResponse<PurchaseDto> {
        let body = CreatePurchaseRequest(items: items)
        return try await APIClient.shared.request("/api/purchases", method: .POST, body: body)
    }
}
