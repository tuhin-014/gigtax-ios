import SwiftUI
import SwiftData

struct StandardVsActualView: View {
    @Query private var profiles: [UserProfile]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @State private var gasAmount: Double = 0
    @State private var insuranceAmount: Double = 0
    @State private var maintenanceAmount: Double = 0
    @State private var depreciationAmount: Double = 0
    @State private var registrationAmount: Double = 0
    @State private var leaseAmount: Double = 0
    @State private var loanInterest: Double = 0
    @State private var carWash: Double = 0
    @State private var totalMiles: Double = 0

    private var profile: UserProfile? { profiles.first }

    private var businessMiles: Double {
        trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles }
    }

    private var standardDeduction: Double {
        businessMiles * (profile?.mileageRate ?? 0.70)
    }

    private var businessUsePercentage: Double {
        guard totalMiles > 0 else { return 0 }
        return min(1, businessMiles / totalMiles)
    }

    private var actualTotal: Double {
        (gasAmount + insuranceAmount + maintenanceAmount + depreciationAmount + registrationAmount + leaseAmount + loanInterest + carWash) * businessUsePercentage
    }

    private var difference: Double { actualTotal - standardDeduction }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Comparison
                HStack(spacing: 12) {
                    VStack(spacing: 8) {
                        Text("STANDARD MILEAGE")
                            .font(.caption.bold())
                            .foregroundStyle(.warmGray)
                        Text(String(format: "%.0f miles", businessMiles))
                            .font(.subheadline)
                        Text("× $\(String(format: "%.2f", profile?.mileageRate ?? 0.70))/mile")
                            .font(.caption)
                            .foregroundStyle(.warmGray)
                        Text(CurrencyFormatter.format(standardDeduction))
                            .font(.title2.bold())
                            .foregroundStyle(.moneyGreen)
                    }
                    .frame(maxWidth: .infinity)
                    .cardStyle()

                    VStack(spacing: 8) {
                        Text("ACTUAL EXPENSES")
                            .font(.caption.bold())
                            .foregroundStyle(.warmGray)
                        Text("\(String(format: "%.0f", businessUsePercentage * 100))% business use")
                            .font(.subheadline)
                        Text("of total expenses")
                            .font(.caption)
                            .foregroundStyle(.warmGray)
                        Text(CurrencyFormatter.format(actualTotal))
                            .font(.title2.bold())
                            .foregroundStyle(.moneyGreen)
                    }
                    .frame(maxWidth: .infinity)
                    .cardStyle()
                }

                // Recommendation
                VStack(spacing: 8) {
                    if actualTotal > standardDeduction {
                        Text("📊 Actual Expenses saves you \(CurrencyFormatter.format(difference)) more!")
                            .font(.headline)
                            .foregroundStyle(.successTeal)
                    } else {
                        Text("📊 Standard Mileage is better — simpler AND saves more!")
                            .font(.headline)
                            .foregroundStyle(.moneyGreen)
                    }
                    TooltipButton(text: "Standard Mileage: Multiply business miles × $0.70. Simple. Actual Expenses: Track every car cost, multiply by business use %. More work but sometimes bigger deduction.")
                }
                .cardStyle()

                // Actual expenses input
                VStack(alignment: .leading, spacing: 12) {
                    Text("Actual Vehicle Expenses")
                        .font(.headline)

                    expenseField("Total miles driven (all)", value: $totalMiles)
                    expenseField("Gas / fuel", value: $gasAmount)
                    expenseField("Insurance", value: $insuranceAmount)
                    expenseField("Maintenance & repairs", value: $maintenanceAmount)
                    expenseField("Depreciation", value: $depreciationAmount)
                    expenseField("Registration & license", value: $registrationAmount)
                    expenseField("Lease payments", value: $leaseAmount)
                    expenseField("Car loan interest", value: $loanInterest)
                    expenseField("Car wash", value: $carWash)
                }
                .cardStyle()

                // Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("⚠️ Important Notes")
                        .font(.headline)
                    Text("• If you used standard mileage in year 1, you can switch to actual later")
                    Text("• If you used actual with depreciation, you usually can't switch back")
                    Text("• 💡 Most gig workers benefit from standard mileage")
                }
                .font(.caption)
                .foregroundStyle(.warmGray)
                .cardStyle()
            }
            .padding()
        }
        .navigationTitle("Standard vs Actual")
    }

    private func expenseField(_ label: String, value: Binding<Double>) -> some View {
        HStack {
            Text(label)
                .font(.subheadline)
            Spacer()
            TextField("$0", value: value, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 100)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel(label)
        }
    }
}
