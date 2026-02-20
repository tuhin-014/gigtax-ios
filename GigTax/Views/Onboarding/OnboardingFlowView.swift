import SwiftUI
import SwiftData

struct OnboardingFlowView: View {
    @Environment(\.modelContext) private var modelContext
    @State private var currentPage = 0
    @State private var selectedGigTypes: Set<GigType> = []
    @State private var filingStatus: FilingStatus = .single
    @State private var selectedState: USState = .california
    @State private var estimatedIncome: Double = 50000
    @State private var hasW2: Bool = false
    @State private var w2Income: Double = 0

    var body: some View {
        TabView(selection: $currentPage) {
            welcomeView.tag(0)
            gigTypesView.tag(1)
            taxProfileView.tag(2)
            snapshotView.tag(3)
        }
        .tabViewStyle(.page(indexDisplayMode: .always))
        .indexViewStyle(.page(backgroundDisplayMode: .always))
    }

    private var welcomeView: some View {
        VStack(spacing: 24) {
            Spacer()
            Text("💰")
                .font(.system(size: 80))
            Text("Hey! Let's save you\nmoney on taxes")
                .font(.system(size: 32, weight: .bold))
                .multilineTextAlignment(.center)
            Text("Takes about 90 seconds. No account needed.")
                .font(.body)
                .foregroundStyle(.warmGray)
            Spacer()
            Button {
                withAnimation { currentPage = 1 }
            } label: {
                Text("Let's go →")
                    .primaryButton()
            }
            .accessibilityLabel("Get started")
        }
        .padding(24)
    }

    private var gigTypesView: some View {
        VStack(spacing: 24) {
            Text("What kind of gig work\ndo you do?")
                .font(.title.bold())
                .multilineTextAlignment(.center)
                .padding(.top, 40)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(GigType.allCases) { gig in
                    ChipView(
                        label: gig.displayName,
                        emoji: gig.emoji,
                        isSelected: selectedGigTypes.contains(gig)
                    ) {
                        if selectedGigTypes.contains(gig) {
                            selectedGigTypes.remove(gig)
                        } else {
                            selectedGigTypes.insert(gig)
                        }
                    }
                }
            }
            .padding(.horizontal)

            Text(selectedGigTypes.isEmpty ? "Select at least one" : "\(selectedGigTypes.count) selected")
                .font(.caption)
                .foregroundStyle(.warmGray)

            Spacer()

            Button {
                withAnimation { currentPage = 2 }
            } label: {
                Text("Continue →")
                    .primaryButton()
            }
            .disabled(selectedGigTypes.isEmpty)
            .accessibilityLabel("Continue to tax profile")
        }
        .padding(24)
    }

    private var taxProfileView: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Your Tax Profile")
                    .font(.title.bold())
                    .padding(.top, 20)

                VStack(alignment: .leading, spacing: 8) {
                    Text("Filing Status")
                        .font(.headline)
                    Picker("Filing Status", selection: $filingStatus) {
                        ForEach(FilingStatus.allCases) { status in
                            Text(status.displayName).tag(status)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityLabel("Select filing status")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("State")
                        .font(.headline)
                    Picker("State", selection: $selectedState) {
                        ForEach(USState.allCases) { state in
                            Text(state.displayName).tag(state)
                        }
                    }
                    .pickerStyle(.menu)
                    .accessibilityLabel("Select state")
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text("Estimated Annual Gig Income")
                        .font(.headline)
                    Text(CurrencyFormatter.format(estimatedIncome))
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundStyle(.moneyGreen)
                    Slider(value: $estimatedIncome, in: 0...200000, step: 5000)
                        .tint(.moneyGreen)
                        .accessibilityLabel("Estimated annual income: \(CurrencyFormatter.format(estimatedIncome))")
                }

                Toggle(isOn: $hasW2) {
                    Text("Do you also have a W-2 job?")
                        .font(.headline)
                }
                .tint(.moneyGreen)
                .accessibilityLabel("Do you have a W-2 job")

                if hasW2 {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Estimated W-2 Income")
                            .font(.subheadline)
                        TextField("W-2 Income", value: $w2Income, format: .currency(code: "USD"))
                            .keyboardType(.decimalPad)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel("W-2 income amount")
                    }
                }

                Text("Don't worry, you can change this anytime")
                    .font(.caption)
                    .foregroundStyle(.warmGray)

                Button {
                    withAnimation { currentPage = 3 }
                } label: {
                    Text("See My Tax Snapshot →")
                        .primaryButton()
                }
                .accessibilityLabel("View tax snapshot")
            }
            .padding(24)
        }
    }

    private var snapshotView: some View {
        let estimate = TaxCalculationService.calculateTaxes(
            totalEarnings: estimatedIncome,
            totalExpenses: 0,
            mileageDeduction: 0,
            filingStatus: filingStatus,
            state: selectedState,
            w2Income: hasW2 ? w2Income : 0
        )
        let rate = estimate.effectiveRate
        let perHundred = rate * 100

        return VStack(spacing: 20) {
            Text("Your Tax Snapshot")
                .font(.title.bold())
                .padding(.top, 20)

            VStack(spacing: 16) {
                Text("Set aside ~\(Int(rate * 100))% of each payment for taxes")
                    .font(.title3.bold())
                    .multilineTextAlignment(.center)

                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Text("Federal income tax")
                        Spacer()
                        Text("\(String(format: "%.1f", estimatedIncome > 0 ? estimate.federalIncomeTax / estimatedIncome * 100 : 0))%")
                    }
                    HStack {
                        Text("Self-employment tax")
                        Spacer()
                        Text("\(String(format: "%.1f", estimatedIncome > 0 ? estimate.selfEmploymentTax / estimatedIncome * 100 : 0))%")
                    }
                    HStack {
                        Text("State tax (\(selectedState.displayName))")
                        Spacer()
                        Text("\(String(format: "%.1f", estimatedIncome > 0 ? estimate.stateTax / estimatedIncome * 100 : 0))%")
                    }
                }
                .font(.body)
                .padding()
                .background(Color.softSage)
                .clipShape(RoundedRectangle(cornerRadius: 12))

                Text("For every $100 you earn, set aside")
                    .font(.body)
                    .foregroundStyle(.warmGray)
                Text("$\(String(format: "%.0f", perHundred))")
                    .font(.system(size: 48, weight: .black, design: .rounded))
                    .foregroundStyle(.moneyGreen)
            }
            .cardStyle()

            Spacer()

            Button {
                completeOnboarding()
            } label: {
                Text("Start Tracking →")
                    .primaryButton()
            }
            .accessibilityLabel("Start tracking and complete setup")
        }
        .padding(24)
    }

    private func completeOnboarding() {
        let profile = UserProfile()
        profile.gigTypes = Array(selectedGigTypes)
        profile.filingStatus = filingStatus
        profile.state = selectedState
        profile.estimatedAnnualIncome = estimatedIncome
        profile.hasW2Income = hasW2
        profile.estimatedW2Income = w2Income
        profile.onboardingCompletedAt = Date()
        modelContext.insert(profile)

        let config = AppConfig()
        modelContext.insert(config)

        NotificationService.requestPermission()
        try? modelContext.save()
    }
}
