import SwiftUI
import SwiftData

@main
struct PiggerApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(LocalDataManager.shared.container)
    }
}
