import SwiftUI
import SwiftData

struct TaxReportsView: View {
    @Query(sort: \Earning.date, order: .reverse) private var earnings: [Earning]
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @Query private var profiles: [UserProfile]
    @Query(sort: \QuarterlyPayment.dueDate) private var quarterlyPayments: [QuarterlyPayment]

    private var profile: UserProfile? { profiles.first }

    let reports = [
        ("Schedule C Summary", "doc.text.fill", "Revenue, expenses, net profit matching IRS Schedule C"),
        ("Mileage Log", "car.fill", "IRS-compliant date, destination, purpose, miles"),
        ("Expense Report", "receipt", "All expenses by category with dates and amounts"),
        ("Earnings Summary", "dollarsign.circle.fill", "All earnings by platform with totals"),
        ("Annual Tax Summary", "chart.bar.fill", "Combined overview of the full tax year"),
        ("1099-K Reconciliation", "doc.on.doc.fill", "Earnings by platform vs expected 1099-K")
    ]

    var body: some View {
        List {
            ForEach(reports, id: \.0) { report in
                Button {
                    generateAndShare(reportName: report.0)
                } label: {
                    HStack {
                        Image(systemName: report.1)
                            .foregroundStyle(.moneyGreen)
                            .frame(width: 30)
                        VStack(alignment: .leading) {
                            Text(report.0)
                                .font(.subheadline.bold())
                                .foregroundStyle(.primary)
                            Text(report.2)
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Image(systemName: "square.and.arrow.up")
                            .foregroundStyle(.warmGray)
                    }
                }
                .accessibilityLabel("Generate \(report.0) report")
            }
        }
        .navigationTitle("Tax Reports")
    }

    private func generateAndShare(reportName: String) {
        let year = Calendar.current.component(.year, from: Date())
        let dateRange = "Jan 1 – Dec 31, \(year)"
        let pdfData: Data

        switch reportName {
        case "Schedule C Summary":
            let totalEarnings = earnings.reduce(0) { $0 + $1.grossAmount }
            let totalFees = earnings.reduce(0) { $0 + $1.platformFees }
            var expensesByCategory: [String: Double] = [:]
            for e in expenses {
                expensesByCategory[e.categoryRaw, default: 0] += e.amount
            }
            let mileageDed = trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * (profile?.mileageRate ?? 0.70)
            pdfData = PDFReportService.generateScheduleCSummary(
                earnings: totalEarnings, platformFees: totalFees, expenses: expensesByCategory, mileageDeduction: mileageDed, dateRange: dateRange
            )

        case "Mileage Log":
            let businessTrips = trips.filter { $0.classificationRaw == "business" }
            let tripData = businessTrips.map { (date: $0.date, destination: $0.endAddress ?? "N/A", purpose: $0.purpose, miles: $0.distanceMiles) }
            pdfData = PDFReportService.generateMileageLog(trips: tripData, dateRange: dateRange)

        case "Expense Report":
            let rows = expenses.map { ("\($0.category.displayName) — \($0.expenseDescription)", CurrencyFormatter.format($0.amount)) }
            let total = expenses.reduce(0) { $0 + $1.amount }
            pdfData = PDFReportService.generateGenericReport(title: "Expense Report", rows: rows + [("TOTAL", CurrencyFormatter.format(total))], dateRange: dateRange)

        case "Earnings Summary":
            var byPlatform: [String: Double] = [:]
            for e in earnings { byPlatform[e.platform, default: 0] += e.netAmount }
            let rows = byPlatform.sorted { $0.value > $1.value }.map { ($0.key, CurrencyFormatter.format($0.value)) }
            let total = earnings.reduce(0) { $0 + $1.netAmount }
            pdfData = PDFReportService.generateGenericReport(title: "Earnings Summary", rows: rows + [("TOTAL", CurrencyFormatter.format(total))], dateRange: dateRange)

        case "Annual Tax Summary":
            let totalEarnings = earnings.reduce(0) { $0 + $1.netAmount }
            let totalExpenses = expenses.reduce(0) { $0 + $1.amount }
            let mileageDed = trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * (profile?.mileageRate ?? 0.70)
            let estimate = TaxCalculationService.calculateTaxes(
                totalEarnings: totalEarnings, totalExpenses: totalExpenses, mileageDeduction: mileageDed,
                filingStatus: profile?.filingStatus ?? .single, state: profile?.state ?? .california
            )
            let rows: [(String, String)] = [
                ("Total Earnings", CurrencyFormatter.format(totalEarnings)),
                ("Total Expenses", CurrencyFormatter.format(totalExpenses)),
                ("Mileage Deduction", CurrencyFormatter.format(mileageDed)),
                ("Net Earnings", CurrencyFormatter.format(estimate.netEarnings)),
                ("Federal Income Tax", CurrencyFormatter.format(estimate.federalIncomeTax)),
                ("Self-Employment Tax", CurrencyFormatter.format(estimate.selfEmploymentTax)),
                ("State Tax", CurrencyFormatter.format(estimate.stateTax)),
                ("Total Estimated Tax", CurrencyFormatter.format(estimate.totalTax)),
                ("Effective Rate", String(format: "%.1f%%", estimate.effectiveRate * 100)),
                ("Quarterly Payment", CurrencyFormatter.format(estimate.quarterlyPayment))
            ]
            pdfData = PDFReportService.generateGenericReport(title: "Annual Tax Summary", rows: rows, dateRange: dateRange)

        default: // 1099-K Reconciliation
            var byPlatform: [String: Double] = [:]
            for e in earnings { byPlatform[e.platform, default: 0] += e.grossAmount }
            let rows = byPlatform.sorted { $0.value > $1.value }.map { ("\($0.key)\($0.value >= 5000 ? " — 1099-K expected" : "")", CurrencyFormatter.format($0.value)) }
            pdfData = PDFReportService.generateGenericReport(title: "1099-K Reconciliation", rows: rows, dateRange: dateRange)
        }

        // Share
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(reportName.replacingOccurrences(of: " ", with: "_")).pdf")
        try? pdfData.write(to: tempURL)
        ShareService.share(items: [tempURL])
    }
}
