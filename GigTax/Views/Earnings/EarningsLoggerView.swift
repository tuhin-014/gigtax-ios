import SwiftUI
import SwiftData

struct EarningsLoggerView: View {
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @State private var showAddEarning = false
    @State private var selectedPeriod = 0

    private var ytdEarnings: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return earnings.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.netAmount }
    }

    private var platformBreakdown: [(platform: String, total: Double)] {
        var dict: [String: Double] = [:]
        for e in earnings {
            dict[e.platform, default: 0] += e.netAmount
        }
        return dict.map { ($0.key, $0.value) }.sorted { $0.total > $1.total }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Total Earnings YTD")
                        .font(.caption)
                        .foregroundStyle(.warmGray)
                    Text(CurrencyFormatter.format(ytdEarnings))
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(.goldAccent)
                }
                .frame(maxWidth: .infinity)
                .padding()

                if !platformBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("By Platform")
                            .font(.headline)
                        ForEach(platformBreakdown, id: \.platform) { item in
                            HStack {
                                Text(item.platform)
                                    .font(.subheadline)
                                Spacer()
                                Text(CurrencyFormatter.format(item.total))
                                    .font(.subheadline.bold())
                            }
                            let maxTotal = platformBreakdown.first?.total ?? 1
                            GeometryReader { geo in
                                RoundedRectangle(cornerRadius: 4)
                                    .fill(Color.goldAccent)
                                    .frame(width: geo.size.width * CGFloat(item.total / maxTotal))
                            }
                            .frame(height: 8)
                        }
                    }
                    .cardStyle()
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("Recent Earnings")
                        .font(.headline)
                    if earnings.isEmpty {
                        EmptyStateView(emoji: "💰", title: "No earnings yet", message: "Log your first gig earning")
                    } else {
                        ForEach(earnings.prefix(20)) { earning in
                            EarningRow(earning: earning)
                            if earning.id != earnings.prefix(20).last?.id {
                                Divider()
                            }
                        }
                    }
                }
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle("Earnings")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddEarning = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add earning")
            }
        }
        .sheet(isPresented: $showAddEarning) {
            AddEarningView()
        }
    }
}

struct EarningRow: View {
    let earning: Earning
    var body: some View {
        HStack {
            VStack(alignment: .leading) {
                Text(earning.platform)
                    .font(.subheadline.bold())
                Text(earning.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.warmGray)
            }
            Spacer()
            VStack(alignment: .trailing) {
                Text("+\(CurrencyFormatter.format(earning.netAmount))")
                    .font(.subheadline.bold())
                    .foregroundStyle(.moneyGreen)
                if earning.tips > 0 {
                    Text("incl. \(CurrencyFormatter.format(earning.tips)) tips")
                        .font(.caption2)
                        .foregroundStyle(.warmGray)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(earning.platform), \(CurrencyFormatter.format(earning.netAmount))")
    }
}

struct AddEarningView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var profiles: [UserProfile]
    @Query(sort: \Earning.date, order: .reverse) private var allEarnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var allExpenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var allTrips: [Trip]

    @State private var selectedPlatform = ""
    @State private var customPlatform = ""
    @State private var platformType: PlatformType = .other
    @State private var grossAmountText = ""
    @State private var tipsText = ""
    @State private var feesText = ""
    @State private var date = Date()
    @State private var notes = ""
    @State private var quickMode = false
    @State private var showSetAside = false
    @State private var setAsideAmount: Double = 0

    var body: some View {
        NavigationStack {
            Form {
                Section("Platform") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(Platform.presets) { p in
                                ChipView(label: p.name, emoji: p.emoji, isSelected: selectedPlatform == p.name) {
                                    selectedPlatform = p.name
                                    platformType = p.type
                                }
                            }
                            ChipView(label: "Custom", emoji: "➕", isSelected: selectedPlatform == "custom") {
                                selectedPlatform = "custom"
                            }
                        }
                    }
                    if selectedPlatform == "custom" {
                        TextField("Platform name", text: $customPlatform)
                            .accessibilityLabel("Custom platform name")
                    }
                }

                Section("Earnings") {
                    TextField("Gross earnings", text: $grossAmountText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 28, weight: .bold))
                        .accessibilityLabel("Gross earnings amount")

                    if !quickMode {
                        TextField("Tips (optional)", text: $tipsText)
                            .keyboardType(.decimalPad)
                            .accessibilityLabel("Tips amount")
                        TextField("Platform fees (optional)", text: $feesText)
                            .keyboardType(.decimalPad)
                            .accessibilityLabel("Platform fees")

                        let gross = Double(grossAmountText) ?? 0
                        let tips = Double(tipsText) ?? 0
                        let fees = Double(feesText) ?? 0
                        let net = gross + tips - fees
                        HStack {
                            Text("Net earnings")
                                .font(.headline)
                            Spacer()
                            Text(CurrencyFormatter.format(net))
                                .font(.headline)
                                .foregroundStyle(.moneyGreen)
                        }
                    }

                    Toggle("Quick entry (just the total)", isOn: $quickMode)
                        .tint(.moneyGreen)
                        .accessibilityLabel("Quick entry mode")
                }

                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .accessibilityLabel("Earning date")
                    TextField("Notes (optional)", text: $notes)
                        .accessibilityLabel("Notes")
                }
            }
            .navigationTitle("Log Earning")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveEarning() }
                        .disabled(grossAmountText.isEmpty || (selectedPlatform.isEmpty))
                        .accessibilityLabel("Save earning")
                }
            }
            .alert("Tax Set-Aside 💰", isPresented: $showSetAside) {
                Button("Got it!") { dismiss() }
            } message: {
                Text("Nice! Set aside \(CurrencyFormatter.format(setAsideAmount)) from this for taxes")
            }
        }
    }

    private func saveEarning() {
        let platform = selectedPlatform == "custom" ? customPlatform : selectedPlatform
        let gross = Double(grossAmountText) ?? 0
        let tips = quickMode ? 0 : (Double(tipsText) ?? 0)
        let fees = quickMode ? 0 : (Double(feesText) ?? 0)

        let earning = Earning(platform: platform, platformType: platformType, grossAmount: gross, tips: tips, platformFees: fees, date: date)
        earning.notes = notes.isEmpty ? nil : notes
        modelContext.insert(earning)

        // Calculate set-aside
        if let profile = profiles.first {
            let totalEarnings = allEarnings.reduce(0) { $0 + $1.netAmount } + earning.netAmount
            let totalExpenses = allExpenses.reduce(0) { $0 + $1.amount }
            let mileageDeduction = allTrips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * profile.mileageRate
            let result = TaxCalculationService.calculatePerEarningSetAside(
                earningAmount: earning.netAmount,
                totalEarnings: totalEarnings,
                totalExpenses: totalExpenses,
                mileageDeduction: mileageDeduction,
                filingStatus: profile.filingStatus,
                state: profile.state,
                w2Income: profile.hasW2Income ? profile.estimatedW2Income : 0
            )
            setAsideAmount = result.total

            let entry = PiggyBankEntry(earnedAmount: earning.netAmount, recommendedSetAside: result.total, date: date)
            entry.earningId = earning.id
            modelContext.insert(entry)
        }

        try? modelContext.save()
        showSetAside = true
    }
}
