import SwiftUI

@main
struct InventoryAppApp: App {
    private let tokenStore = TokenStore()

    var body: some Scene {
        WindowGroup {
            AppRootView(tokenStore: tokenStore)
        }
    }
}
