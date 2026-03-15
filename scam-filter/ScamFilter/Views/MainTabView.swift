import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            StatsView()
                .tabItem {
                    Label("Dashboard", systemImage: "chart.bar")
                }

            SetupInstructionsView()
                .tabItem {
                    Label("Setup", systemImage: "gearshape")
                }

            PrivacyView()
                .tabItem {
                    Label("Privacy", systemImage: "lock.shield")
                }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(StatsViewModel())
}
