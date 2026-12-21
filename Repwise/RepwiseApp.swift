import SwiftUI

@main
struct RepwiseApp: App {
    @StateObject private var store = RepwiseStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .preferredColorScheme(.dark)
        }
    }
}
