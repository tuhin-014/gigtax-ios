import SwiftUI
import SwiftData

struct QuarterlyEstimatorView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query(sort: \QuarterlyPayment.dueDate) private var payments: [QuarterlyPayment]
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]

    private var profile: UserProfile? { profiles.first }

    @State private var showPaymentAlert = false
    @State private var paymentAmountText = ""
    @State private var paymentTarget: QuarterlyPayment?

    private var currentYearPayments: [QuarterlyPayment] {
        let year = Calendar.current.component(.year, from: Date())
        return payments.filter { $0.year == year }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                nextPaymentCard
                quarterlyCards
                penaltyInfo
            }
            .padding()
        }
        .navigationTitle("Quarterly Taxes")
        .onAppear {
            ensureQuarterlyPayments()
            recalculateEstimates()
        }
        .alert("Enter Amount Paid", isPresented: $showPaymentAlert) {
            TextField("Amount", text: $paymentAmountText)
                .keyboardType(.decimalPad)
            Button("Cancel", role: .cancel) { }
            Button("Mark Paid") {
                if let target = paymentTarget {
                    target.paidAmount = Double(paymentAmountText) ?? target.estimatedAmount
                    target.paidDate = Date()
                    try? modelContext.save()
                }
            }
        } message: {
            Text("Enter the actual amount you paid (estimated: \(CurrencyFormatter.format(paymentTarget?.estimatedAmount ?? 0)))")
        }
    }

    @ViewBuilder
    private var nextPaymentCard: some View {
        if let next = currentYearPayments.first(where: { !$0.isPaid && $0.dueDate >= Date() }) {
            let daysUntil = Calendar.current.dateComponents([.day], from: Date(), to: next.dueDate).day ?? 0
            VStack(spacing: 12) {
                Text("Q\(next.quarter) Estimated Payment")
                    .font(.headline)
                    .foregroundStyle(.white.opacity(0.9))
                Text(CurrencyFormatter.format(next.estimatedAmount))
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                Text("Due: \(next.dueDate, style: .date)")
                    .foregroundStyle(.white.opacity(0.8))
                Text("\(daysUntil) days away")
                    .font(.subheadline.bold())
                    .foregroundStyle(daysUntil <= 30 ? .yellow : .white.opacity(0.8))

                Button {
                    paymentTarget = next
                    paymentAmountText = String(format: "%.2f", next.estimatedAmount)
                    showPaymentAlert = true
                } label: {
                    Text("Mark as Paid ✅")
                        .font(.headline)
                        .foregroundStyle(.deepNavy)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .accessibilityLabel("Mark Q\(next.quarter) payment as paid")
            }
            .frame(maxWidth: .infinity)
            .padding(24)
            .background(
                LinearGradient(colors: [.deepNavy, daysUntil <= 30 ? .coralAlert : .moneyGreen], startPoint: .topLeading, endPoint: .bottomTrailing)
            )
            .clipShape(RoundedRectangle(cornerRadius: 20))
        }
    }

    private var quarterlyCards: some View {
        VStack(spacing: 12) {
            Text("All Quarters")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(currentYearPayments) { payment in
                HStack {
                    VStack(alignment: .leading) {
                        Text("Q\(payment.quarter)")
                            .font(.headline)
                        Text(payment.dueDate, style: .date)
                            .font(.caption)
                            .foregroundStyle(.warmGray)
                    }
                    Spacer()
                    VStack(alignment: .trailing) {
                        Text(CurrencyFormatter.format(payment.estimatedAmount))
                            .font(.subheadline.bold())
                        if payment.isPaid {
                            Text("Paid ✅")
                                .font(.caption)
                                .foregroundStyle(.moneyGreen)
                        } else if payment.isMissed {
                            Text("Missed ⚠️")
                                .font(.caption)
                                .foregroundStyle(.coralAlert)
                        } else {
                            Text("Upcoming")
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                    }
                }
                .padding()
                .background(payment.isPaid ? Color.softSage : Color(.systemGray6))
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Quarter \(payment.quarter), \(CurrencyFormatter.format(payment.estimatedAmount)), \(payment.isPaid ? "paid" : payment.isMissed ? "missed" : "upcoming")")
            }
        }
    }

    private var penaltyInfo: some View {
        let missed = currentYearPayments.filter { $0.isMissed }
        return Group {
            if !missed.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("⚠️ Underpayment Penalty Estimate")
                        .font(.headline)
                    let totalMissed = missed.reduce(0.0) { $0 + $1.estimatedAmount }
                    let penaltyRate = 0.08
                    let estimatedPenalty = totalMissed * penaltyRate * 0.25
                    Text("Estimated penalty: ~\(CurrencyFormatter.format(estimatedPenalty))")
                        .foregroundStyle(.coralAlert)
                    Text("Don't worry — the penalty is usually small. Here's how to minimize it: make your next payment on time and include any shortfall.")
                        .font(.caption)
                        .foregroundStyle(.warmGray)
                }
                .cardStyle()
            }
        }
    }

    private func ensureQuarterlyPayments() {
        let year = Calendar.current.component(.year, from: Date())
        guard currentYearPayments.isEmpty else { return }
        guard let profile = profile else { return }

        let totalEarnings = earnings.reduce(0) { $0 + $1.netAmount }
        let totalExpenses = expenses.reduce(0) { $0 + $1.amount }
        let mileageDeduction = trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * profile.mileageRate

        let daysElapsed = max(1, Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1)
        let annualized = (totalEarnings / Double(daysElapsed)) * 365
        let estimate = TaxCalculationService.calculateTaxes(
            totalEarnings: max(annualized, profile.estimatedAnnualIncome),
            totalExpenses: totalExpenses,
            mileageDeduction: mileageDeduction,
            filingStatus: profile.filingStatus,
            state: profile.state,
            w2Income: profile.hasW2Income ? profile.estimatedW2Income : 0
        )
        let quarterly = estimate.quarterlyPayment

        let dueDates: [(Int, Date)] = [
            (1, makeDate(year: year, month: 4, day: 15)),
            (2, makeDate(year: year, month: 6, day: 15)),
            (3, makeDate(year: year, month: 9, day: 15)),
            (4, makeDate(year: year + 1, month: 1, day: 15))
        ]

        for (q, date) in dueDates {
            let payment = QuarterlyPayment(year: year, quarter: q, estimatedAmount: quarterly, dueDate: date)
            modelContext.insert(payment)
            NotificationService.scheduleQuarterlyReminder(quarter: q, dueDate: date, amount: quarterly)
        }
        try? modelContext.save()
    }

    private func recalculateEstimates() {
        guard !currentYearPayments.isEmpty, let profile = profile else { return }
        // Only update unpaid quarters
        let unpaid = currentYearPayments.filter { !$0.isPaid }
        guard !unpaid.isEmpty else { return }

        let totalEarnings = earnings.reduce(0) { $0 + $1.netAmount }
        let totalExpenses = expenses.reduce(0) { $0 + $1.amount }
        let mileageDeduction = trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * profile.mileageRate

        let daysElapsed = max(1, Calendar.current.ordinality(of: .day, in: .year, for: Date()) ?? 1)
        let annualized = (totalEarnings / Double(daysElapsed)) * 365
        let estimate = TaxCalculationService.calculateTaxes(
            totalEarnings: max(annualized, profile.estimatedAnnualIncome),
            totalExpenses: totalExpenses,
            mileageDeduction: mileageDeduction,
            filingStatus: profile.filingStatus,
            state: profile.state,
            w2Income: profile.hasW2Income ? profile.estimatedW2Income : 0
        )

        let paidTotal = currentYearPayments.filter { $0.isPaid }.reduce(0.0) { $0 + ($1.paidAmount ?? 0) }
        let remaining = max(0, estimate.totalTax - paidTotal)
        let perQuarter = remaining / Double(unpaid.count)

        for payment in unpaid {
            payment.estimatedAmount = perQuarter
        }
        try? modelContext.save()
    }

    private func makeDate(year: Int, month: Int, day: Int) -> Date {
        var components = DateComponents()
        components.year = year
        components.month = month
        components.day = day
        return Calendar.current.date(from: components) ?? Date()
    }
}
