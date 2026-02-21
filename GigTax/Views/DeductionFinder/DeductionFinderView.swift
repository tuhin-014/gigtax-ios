import SwiftUI
import SwiftData

struct DeductionFinderView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var profiles: [UserProfile]
    @Query private var deductions: [Deduction]
    @Query(sort: \Trip.date, order: .reverse) private var trips: [Trip]
    @State private var selectedGigType: GigType = .rideshare

    private var profile: UserProfile? { profiles.first }

    private var mileageDeduction: Double {
        let rate = profile?.mileageRate ?? 0.70
        return trips.filter { $0.classificationRaw == "business" }.reduce(0) { $0 + $1.distanceMiles } * rate
    }

    private var totalDeductions: Double {
        deductions.filter { $0.isChecked }.reduce(0) { $0 + $1.amount } + mileageDeduction
    }

    private var estimatedTaxSavings: Double {
        let rate = profile?.state.taxRate ?? 0.05
        return totalDeductions * (0.22 + rate + 0.153 * 0.9235)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                VStack(spacing: 8) {
                    Text("Deductions found 💰")
                        .font(.headline)
                    Text(CurrencyFormatter.format(totalDeductions))
                        .font(.system(size: 42, weight: .black, design: .rounded))
                        .foregroundStyle(.successTeal)
                    Text("Could save you ~\(CurrencyFormatter.format(estimatedTaxSavings)) in taxes")
                        .font(.subheadline)
                        .foregroundStyle(.warmGray)
                }
                .frame(maxWidth: .infinity)
                .padding()

                if let profile = profile {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(profile.gigTypes) { gig in
                                ChipView(label: gig.displayName, emoji: gig.emoji, isSelected: selectedGigType == gig) {
                                    selectedGigType = gig
                                }
                            }
                            ChipView(label: "Universal", emoji: "🌐", isSelected: selectedGigType == .other) {
                                selectedGigType = .other
                            }
                        }
                        .padding(.horizontal)
                    }
                }

                deductionChecklist

                // Mileage (auto)
                if selectedGigType == .rideshare || selectedGigType == .delivery || selectedGigType == .services {
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(.moneyGreen)
                        VStack(alignment: .leading) {
                            Text("Mileage (auto-calculated)")
                                .font(.subheadline.bold())
                            Text("From Mileage Tracker")
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Text(CurrencyFormatter.format(mileageDeduction))
                            .font(.subheadline.bold())
                            .foregroundStyle(.moneyGreen)
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Deduction Finder")
        .onAppear { ensureDeductions() }
    }

    private var deductionChecklist: some View {
        let items = getDeductionsForGigType(selectedGigType)
        return VStack(spacing: 8) {
            ForEach(items) { deduction in
                DeductionRow(deduction: deduction, modelContext: modelContext)
            }
        }
    }

    private func getDeductionsForGigType(_ gigType: GigType) -> [Deduction] {
        let gigTypeRaw = gigType.rawValue
        return deductions.filter { $0.gigTypeRaw == gigTypeRaw }
    }

    private func ensureDeductions() {
        guard deductions.isEmpty else { return }

        let items: [(GigType, String, String)] = [
            (.rideshare, "Phone bill (business %)", "phoneInternet"),
            (.rideshare, "Phone mount / holder", "supplies"),
            (.rideshare, "Phone charger (car)", "supplies"),
            (.rideshare, "Car washes", "vehicle"),
            (.rideshare, "Car fresheners", "vehicle"),
            (.rideshare, "Tolls", "vehicle"),
            (.rideshare, "Parking fees", "vehicle"),
            (.rideshare, "Roadside assistance (AAA)", "vehicle"),
            (.rideshare, "Dash cam", "supplies"),
            (.rideshare, "Water/snacks for passengers", "supplies"),
            (.rideshare, "Seat covers / floor mats", "vehicle"),
            (.rideshare, "Vehicle inspection fees", "vehicle"),

            (.delivery, "Insulated delivery bags", "supplies"),
            (.delivery, "Phone charger (car)", "supplies"),
            (.delivery, "Phone mount", "supplies"),
            (.delivery, "Tolls", "vehicle"),
            (.delivery, "Parking fees", "vehicle"),
            (.delivery, "Drink carriers", "supplies"),
            (.delivery, "Catering bags", "supplies"),
            (.delivery, "Pizza bags", "supplies"),

            (.freelance, "Home office ($5/sq ft, max $1,500)", "homeOffice"),
            (.freelance, "Internet bill (business %)", "phoneInternet"),
            (.freelance, "Phone bill (business %)", "phoneInternet"),
            (.freelance, "Computer / laptop", "supplies"),
            (.freelance, "Software subscriptions", "professionalServices"),
            (.freelance, "Professional development", "professionalServices"),
            (.freelance, "Office supplies", "supplies"),
            (.freelance, "Professional memberships", "professionalServices"),
            (.freelance, "Business insurance", "insurance"),
            (.freelance, "Marketing / advertising", "marketing"),

            (.reseller, "Platform fees (Etsy, eBay, PayPal)", "professionalServices"),
            (.reseller, "Shipping supplies", "supplies"),
            (.reseller, "Postage / shipping costs", "supplies"),
            (.reseller, "Photography equipment", "supplies"),
            (.reseller, "Craft supplies / materials", "supplies"),
            (.reseller, "Packaging materials", "supplies"),
            (.reseller, "Home office", "homeOffice"),
            (.reseller, "Inventory storage", "homeOffice"),

            (.services, "Tools and equipment", "supplies"),
            (.services, "Work clothes / uniforms", "supplies"),
            (.services, "Safety equipment", "supplies"),
            (.services, "Supplies and materials", "supplies"),
            (.services, "Liability insurance", "insurance"),
            (.services, "Phone bill (business %)", "phoneInternet"),
            (.services, "Professional certifications", "professionalServices"),

            // Universal
            (.other, "Health insurance premiums", "insurance"),
            (.other, "Retirement contributions (SEP IRA/Solo 401k)", "other"),
            (.other, "Self-employment tax deduction (50%)", "other"),
            (.other, "Business banking fees", "other"),
            (.other, "Tax prep software / CPA fees", "professionalServices"),
            (.other, "Continuing education", "professionalServices"),
        ]

        for (gig, name, cat) in items {
            let d = Deduction(gigType: gig, name: name, category: cat)
            modelContext.insert(d)
        }
        try? modelContext.save()
    }
}

struct DeductionRow: View {
    @Bindable var deduction: Deduction
    let modelContext: ModelContext
    @State private var amountText = ""

    var body: some View {
        HStack {
            Button {
                deduction.isChecked.toggle()
                try? modelContext.save()
            } label: {
                Image(systemName: deduction.isChecked ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(deduction.isChecked ? .moneyGreen : .warmGray)
            }
            .accessibilityLabel("\(deduction.name), \(deduction.isChecked ? "checked" : "unchecked")")

            VStack(alignment: .leading) {
                Text(deduction.name)
                    .font(.subheadline)
                    .strikethrough(!deduction.isChecked && deduction.amount == 0 ? false : false)
            }

            Spacer()

            if deduction.isChecked {
                TextField("$0", text: $amountText)
                    .keyboardType(.decimalPad)
                    .frame(width: 80)
                    .textFieldStyle(.roundedBorder)
                    .toolbar {
                        ToolbarItemGroup(placement: .keyboard) {
                            Spacer()
                            Button("Done") {
                                UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                            }
                        }
                    }
                    .onChange(of: amountText) { _, newValue in
                        deduction.amount = Double(newValue) ?? 0
                        try? modelContext.save()
                    }
                    .accessibilityLabel("Amount for \(deduction.name)")
            }

            TooltipButton(text: "This expense is deductible if it's ordinary and necessary for your gig work.")
        }
        .padding(.vertical, 4)
        .onAppear {
            if deduction.amount > 0 {
                amountText = String(format: "%.0f", deduction.amount)
            }
        }
    }
}
