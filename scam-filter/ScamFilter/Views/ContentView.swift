import SwiftUI

struct ContentView: View {
    @AppStorage("hasCompletedOnboarding", store: SharedDefaults.store)
    private var hasCompletedOnboarding = false

    var body: some View {
        if hasCompletedOnboarding {
            MainTabView()
        } else {
            OnboardingView()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(StatsViewModel())
}
