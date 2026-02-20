import SwiftUI
import SwiftData

struct ThresholdTrackerView: View {
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]

    private let threshold: Double = 5000

    private var totalEarnings: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return earnings.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.grossAmount }
    }

    private var progress: Double { min(1, totalEarnings / threshold) }

    private var percentage: Double { totalEarnings / threshold * 100 }

    private var statusMessage: String {
        switch percentage {
        case ..<50: return "You're under the threshold. Keep tracking just in case! 📊"
        case 50..<75: return "Heads up — you're approaching the 1099-K threshold 📋"
        case 75..<100: return "Almost there — you'll likely receive a 1099-K this year ⚠️"
        default: return "You'll receive a 1099-K from your payment platforms 📬"
        }
    }

    private var platformBreakdown: [(platform: String, total: Double)] {
        var dict: [String: Double] = [:]
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        for e in earnings where e.date >= startOfYear {
            dict[e.platform, default: 0] += e.grossAmount
        }
        return dict.map { ($0.key, $0.value) }.sorted { $0.total > $1.total }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Progress
                VStack(spacing: 12) {
                    Text("You've earned")
                        .font(.subheadline)
                        .foregroundStyle(Color.warmGray)
                    Text(CurrencyFormatter.format(totalEarnings))
                        .font(.system(size: 42, weight: .black, design: .rounded))
                    Text("of \(CurrencyFormatter.format(threshold))")
                        .foregroundStyle(Color.warmGray)

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.systemGray5))
                            RoundedRectangle(cornerRadius: 8)
                                .fill(progress >= 1 ? Color.coralAlert : Color.moneyGreen)
                                .frame(width: geo.size.width * progress)

                            // Markers
                            ForEach([0.5, 0.75, 1.0], id: \.self) { marker in
                                Rectangle()
                                    .fill(Color.warmGray)
                                    .frame(width: 2, height: 24)
                                    .position(x: geo.size.width * marker, y: geo.size.height / 2)
                            }
                        }
                    }
                    .frame(height: 20)

                    Text(statusMessage)
                        .font(.subheadline)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(percentage >= 100 ? .coralAlert : .primary)
                }
                .cardStyle()

                // Platform breakdown
                if !platformBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Per Platform")
                            .font(.headline)
                        ForEach(platformBreakdown, id: \.platform) { item in
                            HStack {
                                Text(item.platform)
                                Spacer()
                                Text(CurrencyFormatter.format(item.total))
                                    .bold()
                                if item.total >= threshold {
                                    Text("📬")
                                }
                            }
                        }
                    }
                    .cardStyle()
                }

                // Education
                VStack(alignment: .leading, spacing: 16) {
                    Text("Learn More")
                        .font(.headline)

                    educationCard(title: "What is a 1099-K?", body: "Payment platforms (PayPal, Venmo, Etsy, etc.) must report payments over $5,000 to the IRS.")
                    educationCard(title: "Does this mean I owe MORE taxes?", body: "No! You already owe taxes on this income. The 1099-K just means the IRS knows about it too.")
                    educationCard(title: "What if I sold personal items?", body: "Selling personal items at a loss isn't taxable income. Keep records of what you paid vs. sold for.")
                    educationCard(title: "What about the $600 threshold?", body: "The IRS planned to lower it to $600 but phased it in. For 2025/2026, it's $5,000.")
                    educationCard(title: "I got a 1099-K — now what?", body: "Report it on Schedule C (self-employment) or Schedule 1 (if personal sales).")
                }
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle("1099-K Tracker")
    }

    private func educationCard(title: String, body: String) -> some View {
        DisclosureGroup(title) {
            Text(body)
                .font(.body)
                .foregroundStyle(Color.warmGray)
                .padding(.top, 4)
        }
        .font(.subheadline.bold())
        .tint(.moneyGreen)
    }
}
