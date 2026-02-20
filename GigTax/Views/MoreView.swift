import SwiftUI

struct MoreView: View {
    var body: some View {
        List {
            Section("History") {
                NavigationLink {
                    EarningsLoggerView()
                } label: {
                    Label("Earnings History", systemImage: "dollarsign.circle")
                }
                .accessibilityLabel("View earnings history")

                NavigationLink {
                    ExpenseTrackerView()
                } label: {
                    Label("Expense History", systemImage: "receipt")
                }
                .accessibilityLabel("View expense history")
            }

            Section("Share") {
                NavigationLink {
                    ShareableCardsView()
                } label: {
                    Label("Shareable Cards", systemImage: "square.and.arrow.up")
                }
                .accessibilityLabel("Create shareable cards")
            }

            Section("Settings") {
                NavigationLink {
                    SettingsView()
                } label: {
                    Label("Settings", systemImage: "gearshape")
                }
                .accessibilityLabel("App settings")
            }

            Section("About") {
                HStack {
                    Text("GigTax")
                        .font(.headline)
                    Spacer()
                    Text("v1.0.0")
                        .foregroundStyle(.warmGray)
                }
                Text("Your gig. Your money. Keep more of it.")
                    .font(.caption)
                    .foregroundStyle(.warmGray)
                Text("© 2026 VertexLab Solutions")
                    .font(.caption)
                    .foregroundStyle(.warmGray)
                Text("Privacy: Zero data collection. Everything stays on your device.")
                    .font(.caption)
                    .foregroundStyle(.warmGray)
            }
        }
        .navigationTitle("More")
    }
}
