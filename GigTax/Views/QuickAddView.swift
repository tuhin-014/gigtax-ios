import SwiftUI

struct QuickAddView: View {
    @State private var showAddEarning = false
    @State private var showAddExpense = false
    @State private var showLogHours = false

    var body: some View {
        VStack(spacing: 20) {
            Text("Quick Add")
                .font(.title.bold())
                .padding(.top, 20)

            Text("What would you like to log?")
                .foregroundStyle(.warmGray)

            VStack(spacing: 16) {
                Button {
                    showAddEarning = true
                } label: {
                    HStack {
                        Image(systemName: "dollarsign.circle.fill")
                            .font(.title)
                            .foregroundStyle(.goldAccent)
                        VStack(alignment: .leading) {
                            Text("Log Earnings")
                                .font(.headline)
                            Text("Record income from a gig platform")
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.warmGray)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .foregroundStyle(.primary)
                .accessibilityLabel("Log earnings from a gig platform")

                Button {
                    showAddExpense = true
                } label: {
                    HStack {
                        Image(systemName: "receipt")
                            .font(.title)
                            .foregroundStyle(.coralAlert)
                        VStack(alignment: .leading) {
                            Text("Add Expense")
                                .font(.headline)
                            Text("Log a business expense with receipt")
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.warmGray)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .foregroundStyle(.primary)
                .accessibilityLabel("Add a business expense")

                Button {
                    showLogHours = true
                } label: {
                    HStack {
                        Image(systemName: "clock.fill")
                            .font(.title)
                            .foregroundStyle(.moneyGreen)
                        VStack(alignment: .leading) {
                            Text("Log Hours")
                                .font(.headline)
                            Text("Track hours for real hourly rate")
                                .font(.caption)
                                .foregroundStyle(.warmGray)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .foregroundStyle(.warmGray)
                    }
                    .padding()
                    .background(.regularMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .foregroundStyle(.primary)
                .accessibilityLabel("Log hours worked")
            }
            .padding(.horizontal)

            Spacer()
        }
        .navigationTitle("Log")
        .sheet(isPresented: $showAddEarning) { AddEarningView() }
        .sheet(isPresented: $showAddExpense) { AddExpenseView() }
        .sheet(isPresented: $showLogHours) { AddHoursView() }
    }
}
