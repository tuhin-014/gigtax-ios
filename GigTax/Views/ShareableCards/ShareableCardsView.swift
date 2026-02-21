import SwiftUI
import SwiftData

struct ShareableCardsView: View {
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @Query(sort: \HoursLog.date, order: .reverse) private var hoursLogs: [HoursLog]
    @Query private var profiles: [UserProfile]

    private var ytdEarnings: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return earnings.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.netAmount }
    }

    private var totalMiles: Double {
        trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles }
    }

    private var totalDeductions: Double {
        let expenseTotal = expenses.reduce(0) { $0 + $1.amount }
        let mileage = totalMiles * (profiles.first?.mileageRate ?? 0.70)
        return expenseTotal + mileage
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                Text("Share your wins! 🎉")
                    .font(.title2.bold())

                shareCard(
                    title: "I Saved with GigTax",
                    preview: CurrencyFormatter.format(totalDeductions),
                    subtitle: "in tax deductions this year",
                    style: .green
                )

                shareCard(
                    title: "Miles Tracked",
                    preview: String(format: "%.0f miles", totalMiles),
                    subtitle: "= \(CurrencyFormatter.format(totalMiles * (profiles.first?.mileageRate ?? 0.70))) in deductions",
                    style: .navy
                )

                shareCard(
                    title: "Quarterly Taxes: Done ✅",
                    preview: "On track!",
                    subtitle: "Staying ahead of tax season",
                    style: .gold
                )

                // M11: My Real Hourly Rate card
                let totalHours = hoursLogs.reduce(0.0) { $0 + $1.hours }
                let realRate = totalHours > 0 ? (ytdEarnings - expenses.reduce(0) { $0 + $1.amount }) / totalHours : 0
                shareCard(
                    title: "My Real Hourly Rate",
                    preview: totalHours > 0 ? CurrencyFormatter.format(realRate) + "/hr" : "Log hours to see!",
                    subtitle: totalHours > 0 ? "After expenses across \(String(format: "%.0f", totalHours)) hours" : "Track your true earning power",
                    style: .navy
                )

                // M11: Year in Review card
                let yearStr = String(Calendar.current.component(.year, from: Date()))
                shareCard(
                    title: "\(yearStr) Year in Review",
                    preview: CurrencyFormatter.format(ytdEarnings),
                    subtitle: "\(String(format: "%.0f", totalMiles)) miles · \(CurrencyFormatter.format(totalDeductions)) deductions",
                    style: .green
                )
            }
            .padding()
        }
        .navigationTitle("Shareable Cards")
    }

    private func shareCard(title: String, preview: String, subtitle: String, style: ShareService.CardStyle) -> some View {
        VStack(spacing: 12) {
            // Preview
            VStack(spacing: 8) {
                Text(title)
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.8))
                Text(preview)
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(
                LinearGradient(
                    colors: style == .green ? [.moneyGreen, .deepNavy] :
                            style == .navy ? [.deepNavy, Color(.darkGray)] :
                            [.goldAccent, .deepNavy],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))

            Button {
                let image = ShareService.generateShareableCard(title: title, bigNumber: preview, subtitle: subtitle, style: style)
                ShareService.share(items: [image])
            } label: {
                Label("Share", systemImage: "square.and.arrow.up")
                    .font(.subheadline.bold())
                    .foregroundStyle(.moneyGreen)
            }
            .accessibilityLabel("Share \(title) card")
        }
    }
}
