import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var configs: [AppConfig]
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @Query(sort: \PiggyBankEntry.date, order: .reverse) private var piggyEntries: [PiggyBankEntry]

    @Query private var deductions: [Deduction]
    @Query private var hoursLogs: [HoursLog]
    @Query private var quarterlyPayments: [QuarterlyPayment]
    @Query private var calendarEvents: [TaxCalendarEvent]
    @Query private var appConfigs: [AppConfig]

    @State private var showDeleteConfirm = false
    @State private var deleteText = ""
    @State private var showImportPicker = false
    @State private var importResult: String?
    @State private var showImportResult = false

    private var profile: UserProfile? { profiles.first }
    private var config: AppConfig? { configs.first }

    var body: some View {
        Form {
            if let profile = profile {
                profileSection(profile)
            }
            if let config = config {
                taxConfigSection
                appearanceSection(config)
                notificationSection(config)
            }
            dataSection
            aboutSection
        }
        .navigationTitle("Settings")
    }

    private func profileSection(_ profile: UserProfile) -> some View {
        Section("Profile") {
            NavigationLink {
                GigTypeEditorView(profile: profile)
            } label: {
                HStack {
                    Text("Gig Types")
                    Spacer()
                    Text(profile.gigTypes.map(\.emoji).joined(separator: " "))
                }
            }
            .accessibilityLabel("Edit gig types")

            Picker("Filing Status", selection: Binding(
                get: { profile.filingStatus },
                set: { profile.filingStatus = $0; profile.updatedAt = Date(); try? modelContext.save() }
            )) {
                ForEach(FilingStatus.allCases) { s in Text(s.displayName).tag(s) }
            }
            .accessibilityLabel("Filing status")

            Picker("State", selection: Binding(
                get: { profile.state },
                set: { profile.state = $0; profile.updatedAt = Date(); try? modelContext.save() }
            )) {
                ForEach(USState.allCases) { s in Text(s.displayName).tag(s) }
            }
            .accessibilityLabel("State")

            HStack {
                Text("Annual Income Est.")
                Spacer()
                Text(CurrencyFormatter.format(profile.estimatedAnnualIncome))
                    .foregroundStyle(.warmGray)
            }

            Toggle("W-2 Income", isOn: Binding(
                get: { profile.hasW2Income },
                set: { profile.hasW2Income = $0; profile.updatedAt = Date(); try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Has W-2 income")
        }
    }

    private var taxConfigSection: some View {
        Section("Tax Configuration") {
            if let profile = profile {
                HStack {
                    Text("Mileage Rate")
                    Spacer()
                    TextField("0.70", value: Binding(
                        get: { profile.mileageRate },
                        set: { profile.mileageRate = $0; try? modelContext.save() }
                    ), format: .number)
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
                    .frame(width: 60)
                    .accessibilityLabel("Standard mileage rate")
                    Text("/mile")
                        .foregroundStyle(.warmGray)
                }
            }
            HStack {
                Text("SE Tax Rate")
                Spacer()
                Text("15.3%")
                    .foregroundStyle(.warmGray)
            }
        }
    }

    private func appearanceSection(_ config: AppConfig) -> some View {
        Section("Appearance") {
            Picker("Theme", selection: Binding(
                get: { config.theme },
                set: { config.theme = $0; try? modelContext.save() }
            )) {
                ForEach(AppTheme.allCases, id: \.self) { t in Text(t.displayName).tag(t) }
            }
            .accessibilityLabel("App theme")
        }
    }

    private func notificationSection(_ config: AppConfig) -> some View {
        Section("Notifications") {
            Toggle("Quarterly Reminders", isOn: Binding(
                get: { config.quarterlyReminders },
                set: { config.quarterlyReminders = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Quarterly payment reminders")

            Toggle("Weekly Mileage Summary", isOn: Binding(
                get: { config.weeklyMileageSummary },
                set: { config.weeklyMileageSummary = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Weekly mileage summary notifications")

            Toggle("Monthly Earnings Summary", isOn: Binding(
                get: { config.monthlyEarningsSummary },
                set: { config.monthlyEarningsSummary = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Monthly earnings summary notifications")

            Toggle("1099-K Threshold Alerts", isOn: Binding(
                get: { config.thresholdAlerts },
                set: { config.thresholdAlerts = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("1099-K threshold alert notifications")

            Toggle("Weekly Tax Tip", isOn: Binding(
                get: { config.weeklyTaxTip },
                set: { config.weeklyTaxTip = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Weekly tax tip notifications")

            Toggle("Expense Reminder", isOn: Binding(
                get: { config.expenseReminder },
                set: { config.expenseReminder = $0; try? modelContext.save() }
            ))
            .tint(.moneyGreen)
            .accessibilityLabel("Expense reminder notifications")
        }
    }

    private var dataSection: some View {
        Section("Data") {
            Button {
                exportJSON()
            } label: {
                Label("Export All Data (JSON)", systemImage: "square.and.arrow.up")
            }
            .accessibilityLabel("Export all data as JSON")

            Button {
                showImportPicker = true
            } label: {
                Label("Import Data (JSON)", systemImage: "square.and.arrow.down")
            }
            .accessibilityLabel("Import data from JSON")
            .fileImporter(isPresented: $showImportPicker, allowedContentTypes: [.json]) { result in
                importJSON(result: result)
            }
            .alert("Import Result", isPresented: $showImportResult) {
                Button("OK") { }
            } message: {
                Text(importResult ?? "")
            }

            Button(role: .destructive) {
                showDeleteConfirm = true
            } label: {
                Label("Clear All Data", systemImage: "trash")
                    .foregroundStyle(.red)
            }
            .accessibilityLabel("Clear all data")
            .alert("Clear All Data", isPresented: $showDeleteConfirm) {
                TextField("Type DELETE to confirm", text: $deleteText)
                Button("Cancel", role: .cancel) { deleteText = "" }
                Button("Delete", role: .destructive) {
                    if deleteText == "DELETE" {
                        clearAllData()
                    }
                    deleteText = ""
                }
            } message: {
                Text("This will permanently delete all your data. Type DELETE to confirm.")
            }
        }
    }

    private var aboutSection: some View {
        Section("About") {
            HStack {
                Text("Version")
                Spacer()
                Text("1.0.0")
                    .foregroundStyle(.warmGray)
            }
            HStack {
                Text("Privacy")
                Spacer()
                Text("Zero data collection")
                    .foregroundStyle(.warmGray)
            }
            HStack {
                Text("Publisher")
                Spacer()
                Text("VertexLab Solutions")
                    .foregroundStyle(.warmGray)
            }
        }
    }

    private func exportJSON() {
        guard let data = DataExportService.exportJSON(
            earnings: earnings, expenses: expenses, trips: trips, piggyBankEntries: piggyEntries,
            deductions: deductions, hoursLogs: hoursLogs, quarterlyPayments: quarterlyPayments,
            calendarEvents: calendarEvents, userProfile: profiles.first, appConfig: appConfigs.first
        ) else { return }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("gigtax_export.json")
        try? data.write(to: url)
        ShareService.share(items: [url])
    }

    private func clearAllData() {
        for e in earnings { modelContext.delete(e) }
        for e in expenses { modelContext.delete(e) }
        for t in trips { modelContext.delete(t) }
        for p in piggyEntries { modelContext.delete(p) }
        for d in deductions { modelContext.delete(d) }
        for h in hoursLogs { modelContext.delete(h) }
        for q in quarterlyPayments { modelContext.delete(q) }
        for c in calendarEvents { modelContext.delete(c) }
        for a in appConfigs { modelContext.delete(a) }
        for p in profiles { modelContext.delete(p) }
        try? modelContext.save()
    }

    private func importJSON(result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            guard url.startAccessingSecurityScopedResource() else {
                importResult = "Unable to access file."
                showImportResult = true
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }

            guard let data = try? Data(contentsOf: url) else {
                importResult = "Could not read file."
                showImportResult = true
                return
            }

            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            guard let exported = try? decoder.decode(ExportData.self, from: data) else {
                importResult = "Invalid JSON format."
                showImportResult = true
                return
            }

            var count = 0
            for e in exported.earnings {
                let earning = Earning(platform: e.platform, grossAmount: e.grossAmount, tips: e.tips, platformFees: e.platformFees, date: e.date)
                earning.notes = e.notes
                modelContext.insert(earning)
                count += 1
            }
            for e in exported.expenses {
                let expense = Expense(amount: e.amount, category: ExpenseCategory(rawValue: e.category) ?? .other, description: e.description, date: e.date)
                expense.notes = e.notes
                modelContext.insert(expense)
                count += 1
            }
            for t in exported.trips {
                let trip = Trip(date: t.date, purpose: t.purpose, classification: TripClassification(rawValue: t.classification) ?? .business, isManual: true)
                trip.distanceMiles = t.distanceMiles
                trip.startAddress = t.startAddress
                trip.endAddress = t.endAddress
                modelContext.insert(trip)
                count += 1
            }
            for p in exported.piggyBankEntries {
                let entry = PiggyBankEntry(earnedAmount: p.earnedAmount, recommendedSetAside: p.recommendedSetAside, actualSetAside: p.actualSetAside, date: p.date)
                modelContext.insert(entry)
                count += 1
            }
            try? modelContext.save()
            importResult = "Successfully imported \(count) records."
            showImportResult = true

        case .failure(let error):
            importResult = "Import failed: \(error.localizedDescription)"
            showImportResult = true
        }
    }
}

struct GigTypeEditorView: View {
    @Bindable var profile: UserProfile
    @Environment(\.modelContext) private var modelContext

    var body: some View {
        List {
            ForEach(GigType.allCases) { gig in
                Button {
                    var types = profile.gigTypes
                    if types.contains(gig) {
                        types.removeAll { $0 == gig }
                    } else {
                        types.append(gig)
                    }
                    profile.gigTypes = types
                    profile.updatedAt = Date()
                    try? modelContext.save()
                } label: {
                    HStack {
                        Text(gig.emoji)
                        Text(gig.displayName)
                            .foregroundStyle(.primary)
                        Spacer()
                        if profile.gigTypes.contains(gig) {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.moneyGreen)
                        }
                    }
                }
                .accessibilityLabel("\(gig.displayName), \(profile.gigTypes.contains(gig) ? "selected" : "not selected")")
            }
        }
        .navigationTitle("Gig Types")
    }
}
