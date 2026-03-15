import SwiftUI

@main
struct ScamFilterApp: App {
    @StateObject private var statsViewModel = StatsViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(statsViewModel)
        }
    }
}
