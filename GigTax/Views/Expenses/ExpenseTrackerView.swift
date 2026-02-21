import SwiftUI
import SwiftData
import PhotosUI

struct ExpenseTrackerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var searchText = ""
    @State private var selectedCategory: ExpenseCategory? = nil
    @State private var showAddExpense = false
    @State private var editingExpense: Expense?

    private var ytdTotal: Double {
        let startOfYear = Calendar.current.date(from: Calendar.current.dateComponents([.year], from: Date()))!
        return expenses.filter { $0.date >= startOfYear }.reduce(0) { $0 + $1.amount }
    }

    private var filteredExpenses: [Expense] {
        var result = expenses
        if let cat = selectedCategory {
            let catRaw = cat.rawValue
            result = result.filter { $0.categoryRaw == catRaw }
        }
        if !searchText.isEmpty {
            let query = searchText.lowercased()
            result = result.filter { $0.expenseDescription.lowercased().contains(query) }
        }
        return result
    }

    private var categoryBreakdown: [(category: ExpenseCategory, total: Double)] {
        var dict: [ExpenseCategory: Double] = [:]
        for e in expenses {
            dict[e.category, default: 0] += e.amount
        }
        return dict.map { ($0.key, $0.value) }.sorted { $0.total > $1.total }
    }

    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Total Expenses YTD")
                    .font(.caption)
                    .foregroundStyle(.warmGray)
                Text(CurrencyFormatter.format(ytdTotal))
                    .font(.system(size: 36, weight: .black, design: .rounded))
            }
            .padding()

            // M4: Expense category pie chart
            if !categoryBreakdown.isEmpty {
                ExpensePieChart(breakdown: categoryBreakdown, total: expenses.reduce(0) { $0 + $1.amount }) { cat in
                    selectedCategory = cat
                }
                .frame(height: 200)
                .padding(.horizontal)
                .padding(.bottom, 8)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack {
                    ChipView(label: "All", emoji: "", isSelected: selectedCategory == nil) {
                        selectedCategory = nil
                    }
                    ForEach(ExpenseCategory.allCases) { cat in
                        ChipView(label: cat.displayName, emoji: cat.emoji, isSelected: selectedCategory == cat) {
                            selectedCategory = cat
                        }
                    }
                }
                .padding(.horizontal)
            }

            List {
                ForEach(filteredExpenses) { expense in
                    ExpenseRow(expense: expense)
                        .contentShape(Rectangle())
                        .onTapGesture { editingExpense = expense }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        modelContext.delete(filteredExpenses[index])
                    }
                    try? modelContext.save()
                }
            }
            .listStyle(.plain)
            .searchable(text: $searchText, prompt: "Search expenses")
        }
        .navigationTitle("Expenses")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showAddExpense = true
                } label: {
                    Image(systemName: "plus")
                }
                .accessibilityLabel("Add expense")
            }
        }
        .sheet(isPresented: $showAddExpense) {
            AddExpenseView()
        }
        .sheet(item: $editingExpense) { expense in
            EditExpenseView(expense: expense)
        }
    }
}

struct ExpenseRow: View {
    let expense: Expense
    var body: some View {
        HStack {
            Text(expense.category.emoji)
                .font(.title2)
            VStack(alignment: .leading) {
                Text(expense.expenseDescription.isEmpty ? expense.category.displayName : expense.expenseDescription)
                    .font(.subheadline)
                Text(expense.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.warmGray)
            }
            Spacer()
            Text(CurrencyFormatter.format(expense.amount))
                .font(.subheadline.bold())
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(expense.category.displayName), \(CurrencyFormatter.format(expense.amount))")
    }
}

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @State private var amount: Double = 0
    @State private var amountText = ""
    @State private var category: ExpenseCategory = .other
    @State private var description = ""
    @State private var date = Date()
    @State private var notes = ""
    @State private var isRecurring = false
    @State private var recurringFrequency: RecurringFrequency = .monthly
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var receiptImage: Image?
    @State private var receiptPhotoPath: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("$0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                        .accessibilityLabel("Expense amount")
                }

                Section("Category") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(ExpenseCategory.allCases) { cat in
                                ChipView(label: cat.displayName, emoji: cat.emoji, isSelected: category == cat) {
                                    category = cat
                                }
                            }
                        }
                    }
                }

                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                        .accessibilityLabel("Expense date")
                    TextField("Description", text: $description)
                        .accessibilityLabel("Expense description")
                    TextField("Notes (optional)", text: $notes)
                        .accessibilityLabel("Additional notes")
                }

                Section("Receipt") {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        if let receiptImage {
                            receiptImage
                                .resizable()
                                .scaledToFit()
                                .frame(maxHeight: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        } else {
                            Label("Attach Receipt Photo", systemImage: "camera")
                        }
                    }
                    .accessibilityLabel("Attach receipt photo")
                    .onChange(of: selectedPhoto) { _, newItem in
                        Task {
                            if let data = try? await newItem?.loadTransferable(type: Data.self),
                               let uiImage = UIImage(data: data) {
                                receiptImage = Image(uiImage: uiImage)
                                // Save to documents
                                let filename = "\(UUID().uuidString).jpg"
                                let docsDir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                                let fileURL = docsDir.appendingPathComponent(filename)
                                if let jpegData = uiImage.jpegData(compressionQuality: 0.8) {
                                    try? jpegData.write(to: fileURL)
                                    receiptPhotoPath = filename
                                }
                            }
                        }
                    }
                }

                Section {
                    Toggle("This repeats", isOn: $isRecurring)
                        .tint(.moneyGreen)
                        .accessibilityLabel("Recurring expense")
                    if isRecurring {
                        Picker("Frequency", selection: $recurringFrequency) {
                            Text("Weekly").tag(RecurringFrequency.weekly)
                            Text("Monthly").tag(RecurringFrequency.monthly)
                        }
                        .accessibilityLabel("Recurring frequency")
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .accessibilityLabel("Cancel")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let parsedAmount = Double(amountText) ?? 0
                        let expense = Expense(amount: parsedAmount, category: category, description: description, date: date)
                        expense.notes = notes.isEmpty ? nil : notes
                        expense.receiptPhotoPath = receiptPhotoPath
                        expense.isRecurring = isRecurring
                        expense.recurringFrequency = isRecurring ? recurringFrequency : nil
                        modelContext.insert(expense)
                        try? modelContext.save()
                        dismiss()
                    }
                    .disabled(amountText.isEmpty)
                    .accessibilityLabel("Save expense")
                }
            }
        }
    }
}

struct EditExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Bindable var expense: Expense
    @State private var amountText: String
    @State private var category: ExpenseCategory
    @State private var description: String
    @State private var date: Date
    @State private var notes: String

    init(expense: Expense) {
        self.expense = expense
        _amountText = State(initialValue: String(format: "%.2f", expense.amount))
        _category = State(initialValue: expense.category)
        _description = State(initialValue: expense.expenseDescription)
        _date = State(initialValue: expense.date)
        _notes = State(initialValue: expense.notes ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    TextField("$0.00", text: $amountText)
                        .keyboardType(.decimalPad)
                        .font(.system(size: 36, weight: .bold, design: .rounded))
                }
                Section("Category") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack {
                            ForEach(ExpenseCategory.allCases) { cat in
                                ChipView(label: cat.displayName, emoji: cat.emoji, isSelected: category == cat) {
                                    category = cat
                                }
                            }
                        }
                    }
                }
                Section("Details") {
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                    TextField("Description", text: $description)
                    TextField("Notes", text: $notes)
                }
            }
            .navigationTitle("Edit Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        expense.amount = Double(amountText) ?? 0
                        expense.category = category
                        expense.expenseDescription = description
                        expense.date = date
                        expense.notes = notes.isEmpty ? nil : notes
                        try? modelContext.save()
                        dismiss()
                    }
                }
            }
        }
    }
}

// M4: Simple pie chart for expense categories
struct ExpensePieChart: View {
    let breakdown: [(category: ExpenseCategory, total: Double)]
    let total: Double
    let onTapCategory: (ExpenseCategory) -> Void

    private let colors: [Color] = [.moneyGreen, .goldAccent, .deepNavy, .coralAlert, .successTeal, .warmGray, .softSage, Color.purple]

    var body: some View {
        HStack(spacing: 16) {
            // Pie
            GeometryReader { geo in
                let size = min(geo.size.width, geo.size.height)
                ZStack {
                    let slices = computeSlices()
                    ForEach(Array(slices.enumerated()), id: \.offset) { index, slice in
                        PieSlice(startAngle: slice.start, endAngle: slice.end)
                            .fill(colors[index % colors.count])
                            .onTapGesture { onTapCategory(slice.category) }
                    }
                }
                .frame(width: size, height: size)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: 140)

            // Legend
            VStack(alignment: .leading, spacing: 4) {
                ForEach(Array(breakdown.prefix(6).enumerated()), id: \.offset) { index, item in
                    HStack(spacing: 6) {
                        Circle()
                            .fill(colors[index % colors.count])
                            .frame(width: 10, height: 10)
                        Text(item.category.displayName)
                            .font(.caption2)
                        Spacer()
                        Text(total > 0 ? "\(Int(item.total / total * 100))%" : "0%")
                            .font(.caption2)
                            .foregroundStyle(.warmGray)
                    }
                    .onTapGesture { onTapCategory(item.category) }
                }
            }
        }
    }

    private struct SliceData {
        let category: ExpenseCategory
        let start: Angle
        let end: Angle
    }

    private func computeSlices() -> [SliceData] {
        guard total > 0 else { return [] }
        var current = Angle.zero
        return breakdown.map { item in
            let angle = Angle(degrees: 360 * item.total / total)
            let slice = SliceData(category: item.category, start: current, end: current + angle)
            current = current + angle
            return slice
        }
    }
}

struct PieSlice: Shape {
    let startAngle: Angle
    let endAngle: Angle

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = min(rect.width, rect.height) / 2
        var path = Path()
        path.move(to: center)
        path.addArc(center: center, radius: radius, startAngle: startAngle - .degrees(90), endAngle: endAngle - .degrees(90), clockwise: false)
        path.closeSubpath()
        return path
    }
}
