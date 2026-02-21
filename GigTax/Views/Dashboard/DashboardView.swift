import SwiftUI
import SwiftData

struct DashboardView: View {
    @Query private var profiles: [UserProfile]
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @Query private var piggyBankEntries: [PiggyBankEntry]
    @Query(sort: \QuarterlyPayment.dueDate) private var quarterlyPayments: [QuarterlyPayment]

    private var profile: UserProfile? { profiles.first }

    private var ytdEarnings: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return earnings.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.netAmount }
    }

    private var ytdExpenses: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return expenses.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.amount }
    }

    private var ytdMiles: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return trips.filter { $0.date >= startOfYear && $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles }
    }

    private var mileageDeduction: Double {
        ytdMiles * (profile?.mileageRate ?? 0.70)
    }

    private var totalDeductions: Double {
        ytdExpenses + mileageDeduction
    }

    private var taxEstimate: TaxEstimate {
        TaxCalculationService.calculateTaxes(
            totalEarnings: ytdEarnings,
            totalExpenses: ytdExpenses,
            mileageDeduction: mileageDeduction,
            filingStatus: profile?.filingStatus ?? .single,
            state: profile?.state ?? .california,
            w2Income: profile?.hasW2Income == true ? (profile?.estimatedW2Income ?? 0) : 0
        )
    }

    private var totalSaved: Double {
        piggyBankEntries.reduce(0) { $0 + $1.actualSetAside }
    }

    private var nextQuarterly: QuarterlyPayment? {
        quarterlyPayments.first { !$0.isPaid && $0.dueDate >= Date() }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                if ytdEarnings == 0 && trips.isEmpty && expenses.isEmpty {
                    emptyState
                } else {
                    taxSummaryCard
                    quickStatsGrid
                    earningsChart
                    recentActivity
                }
            }
            .padding()
        }
        .navigationTitle("Dashboard")
        .background(Color.cloudWhite.ignoresSafeArea())
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Text("Welcome to GigTax! 🎉")
                .font(.title.bold())
            Text("Start by logging your first earning or tracking a trip")
                .foregroundStyle(.warmGray)
                .multilineTextAlignment(.center)

            NavigationLink {
                AddEarningView()
            } label: {
                Label("Log Earnings", systemImage: "dollarsign.circle")
                    .primaryButton()
            }
            .accessibilityLabel("Log your first earning")

            NavigationLink {
                MileageTrackerView()
            } label: {
                Label("Track Mileage", systemImage: "car.fill")
                    .font(.headline)
                    .foregroundStyle(.moneyGreen)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.softSage)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .accessibilityLabel("Start tracking mileage")

            NavigationLink {
                AddExpenseView()
            } label: {
                Label("Add Expense", systemImage: "receipt")
                    .font(.headline)
                    .foregroundStyle(.moneyGreen)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.softSage)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
            }
            .accessibilityLabel("Add your first expense")
        }
        .padding(.vertical, 40)
    }

    private var taxSummaryCard: some View {
        VStack(spacing: 12) {
            Text("Set aside so far")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))
            Text(CurrencyFormatter.format(totalSaved))
                .font(.system(size: 40, weight: .black, design: .rounded))
                .foregroundStyle(.white)
            Text("Estimated tax owed YTD: \(CurrencyFormatter.format(taxEstimate.totalTax))")
                .font(.subheadline)
                .foregroundStyle(.white.opacity(0.8))

            if totalSaved >= taxEstimate.totalTax {
                Label("You're on track!", systemImage: "checkmark.circle.fill")
                    .font(.headline)
                    .foregroundStyle(.white)
            } else {
                let shortfall = taxEstimate.totalTax - totalSaved
                Text("⚠️ You're \(CurrencyFormatter.format(shortfall)) short — let's catch up")
                    .font(.subheadline)
                    .foregroundStyle(.white)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            LinearGradient(colors: [.moneyGreen, .deepNavy], startPoint: .topLeading, endPoint: .bottomTrailing)
        )
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Tax summary. Set aside \(CurrencyFormatter.format(totalSaved)). Estimated owed \(CurrencyFormatter.format(taxEstimate.totalTax))")
    }

    private var quickStatsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
            StatCard(title: "Earnings YTD", value: CurrencyFormatter.format(ytdEarnings), emoji: "📊", color: .goldAccent)
            StatCard(title: "Miles Tracked", value: String(format: "%.0f", ytdMiles), emoji: "🚗", color: .moneyGreen)
            StatCard(title: "Deductions Found", value: CurrencyFormatter.format(totalDeductions), emoji: "💰", color: .successTeal)

            if let next = nextQuarterly {
                let dateFormatter: DateFormatter = {
                    let f = DateFormatter()
                    f.dateFormat = "MMM d"
                    return f
                }()
                StatCard(
                    title: "Next Quarterly",
                    value: "\(dateFormatter.string(from: next.dueDate))",
                    emoji: "📅",
                    color: next.isDueSoon ? .coralAlert : .warmGray
                )
            } else {
                StatCard(title: "Next Quarterly", value: "—", emoji: "📅", color: .warmGray)
            }
        }
    }

    private var earningsChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Earnings vs Expenses")
                .font(.headline)

            let monthlyData = getMonthlyData()
            if monthlyData.isEmpty {
                Text("No data yet")
                    .foregroundStyle(.warmGray)
                    .frame(maxWidth: .infinity)
                    .padding()
            } else {
                HStack(alignment: .bottom, spacing: 4) {
                    ForEach(monthlyData, id: \.month) { data in
                        VStack(spacing: 4) {
                            let maxVal = monthlyData.map { max($0.earnings, $0.expenses) }.max() ?? 1
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.moneyGreen)
                                .frame(width: 12, height: max(4, CGFloat(data.earnings / maxVal) * 100))
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.deepNavy)
                                .frame(width: 12, height: max(4, CGFloat(data.expenses / maxVal) * 100))
                            Text(data.month)
                                .font(.system(size: 8))
                                .foregroundStyle(.warmGray)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .frame(height: 130)
            }
        }
        .cardStyle()
    }

    private var recentActivity: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recent Activity")
                .font(.headline)

            let recentItems = getRecentItems()
            if recentItems.isEmpty {
                Text("No activity yet")
                    .foregroundStyle(.warmGray)
            } else {
                ForEach(recentItems.prefix(5), id: \.id) { item in
                    HStack {
                        Text(item.emoji)
                        VStack(alignment: .leading) {
                            Text(item.title)
                                .font(.subheadline)
                            Text(item.date, style: .date)
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Text(item.amount)
                            .font(.subheadline.bold())
                            .foregroundStyle(item.isPositive ? .moneyGreen : .primary)
                    }
                    if item.id != recentItems.prefix(5).last?.id {
                        Divider()
                    }
                }
            }
        }
        .cardStyle()
    }

    private struct MonthData {
        let month: String
        let earnings: Double
        let expenses: Double
    }

    private func getMonthlyData() -> [MonthData] {
        let cal = Calendar.current
        let year = cal.component(.year, from: Date())
        let currentMonth = cal.component(.month, from: Date())
        let months = ["J", "F", "M", "A", "M", "J", "J", "A", "S", "O", "N", "D"]
        var result: [MonthData] = []

        for m in 1...currentMonth {
            let monthEarnings = earnings.filter {
                cal.component(.year, from: $0.date) == year && cal.component(.month, from: $0.date) == m
            }.reduce(0) { $0 + $1.netAmount }
            let monthExpenses = expenses.filter {
                cal.component(.year, from: $0.date) == year && cal.component(.month, from: $0.date) == m
            }.reduce(0) { $0 + $1.amount }
            result.append(MonthData(month: months[m - 1], earnings: monthEarnings, expenses: monthExpenses))
        }
        return result
    }

    private struct ActivityItem: Identifiable {
        let id: UUID
        let emoji: String
        let title: String
        let amount: String
        let date: Date
        let isPositive: Bool
    }

    private func getRecentItems() -> [ActivityItem] {
        var items: [ActivityItem] = []
        for e in earnings.prefix(3) {
            items.append(ActivityItem(id: e.id, emoji: "💵", title: e.platform, amount: "+\(CurrencyFormatter.format(e.netAmount))", date: e.date, isPositive: true))
        }
        for e in expenses.prefix(3) {
            items.append(ActivityItem(id: e.id, emoji: e.category.emoji, title: e.expenseDescription, amount: "-\(CurrencyFormatter.format(e.amount))", date: e.date, isPositive: false))
        }
        for t in trips.prefix(3) {
            items.append(ActivityItem(id: t.id, emoji: "🚗", title: "\(String(format: "%.1f", t.distanceMiles)) mi", amount: "\(CurrencyFormatter.format(t.distanceMiles * (profile?.mileageRate ?? 0.70)))", date: t.date, isPositive: true))
        }
        return items.sorted { $0.date > $1.date }
    }
}
