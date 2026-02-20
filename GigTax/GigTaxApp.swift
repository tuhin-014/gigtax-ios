import SwiftUI
import SwiftData

@main
struct GigTaxApp: App {
    let modelContainer: ModelContainer

    init() {
        do {
            let schema = Schema([
                UserProfile.self,
                Trip.self,
                Expense.self,
                Earning.self,
                PiggyBankEntry.self,
                QuarterlyPayment.self,
                Deduction.self,
                HoursLog.self,
                AppConfig.self,
                TaxCalendarEvent.self
            ])
            modelContainer = try ModelContainer(for: schema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(modelContainer)
    }
}
