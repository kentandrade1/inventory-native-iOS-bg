import Foundation

// MARK: - API Envelope

struct ApiResponse<T: Decodable>: Decodable {
    let success: Bool
    let message: String?
    let data: T?
    let errors: ApiErrors?
    let meta: ApiMeta?
}

struct ApiErrors: Decodable {
    // puede venir null o estructura variable
    let raw: [String: [String]]?

    init(from decoder: Decoder) throws {
        let c = try decoder.singleValueContainer()
        self.raw = try? c.decode([String: [String]].self)
    }
}

struct ApiMeta: Decodable {
    let page: Int?
    let limit: Int?
    let total: Int?
    let totalPages: Int?
    let hasNext: Bool?
    let hasPrev: Bool?
    let filters: FiltersAny?

    struct FiltersAny: Decodable { } // no lo necesitamos tipado por ahora
}

// MARK: - Lots

struct LotDto: Decodable, Identifiable, Hashable {
    let id: String
    let productId: String?
    let supplierId: String?
    let lotNumber: String?
    let price: Double?
    let stock: Int?
    let createdAt: String?

    let product: ProductLite?
    let supplier: SupplierLite?
}

struct ProductLite: Decodable, Hashable {
    let id: String?
    let name: String?
    let description: String?
}

struct SupplierLite: Decodable, Hashable {
    let id: String?
    let name: String?
}

// MARK: - Favorites

struct FavoriteDto: Decodable, Identifiable, Hashable {
    let id: String
    let productSupplierLotId: String?
    let createdAt: String?

    let product: ProductLite?
    let supplier: SupplierLite?

    let price: Double?
    let stock: Int?
    let lotNumber: String?
    let lotCreatedAt: String?
}

struct AddFavoriteRequest: Encodable {
    let productSupplierLotId: String
}

// MARK: - Purchases

struct PurchaseDto: Decodable, Identifiable, Hashable {
    let id: String
    let status: String?
    let total: Double?
    let itemsCount: Int?
    let createdAt: String?
}

struct CreatePurchaseRequest: Encodable {
    let items: [CreatePurchaseItem]
}

struct CreatePurchaseItem: Encodable {
    let productSupplierLotId: String
    let quantity: Int
}
