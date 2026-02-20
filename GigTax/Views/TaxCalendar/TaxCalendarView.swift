import SwiftUI
import SwiftData

struct TaxCalendarView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \TaxCalendarEvent.date) private var events: [TaxCalendarEvent]
    @State private var showAddEvent = false

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(events) { event in
                    TaxCalendarRow(event: event, modelContext: modelContext)
                }

                if events.isEmpty {
                    EmptyStateView(emoji: "📅", title: "No deadlines", message: "Tax deadlines will appear here")
                }
            }
            .padding()
        }
        .navigationTitle("Tax Calendar")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddEvent = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add custom deadline")
            }
        }
        .sheet(isPresented: $showAddEvent) {
            AddTaxEventView()
        }
        .onAppear { ensureDefaultEvents() }
    }

    private func ensureDefaultEvents() {
        guard events.isEmpty else { return }
        let year = Calendar.current.component(.year, from: Date())
        let defaults: [(String, String, Int, Int)] = [
            ("Q4 Estimated Payment Due", "Prior year Q4 payment deadline", 1, 15),
            ("1099 Forms Deadline", "Platforms must send 1099s by this date", 1, 31),
            ("Q1 Estimated Payment Due", "Current year Q1 payment", 4, 15),
            ("Tax Filing Deadline", "Federal return due", 4, 15),
            ("IRA/SEP Contribution Deadline", "Last day for prior year contributions", 4, 15),
            ("Q2 Estimated Payment Due", "Current year Q2 payment", 6, 15),
            ("Q3 Estimated Payment Due", "Current year Q3 payment", 9, 15),
            ("Extension Filing Deadline", "If extension was filed", 10, 15),
        ]

        for (title, desc, month, day) in defaults {
            var components = DateComponents()
            components.year = year
            components.month = month
            components.day = day
            let date = Calendar.current.date(from: components) ?? Date()
            let event = TaxCalendarEvent(title: title, description: desc, date: date)
            modelContext.insert(event)
        }
        try? modelContext.save()
    }
}

struct TaxCalendarRow: View {
    @Bindable var event: TaxCalendarEvent
    let modelContext: ModelContext

    var body: some View {
        let isPast = event.date < Date()
        HStack {
            VStack(alignment: .center, spacing: 2) {
                Text(event.date, format: .dateTime.month(.abbreviated))
                    .font(.caption.bold())
                    .foregroundStyle(isPast ? .warmGray : .coralAlert)
                Text(event.date, format: .dateTime.day())
                    .font(.title2.bold())
                    .foregroundStyle(isPast ? .warmGray : .primary)
            }
            .frame(width: 50)

            VStack(alignment: .leading, spacing: 4) {
                Text(event.title)
                    .font(.subheadline.bold())
                    .foregroundStyle(isPast && !event.isCompleted ? .warmGray : .primary)
                Text(event.eventDescription)
                    .font(.caption)
                    .foregroundStyle(.warmGray)
                if !isPast {
                    let days = Calendar.current.dateComponents([.day], from: Date(), to: event.date).day ?? 0
                    Text("\(days) days away")
                        .font(.caption2)
                        .foregroundStyle(.coralAlert)
                }
            }

            Spacer()

            Button {
                event.isCompleted.toggle()
                try? modelContext.save()
            } label: {
                Image(systemName: event.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundStyle(event.isCompleted ? .moneyGreen : .warmGray)
                    .font(.title3)
            }
            .accessibilityLabel("\(event.title), \(event.isCompleted ? "completed" : "not completed")")
        }
        .padding()
        .background(event.isCompleted ? Color.softSage : Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .opacity(isPast && !event.isCompleted ? 0.6 : 1)
    }
}

struct AddTaxEventView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var description = ""
    @State private var date = Date()

    var body: some View {
        NavigationStack {
            Form {
                TextField("Title", text: $title)
                    .accessibilityLabel("Event title")
                TextField("Description", text: $description)
                    .accessibilityLabel("Event description")
                DatePicker("Date", selection: $date, displayedComponents: .date)
                    .accessibilityLabel("Event date")
            }
            .navigationTitle("Add Deadline")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let event = TaxCalendarEvent(title: title, description: description, date: date, isCustom: true)
                        modelContext.insert(event)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(title.isEmpty)
                    .accessibilityLabel("Save deadline")
                }
            }
        }
    }
}
