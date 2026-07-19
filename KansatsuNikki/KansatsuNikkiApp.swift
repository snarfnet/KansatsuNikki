import SwiftUI

@main
struct KansatsuNikkiApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Theme.leafDark)
        }
    }
}
