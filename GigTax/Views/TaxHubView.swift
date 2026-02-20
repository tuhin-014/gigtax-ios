import SwiftUI

struct TaxHubView: View {
    var body: some View {
        List {
            NavigationLink {
                TaxPiggyBankView()
            } label: {
                Label("Tax Piggy Bank", systemImage: "banknote")
                    .foregroundStyle(.moneyGreen)
            }
            .accessibilityLabel("Tax Piggy Bank")

            NavigationLink {
                QuarterlyEstimatorView()
            } label: {
                Label("Quarterly Estimator", systemImage: "calendar.badge.clock")
                    .foregroundStyle(.coralAlert)
            }
            .accessibilityLabel("Quarterly tax estimator")

            NavigationLink {
                DeductionFinderView()
            } label: {
                Label("Deduction Finder", systemImage: "magnifyingglass.circle")
                    .foregroundStyle(.successTeal)
            }
            .accessibilityLabel("Find deductions")

            NavigationLink {
                StandardVsActualView()
            } label: {
                Label("Standard vs Actual", systemImage: "arrow.left.arrow.right")
                    .foregroundStyle(.deepNavy)
            }
            .accessibilityLabel("Compare standard versus actual deduction methods")

            NavigationLink {
                ThresholdTrackerView()
            } label: {
                Label("1099-K Tracker", systemImage: "chart.line.uptrend.xyaxis")
                    .foregroundStyle(.goldAccent)
            }
            .accessibilityLabel("1099-K threshold tracker")

            NavigationLink {
                HourlyRateView()
            } label: {
                Label("Real Hourly Rate", systemImage: "clock")
                    .foregroundStyle(.moneyGreen)
            }
            .accessibilityLabel("Calculate real hourly rate")

            NavigationLink {
                TaxReportsView()
            } label: {
                Label("Tax Reports", systemImage: "doc.text")
                    .foregroundStyle(.deepNavy)
            }
            .accessibilityLabel("Generate tax reports")

            NavigationLink {
                TaxCalendarView()
            } label: {
                Label("Tax Calendar", systemImage: "calendar")
                    .foregroundStyle(.coralAlert)
            }
            .accessibilityLabel("View tax calendar")

            NavigationLink {
                TaxEducationView()
            } label: {
                Label("Tax Education", systemImage: "book")
                    .foregroundStyle(.successTeal)
            }
            .accessibilityLabel("Tax education cards")
        }
        .navigationTitle("Taxes")
    }
}
