import SwiftUI
import SwiftData

struct HourlyRateView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \HoursLog.date, order: .reverse) private var hoursLogs: [HoursLog]
    @State private var showAddHours = false

    private var profile: UserProfile? { profiles.first }

    private var platformData: [PlatformRate] {
        var dict: [String: (earnings: Double, hours: Double)] = [:]
        for e in earnings {
            dict[e.platform, default: (0, 0)].earnings += e.netAmount
        }
        for h in hoursLogs {
            dict[h.platform, default: (0, 0)].hours += h.hours
        }

        let totalExpenses = expenses.reduce(0) { $0 + $1.amount }
        let totalEarnings = earnings.reduce(0) { $0 + $1.netAmount }
        let expenseRatio = totalEarnings > 0 ? totalExpenses / totalEarnings : 0
        let taxRate = profile.map {
            TaxCalculationService.calculateTaxes(
                totalEarnings: totalEarnings,
                totalExpenses: totalExpenses,
                mileageDeduction: 0,
                filingStatus: $0.filingStatus,
                state: $0.state
            ).effectiveRate
        } ?? 0.25

        return dict.compactMap { (platform, data) in
            guard data.hours > 0 else { return nil }
            let gross = data.earnings / data.hours
            let afterExpenses = (data.earnings - data.earnings * expenseRatio) / data.hours
            let afterTax = (data.earnings - data.earnings * expenseRatio - data.earnings * taxRate) / data.hours
            return PlatformRate(platform: platform, grossRate: gross, afterExpenses: afterExpenses, realRate: afterTax, totalHours: data.hours, totalNet: data.earnings)
        }.sorted { $0.realRate > $1.realRate }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if platformData.isEmpty {
                    EmptyStateView(emoji: "⏱️", title: "No hours logged", message: "Log hours worked per platform to see your real hourly rate")
                    Button {
                        showAddHours = true
                    } label: {
                        Text("Log Hours")
                            .primaryButton()
                    }
                    .accessibilityLabel("Log hours worked")
                } else {
                    ForEach(platformData) { data in
                        VStack(alignment: .leading, spacing: 12) {
                            Text(data.platform)
                                .font(.headline)
                            HStack(spacing: 20) {
                                VStack {
                                    Text(String(format: "$%.2f/hr", data.grossRate))
                                        .font(.subheadline)
                                    Text("Gross")
                                        .font(.caption)
                                        .foregroundStyle(.warmGray)
                                }
                                VStack {
                                    Text(String(format: "$%.2f/hr", data.afterExpenses))
                                        .font(.subheadline)
                                    Text("After expenses")
                                        .font(.caption)
                                        .foregroundStyle(.warmGray)
                                }
                                VStack {
                                    Text(String(format: "$%.2f/hr", data.realRate))
                                        .font(.title3.bold())
                                        .foregroundStyle(.moneyGreen)
                                    Text("REAL rate")
                                        .font(.caption.bold())
                                        .foregroundStyle(.moneyGreen)
                                }
                            }
                            HStack {
                                Text("Hours: \(String(format: "%.0f", data.totalHours))")
                                    .font(.caption)
                                    .foregroundStyle(.warmGray)
                                Spacer()
                                Text("Total: \(CurrencyFormatter.format(data.totalNet))")
                                    .font(.caption)
                                    .foregroundStyle(.warmGray)
                            }
                        }
                        .cardStyle()
                    }

                    // Comparison chart
                    if platformData.count > 1 {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Comparison")
                                .font(.headline)
                            ForEach(platformData) { data in
                                HStack {
                                    Text(data.platform)
                                        .font(.caption)
                                        .frame(width: 80, alignment: .leading)
                                    let maxRate = platformData.first?.realRate ?? 1
                                    GeometryReader { geo in
                                        RoundedRectangle(cornerRadius: 4)
                                            .fill(Color.moneyGreen)
                                            .frame(width: geo.size.width * CGFloat(data.realRate / maxRate))
                                    }
                                    .frame(height: 20)
                                    Text(String(format: "$%.0f/hr", data.realRate))
                                        .font(.caption.bold())
                                        .frame(width: 60, alignment: .trailing)
                                }
                            }
                        }
                        .cardStyle()
                    }

                    // Insights
                    if platformData.count >= 2 {
                        let best = platformData[0]
                        let worst = platformData[platformData.count - 1]
                        let diff = best.realRate - worst.realRate
                        VStack(alignment: .leading, spacing: 8) {
                            Text("💡 You make $\(String(format: "%.2f", diff))/hr more on \(best.platform) than \(worst.platform)")
                                .font(.subheadline)
                        }
                        .cardStyle()
                    }
                }
            }
            .padding()
        }
        .navigationTitle("Real Hourly Rate")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddHours = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add hours")
            }
        }
        .sheet(isPresented: $showAddHours) {
            AddHoursView()
        }
    }
}

struct PlatformRate: Identifiable {
    let id = UUID()
    let platform: String
    let grossRate: Double
    let afterExpenses: Double
    let realRate: Double
    let totalHours: Double
    let totalNet: Double
}

struct AddHoursView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var platform = ""
    @State private var hours: Double = 0
    @State private var date = Date()
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Platform") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Platform.presets) { p in
                                ChipView(label: p.name, emoji: p.emoji, isSelected: platform == p.name) {
                                    platform = p.name
                                }
                            }
                        }
                    }
                }
                Section("Hours") {
                    HStack {
                        Text("Hours worked")
                        Spacer()
                        TextField("0", value: $hours, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                            .frame(width: 80)
                            .accessibilityLabel("Hours worked")
                    }
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .accessibilityLabel("Date")
                }
                Section {
                    TextField("Notes (optional)", text: $notes)
                        .accessibilityLabel("Notes")
                }
            }
            .navigationTitle("Log Hours")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let log = HoursLog(platform: platform, hours: hours, date: date)
                        log.notes = notes.isEmpty ? nil : notes
                        modelContext.insert(log)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(platform.isEmpty || hours <= 0)
                    .accessibilityLabel("Save hours")
                }
            }
        }
    }
}
