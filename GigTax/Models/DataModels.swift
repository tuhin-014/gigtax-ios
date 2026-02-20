import Foundation
import SwiftData

@Model
final class UserProfile {
    var id: UUID
    var gigTypesRaw: [String]
    var filingStatusRaw: String
    var stateRaw: String
    var estimatedAnnualIncome: Double
    var hasW2Income: Bool
    var estimatedW2Income: Double
    var mileageRate: Double
    var onboardingCompletedAt: Date?
    var createdAt: Date
    var updatedAt: Date

    var gigTypes: [GigType] {
        get { gigTypesRaw.compactMap { GigType(rawValue: $0) } }
        set { gigTypesRaw = newValue.map(\.rawValue) }
    }

    var filingStatus: FilingStatus {
        get { FilingStatus(rawValue: filingStatusRaw) ?? .single }
        set { filingStatusRaw = newValue.rawValue }
    }

    var state: USState {
        get { USState(rawValue: stateRaw) ?? .california }
        set { stateRaw = newValue.rawValue }
    }

    init() {
        self.id = UUID()
        self.gigTypesRaw = []
        self.filingStatusRaw = FilingStatus.single.rawValue
        self.stateRaw = USState.california.rawValue
        self.estimatedAnnualIncome = 50000
        self.hasW2Income = false
        self.estimatedW2Income = 0
        self.mileageRate = 0.70
        self.onboardingCompletedAt = nil
        self.createdAt = Date()
        self.updatedAt = Date()
    }
}

@Model
final class Trip {
    var id: UUID
    var date: Date
    var startTime: Date
    var endTime: Date?
    var startLatitude: Double
    var startLongitude: Double
    var endLatitude: Double
    var endLongitude: Double
    var startAddress: String?
    var endAddress: String?
    var distanceMiles: Double
    var purpose: String
    var classificationRaw: String
    var routeLatitudes: [Double]
    var routeLongitudes: [Double]
    var isManualEntry: Bool
    var createdAt: Date

    var classification: TripClassification {
        get { TripClassification(rawValue: classificationRaw) ?? .business }
        set { classificationRaw = newValue.rawValue }
    }

    init(date: Date = Date(), startLatitude: Double = 0, startLongitude: Double = 0, purpose: String = "", classification: TripClassification = .business, isManual: Bool = false) {
        self.id = UUID()
        self.date = date
        self.startTime = date
        self.endTime = nil
        self.startLatitude = startLatitude
        self.startLongitude = startLongitude
        self.endLatitude = 0
        self.endLongitude = 0
        self.distanceMiles = 0
        self.purpose = purpose
        self.classificationRaw = classification.rawValue
        self.routeLatitudes = []
        self.routeLongitudes = []
        self.isManualEntry = isManual
        self.createdAt = Date()
    }
}

@Model
final class Expense {
    var id: UUID
    var amount: Double
    var categoryRaw: String
    var expenseDescription: String
    var date: Date
    var receiptPhotoPath: String?
    var isRecurring: Bool
    var recurringFrequencyRaw: String?
    var notes: String?
    var createdAt: Date

    var category: ExpenseCategory {
        get { ExpenseCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }

    var recurringFrequency: RecurringFrequency? {
        get { recurringFrequencyRaw.flatMap { RecurringFrequency(rawValue: $0) } }
        set { recurringFrequencyRaw = newValue?.rawValue }
    }

    init(amount: Double = 0, category: ExpenseCategory = .other, description: String = "", date: Date = Date()) {
        self.id = UUID()
        self.amount = amount
        self.categoryRaw = category.rawValue
        self.expenseDescription = description
        self.date = date
        self.isRecurring = false
        self.createdAt = Date()
    }
}

@Model
final class Earning {
    var id: UUID
    var platform: String
    var platformTypeRaw: String
    var grossAmount: Double
    var tips: Double
    var platformFees: Double
    var netAmount: Double
    var date: Date
    var notes: String?
    var createdAt: Date

    var platformType: PlatformType {
        get { PlatformType(rawValue: platformTypeRaw) ?? .other }
        set { platformTypeRaw = newValue.rawValue }
    }

    init(platform: String = "", platformType: PlatformType = .other, grossAmount: Double = 0, tips: Double = 0, platformFees: Double = 0, date: Date = Date()) {
        self.id = UUID()
        self.platform = platform
        self.platformTypeRaw = platformType.rawValue
        self.grossAmount = grossAmount
        self.tips = tips
        self.platformFees = platformFees
        self.netAmount = grossAmount + tips - platformFees
        self.date = date
        self.createdAt = Date()
    }
}

@Model
final class PiggyBankEntry {
    var id: UUID
    var earningId: UUID?
    var earnedAmount: Double
    var recommendedSetAside: Double
    var actualSetAside: Double
    var date: Date
    var createdAt: Date

    init(earnedAmount: Double = 0, recommendedSetAside: Double = 0, actualSetAside: Double = 0, date: Date = Date()) {
        self.id = UUID()
        self.earnedAmount = earnedAmount
        self.recommendedSetAside = recommendedSetAside
        self.actualSetAside = actualSetAside
        self.date = date
        self.createdAt = Date()
    }
}

@Model
final class QuarterlyPayment {
    var id: UUID
    var year: Int
    var quarter: Int
    var estimatedAmount: Double
    var paidAmount: Double?
    var paidDate: Date?
    var dueDate: Date
    var notes: String?
    var createdAt: Date

    var isPaid: Bool { paidAmount != nil }

    var isMissed: Bool {
        !isPaid && dueDate < Date()
    }

    var isDueSoon: Bool {
        guard !isPaid && !isMissed else { return false }
        let daysUntilDue = Calendar.current.dateComponents([.day], from: Date(), to: dueDate).day ?? 0
        return daysUntilDue <= 30 && daysUntilDue >= 0
    }

    init(year: Int, quarter: Int, estimatedAmount: Double = 0, dueDate: Date) {
        self.id = UUID()
        self.year = year
        self.quarter = quarter
        self.estimatedAmount = estimatedAmount
        self.dueDate = dueDate
        self.createdAt = Date()
    }
}

@Model
final class Deduction {
    var id: UUID
    var gigTypeRaw: String
    var name: String
    var amount: Double
    var isChecked: Bool
    var category: String
    var linkedExpenseIds: [String]
    var notes: String?

    var gigType: GigType {
        get { GigType(rawValue: gigTypeRaw) ?? .other }
        set { gigTypeRaw = newValue.rawValue }
    }

    init(gigType: GigType, name: String, category: String = "") {
        self.id = UUID()
        self.gigTypeRaw = gigType.rawValue
        self.name = name
        self.amount = 0
        self.isChecked = false
        self.category = category
        self.linkedExpenseIds = []
    }
}

@Model
final class HoursLog {
    var id: UUID
    var platform: String
    var hours: Double
    var date: Date
    var periodEnd: Date?
    var notes: String?
    var createdAt: Date

    init(platform: String = "", hours: Double = 0, date: Date = Date()) {
        self.id = UUID()
        self.platform = platform
        self.hours = hours
        self.date = date
        self.createdAt = Date()
    }
}

@Model
final class AppConfig {
    var id: UUID
    var themeRaw: String
    var notificationsEnabled: Bool
    var quarterlyReminders: Bool
    var weeklyMileageSummary: Bool
    var monthlyEarningsSummary: Bool
    var thresholdAlerts: Bool
    var weeklyTaxTip: Bool
    var expenseReminder: Bool
    var quietHoursStart: Int
    var quietHoursEnd: Int

    var theme: AppTheme {
        get { AppTheme(rawValue: themeRaw) ?? .system }
        set { themeRaw = newValue.rawValue }
    }

    init() {
        self.id = UUID()
        self.themeRaw = AppTheme.system.rawValue
        self.notificationsEnabled = true
        self.quarterlyReminders = true
        self.weeklyMileageSummary = true
        self.monthlyEarningsSummary = true
        self.thresholdAlerts = true
        self.weeklyTaxTip = false
        self.expenseReminder = false
        self.quietHoursStart = 22
        self.quietHoursEnd = 8
    }
}

@Model
final class TaxCalendarEvent {
    var id: UUID
    var title: String
    var eventDescription: String
    var date: Date
    var isCompleted: Bool
    var isCustom: Bool
    var reminderDaysBefore: [Int]
    var createdAt: Date

    init(title: String, description: String, date: Date, isCustom: Bool = false) {
        self.id = UUID()
        self.title = title
        self.eventDescription = description
        self.date = date
        self.isCompleted = false
        self.isCustom = isCustom
        self.reminderDaysBefore = [7, 3, 1]
        self.createdAt = Date()
    }
}
