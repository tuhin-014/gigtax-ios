import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var profiles: [UserProfile]
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        if let profile = profiles.first, profile.onboardingCompletedAt != nil {
            MainTabView()
        } else {
            OnboardingFlowView()
        }
    }
}

struct MainTabView: View {
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                DashboardView()
            }
            .tabItem {
                Label("Home", systemImage: "house.fill")
            }
            .tag(0)

            NavigationStack {
                MileageTrackerView()
            }
            .tabItem {
                Label("Miles", systemImage: "car.fill")
            }
            .tag(1)

            NavigationStack {
                QuickAddView()
            }
            .tabItem {
                Label("Log", systemImage: "plus.circle.fill")
            }
            .tag(2)

            NavigationStack {
                TaxHubView()
            }
            .tabItem {
                Label("Taxes", systemImage: "chart.bar.fill")
            }
            .tag(3)

            NavigationStack {
                MoreView()
            }
            .tabItem {
                Label("More", systemImage: "gearshape.fill")
            }
            .tag(4)
        }
        .tint(.moneyGreen)
    }
}
