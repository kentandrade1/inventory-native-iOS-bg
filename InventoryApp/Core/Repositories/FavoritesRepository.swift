import Foundation

final class FavoritesRepository {

    func listFavorites(
        page: Int,
        limit: Int,
        search: String? = nil,
        inStock: Bool? = nil,
        sortBy: String? = "createdat",
        sortDir: String? = "desc"
    ) async throws -> ApiResponse<[FavoriteDto]> {

        var q: [URLQueryItem] = [
            .init(name: "page", value: String(page)),
            .init(name: "limit", value: String(limit))
        ]

        func add(_ name: String, _ value: String?) {
            if let v = value, !v.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                q.append(.init(name: name, value: v))
            }
        }

        add("search", search)
        if let inStock { q.append(.init(name: "inStock", value: inStock ? "true" : "false")) }
        add("sortBy", sortBy)
        add("sortDir", sortDir)

        return try await APIClient.shared.request(
            "api/favorites",
            method: .GET,
            query: q
        )
    }

    func addFavorite(lotId: String) async throws -> ApiResponse<FavoriteDto> {
        let body = AddFavoriteRequest(productSupplierLotId: lotId)
        return try await APIClient.shared.request("api/favorites", method: .POST, body: body)
    }

    // ✅ se elimina enviando el lotId (no favoriteId)
    func deleteFavorite(lotId: String) async throws {
        try await APIClient.shared.requestNoContent("api/favorites/\(lotId)", method: .DELETE)
    }

}
