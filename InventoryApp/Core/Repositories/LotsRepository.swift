import Foundation

final class LotsRepository {

    func listLots(
        page: Int,
        limit: Int,
        productId: String? = nil,
        supplierId: String? = nil,
        search: String? = nil,
        inStock: Bool? = nil,
        sortBy: String? = "createdat",
        sortDir: String? = "desc"
    ) async throws -> ApiResponse<[LotDto]> {

        var q: [URLQueryItem] = [
            .init(name: "page", value: String(page)),
            .init(name: "limit", value: String(limit))
        ]

        func add(_ name: String, _ value: String?) {
            if let v = value, !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                q.append(.init(name: name, value: v))
            }
        }

        add("productId", productId)
        add("supplierId", supplierId)
        add("search", search)
        if let inStock { q.append(.init(name: "inStock", value: inStock ? "true" : "false")) }
        add("sortBy", sortBy)
        add("sortDir", sortDir)

        return try await APIClient.shared.request(
            "api/lots",
            method: .GET,
            query: q
        )
    }
}
