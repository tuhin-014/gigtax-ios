import SwiftUI
import SwiftData

struct TaxPiggyBankView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \PiggyBankEntry.date, order: .reverse) private var entries: [PiggyBankEntry]
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @State private var showCalculator = false
    @State private var calcAmount = ""

    private var profile: UserProfile? { profiles.first }

    private var totalRecommended: Double { entries.reduce(0) { $0 + $1.recommendedSetAside } }
    private var totalSaved: Double { entries.reduce(0) { $0 + $1.actualSetAside } }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Summary
                VStack(spacing: 12) {
                    Text("You should have saved")
                        .font(.subheadline)
                        .foregroundStyle(.warmGray)
                    Text(CurrencyFormatter.format(totalRecommended))
                        .font(.system(size: 40, weight: .black, design: .rounded))
                        .foregroundStyle(.deepNavy)

                    Text("You've marked as saved")
                        .font(.subheadline)
                        .foregroundStyle(.warmGray)
                    Text(CurrencyFormatter.format(totalSaved))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.moneyGreen)

                    // Progress bar
                    let progress = totalRecommended > 0 ? min(1, totalSaved / totalRecommended) : 0
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color(.systemGray5))
                            RoundedRectangle(cornerRadius: 8)
                                .fill(progress >= 1 ? Color.moneyGreen : Color.coralAlert)
                                .frame(width: geo.size.width * progress)
                        }
                    }
                    .frame(height: 16)

                    if totalSaved >= totalRecommended {
                        Label("You're covered!", systemImage: "checkmark.circle.fill")
                            .foregroundStyle(.moneyGreen)
                            .font(.headline)
                    } else {
                        Text("You're \(CurrencyFormatter.format(totalRecommended - totalSaved)) short — still time to catch up!")
                            .foregroundStyle(.coralAlert)
                            .font(.subheadline)
                    }
                }
                .cardStyle()

                // Quick calculator
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Calculator")
                        .font(.headline)
                    HStack {
                        TextField("How much did you earn?", text: $calcAmount)
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel("Earning amount for calculation")
                        Button("Calculate") {
                            showCalculator = true
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.moneyGreen)
                        .disabled(calcAmount.isEmpty)
                        .accessibilityLabel("Calculate tax set-aside")
                    }
                }
                .cardStyle()

                // Entries
                VStack(alignment: .leading, spacing: 12) {
                    Text("Set-Aside History")
                        .font(.headline)
                    ForEach(entries.prefix(20)) { entry in
                        HStack {
                            VStack(alignment: .leading) {
                                Text("Earned: \(CurrencyFormatter.format(entry.earnedAmount))")
                                    .font(.subheadline)
                                Text(entry.date, style: .date)
                                    .font(.caption)
                                    .foregroundStyle(.warmGray)
                            }
                            Spacer()
                            VStack(alignment: .trailing) {
                                Text("Set aside: \(CurrencyFormatter.format(entry.actualSetAside))")
                                    .font(.subheadline)
                                    .foregroundStyle(.moneyGreen)
                                if entry.actualSetAside == 0 {
                                    Button("Mark saved") {
                                        entry.actualSetAside = entry.recommendedSetAside
                                        try? modelContext.save()
                                    }
                                    .font(.caption)
                                    .tint(.moneyGreen)
                                    .accessibilityLabel("Mark as saved")
                                }
                            }
                        }
                        Divider()
                    }
                }
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle("Tax Piggy Bank 🐷")
        .sheet(isPresented: $showCalculator) {
            if let profile = profile {
                let amount = Double(calcAmount) ?? 0
                let totalEarnings = earnings.reduce(0) { $0 + $1.netAmount }
                let totalExpenses = expenses.reduce(0) { $0 + $1.amount }
                let mileageDeduction = trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * profile.mileageRate
                let result = TaxCalculationService.calculatePerEarningSetAside(
                    earningAmount: amount,
                    totalEarnings: max(totalEarnings, amount),
                    totalExpenses: totalExpenses,
                    mileageDeduction: mileageDeduction,
                    filingStatus: profile.filingStatus,
                    state: profile.state,
                    w2Income: profile.hasW2Income ? profile.estimatedW2Income : 0
                )
                SetAsideDetailSheet(
                    earned: amount,
                    total: result.total,
                    federal: result.federal,
                    se: result.se,
                    state: result.state,
                    stateName: profile.state.displayName,
                    keep: amount - result.total
                ) {
                    let entry = PiggyBankEntry(earnedAmount: amount, recommendedSetAside: result.total, actualSetAside: result.total, date: Date())
                    modelContext.insert(entry)
                    try? modelContext.save()
                    showCalculator = false
                    calcAmount = ""
                }
            }
        }
    }
}

struct SetAsideDetailSheet: View {
    let earned: Double
    let total: Double
    let federal: Double
    let se: Double
    let state: Double
    let stateName: String
    let keep: Double
    let onMarkSaved: () -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("You earned")
                        .foregroundStyle(.warmGray)
                    Text(CurrencyFormatter.format(earned))
                        .font(.system(size: 36, weight: .black, design: .rounded))
                }

                Divider()

                VStack(spacing: 8) {
                    Text("Set aside for taxes")
                        .font(.headline)
                    Text(CurrencyFormatter.format(total))
                        .font(.system(size: 32, weight: .bold, design: .rounded))
                        .foregroundStyle(.coralAlert)
                }

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Federal income tax")
                        Spacer()
                        Text(CurrencyFormatter.format(federal))
                    }
                    HStack {
                        Text("Self-employment tax")
                        Spacer()
                        Text(CurrencyFormatter.format(se))
                    }
                    HStack {
                        Text("State tax (\(stateName))")
                        Spacer()
                        Text(CurrencyFormatter.format(state))
                    }
                }
                .font(.body)
                .padding()
                .background(Color.softSage)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Divider()

                HStack {
                    Text("Keep")
                        .font(.headline)
                    Spacer()
                    Text(CurrencyFormatter.format(keep))
                        .font(.title.bold())
                        .foregroundStyle(.moneyGreen)
                }

                Spacer()

                Button {
                    onMarkSaved()
                } label: {
                    Text("Mark as Saved 💰")
                        .primaryButton()
                }
                .accessibilityLabel("Mark tax amount as saved")

                Button {
                    dismiss()
                } label: {
                    Text("Skip for now")
                        .foregroundStyle(.warmGray)
                }
                .accessibilityLabel("Skip saving")
            }
            .padding()
            .navigationTitle("Tax Breakdown")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
