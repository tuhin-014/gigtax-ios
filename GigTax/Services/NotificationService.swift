import Foundation
import UserNotifications

struct NotificationService {
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { _, _ in }
    }

    static func scheduleQuarterlyReminder(quarter: Int, dueDate: Date, amount: Double) {
        let center = UNUserNotificationCenter.current()
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency

        for daysBefore in [7, 3, 1] {
            guard let triggerDate = Calendar.current.date(byAdding: .day, value: -daysBefore, to: dueDate) else { continue }
            let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate)

            let content = UNMutableNotificationContent()
            content.title = "Q\(quarter) Estimated Payment"
            content.body = "Your Q\(quarter) payment of \(formatter.string(from: NSNumber(value: amount)) ?? "$\(Int(amount))") is due in \(daysBefore) day\(daysBefore == 1 ? "" : "s")."
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
            let request = UNNotificationRequest(identifier: "quarterly-q\(quarter)-\(daysBefore)d", content: content, trigger: trigger)
            center.add(request)
        }
    }

    static func scheduleWeeklyMileageSummary(miles: Double, deduction: Double) {
        let content = UNMutableNotificationContent()
        content.title = "Weekly Mileage Summary 🚗"
        content.body = "This week: \(String(format: "%.0f", miles)) miles = $\(String(format: "%.0f", deduction)) in deductions"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.weekday = 1
        dateComponents.hour = 18

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "weekly-mileage", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func scheduleMonthlyEarningsSummary(amount: Double, platformCount: Int) {
        let content = UNMutableNotificationContent()
        content.title = "Monthly Earnings Summary 💰"
        content.body = "Last month: $\(String(format: "%.0f", amount)) earned across \(platformCount) platform\(platformCount == 1 ? "" : "s")"
        content.sound = .default

        var dateComponents = DateComponents()
        dateComponents.day = 1
        dateComponents.hour = 10

        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        let request = UNNotificationRequest(identifier: "monthly-earnings", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func scheduleThresholdAlert(currentAmount: Double, threshold: Double) {
        let percentage = currentAmount / threshold * 100
        guard [50.0, 75.0, 90.0].contains(where: { abs(percentage - $0) < 5 }) else { return }

        let content = UNMutableNotificationContent()
        content.title = "1099-K Threshold Alert 📋"
        content.body = "You're at $\(String(format: "%.0f", currentAmount)) of $\(String(format: "%.0f", threshold)) 1099-K threshold"
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "threshold-\(Int(percentage))", content: content, trigger: trigger)
        UNUserNotificationCenter.current().add(request)
    }

    static func cancelAll() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
}
