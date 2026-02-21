import SwiftUI
import SwiftData

struct EarningsLoggerView: View {
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @State private var showAddEarning = false
    @State private var selectedPeriod = 0
    @State private var editingEarning: Earning?

    private var ytdEarnings: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return earnings.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.netAmount }
    }

    private var periodOptions: [String] { ["All", "This Week", "This Month", "This Quarter", "YTD"] }

    private var filteredEarnings: [Earning] {
        let cal = Calendar.current
        let now = Date()
        switch selectedPeriod {
        case 1: // This Week
            let startOfWeek = cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: now))!
            return earnings.filter { $0.date >= startOfWeek }
        case 2: // This Month
            let startOfMonth = cal.date(from: cal.dateComponents([.year, .month], from: now))!
            return earnings.filter { $0.date >= startOfMonth }
        case 3: // This Quarter
            let month = cal.component(.month, from: now)
            let qStart = ((month - 1) / 3) * 3 + 1
            var comps = cal.dateComponents([.year], from: now)
            comps.month = qStart
            comps.day = 1
            let startOfQuarter = cal.date(from: comps)!
            return earnings.filter { $0.date >= startOfQuarter }
        case 4: // YTD
            let startOfYear = cal.date(from: cal.dateComponents([.year], from: now))!
            return earnings.filter { $0.date >= startOfYear }
        default:
            return Array(earnings)
        }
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

                // Period selector (M5)
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack {
                        ForEach(Array(periodOptions.enumerated()), id: \.offset) { index, label in
                            ChipView(label: label, emoji: "", isSelected: selectedPeriod == index) {
                                selectedPeriod = index
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                if !platformBreakdown.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("By Platform")
                            .font(.headline)
                        ForEach(platformBreakdown, id: \.platform) { item in
                            NavigationLink {
                                PlatformDetailView(platformName: item.platform, earnings: earnings.filter { $0.platform == item.platform })
                            } label: {
                                VStack(spacing: 4) {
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
                            .foregroundStyle(.primary)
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
                        ForEach(filteredEarnings.prefix(20)) { earning in
                            EarningRow(earning: earning)
                                .contentShape(Rectangle())
                                .onTapGesture { editingEarning = earning }
                            if earning.id != filteredEarnings.prefix(20).last?.id {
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
        .sheet(item: $editingEarning) { earning in
            EditEarningView(earning: earning)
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

struct EditEarningView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var earning: Earning
    @State private var grossText: String
    @State private var tipsText: String
    @State private var feesText: String
    @State private var date: Date
    @State private var notes: String
    @State private var platform: String

    init(earning: Earning) {
        self.earning = earning
        _grossText = State(initialValue: String(format: "%.2f", earning.grossAmount))
        _tipsText = State(initialValue: String(format: "%.2f", earning.tips))
        _feesText = State(initialValue: String(format: "%.2f", earning.platformFees))
        _date = State(initialValue: earning.date)
        _notes = State(initialValue: earning.notes ?? "")
        _platform = State(initialValue: earning.platform)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Platform") {
                    TextField("Platform", text: $platform)
                }
                Section("Earnings") {
                    TextField("Gross", text: $grossText)
                        .keyboardType(.decimalPad)
                    TextField("Tips", text: $tipsText)
                        .keyboardType(.decimalPad)
                    TextField("Fees", text: $feesText)
                        .keyboardType(.decimalPad)
                }
                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Edit Earning")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        earning.platform = platform
                        earning.grossAmount = Double(grossText) ?? 0
                        earning.tips = Double(tipsText) ?? 0
                        earning.platformFees = Double(feesText) ?? 0
                        earning.netAmount = earning.grossAmount + earning.tips - earning.platformFees
                        earning.date = date
                        earning.notes = notes.isEmpty ? nil : notes
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}

// M8: Per-platform detail view
struct PlatformDetailView: View {
    let platformName: String
    let earnings: [Earning]

    private var totalEarnings: Double {
        earnings.reduce(0) { $0 + $1.netAmount }
    }

    private var averagePerEntry: Double {
        earnings.isEmpty ? 0 : totalEarnings / Double(earnings.count)
    }

    private var bestDay: (date: Date, amount: Double)? {
        let cal = Calendar.current
        var daily: [Date: Double] = [:]
        for e in earnings {
            let day = cal.startOfDay(for: e.date)
            daily[day, default: 0] += e.netAmount
        }
        return daily.max(by: { $0.value < $1.value }).map { ($0.key, $0.value) }
    }

    private var bestWeek: Double? {
        let cal = Calendar.current
        var weekly: [Int: Double] = [:]
        for e in earnings {
            let week = cal.component(.weekOfYear, from: e.date)
            let year = cal.component(.year, from: e.date)
            let key = year * 100 + week
            weekly[key, default: 0] += e.netAmount
        }
        return weekly.values.max()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text(platformName)
                        .font(.title2.bold())
                    Text(CurrencyFormatter.format(totalEarnings))
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(.goldAccent)
                    Text("\(earnings.count) entries")
                        .font(.subheadline)
                        .foregroundStyle(.warmGray)
                }

                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    StatCard(title: "Avg per Entry", value: CurrencyFormatter.format(averagePerEntry), emoji: "📊", color: .goldAccent)
                    if let best = bestDay {
                        StatCard(title: "Best Day", value: CurrencyFormatter.format(best.amount), emoji: "🏆", color: .moneyGreen)
                    }
                    if let bestW = bestWeek {
                        StatCard(title: "Best Week", value: CurrencyFormatter.format(bestW), emoji: "🔥", color: .successTeal)
                    }
                    StatCard(title: "Total Entries", value: "\(earnings.count)", emoji: "📝", color: .warmGray)
                }

                VStack(alignment: .leading, spacing: 12) {
                    Text("All Earnings")
                        .font(.headline)
                    ForEach(earnings) { earning in
                        EarningRow(earning: earning)
                        if earning.id != earnings.last?.id {
                            Divider()
                        }
                    }
                }
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle(platformName)
    }
}
