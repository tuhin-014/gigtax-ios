import Foundation
import SwiftData

struct ExportData: Codable {
    var earnings: [EarningExport]
    var expenses: [ExpenseExport]
    var trips: [TripExport]
    var piggyBankEntries: [PiggyBankExport]
    var deductions: [DeductionExport]
    var hoursLogs: [HoursLogExport]
    var quarterlyPayments: [QuarterlyPaymentExport]
    var calendarEvents: [CalendarEventExport]
    var userProfile: UserProfileExport?
    var appConfig: AppConfigExport?

    struct EarningExport: Codable {
        var platform: String
        var grossAmount: Double
        var tips: Double
        var platformFees: Double
        var netAmount: Double
        var date: Date
        var notes: String?
    }

    struct ExpenseExport: Codable {
        var amount: Double
        var category: String
        var description: String
        var date: Date
        var notes: String?
    }

    struct TripExport: Codable {
        var date: Date
        var distanceMiles: Double
        var purpose: String
        var classification: String
        var startAddress: String?
        var endAddress: String?
    }

    struct PiggyBankExport: Codable {
        var earnedAmount: Double
        var recommendedSetAside: Double
        var actualSetAside: Double
        var date: Date
    }

    struct DeductionExport: Codable {
        var gigType: String
        var name: String
        var amount: Double
        var isChecked: Bool
        var category: String
    }

    struct HoursLogExport: Codable {
        var platform: String
        var hours: Double
        var date: Date
        var notes: String?
    }

    struct QuarterlyPaymentExport: Codable {
        var year: Int
        var quarter: Int
        var estimatedAmount: Double
        var paidAmount: Double?
        var paidDate: Date?
        var dueDate: Date
    }

    struct CalendarEventExport: Codable {
        var title: String
        var description: String
        var date: Date
        var isCompleted: Bool
        var isCustom: Bool
    }

    struct UserProfileExport: Codable {
        var gigTypes: [String]
        var filingStatus: String
        var state: String
        var estimatedAnnualIncome: Double
        var hasW2Income: Bool
        var estimatedW2Income: Double
        var mileageRate: Double
    }

    struct AppConfigExport: Codable {
        var theme: String
        var notificationsEnabled: Bool
        var quarterlyReminders: Bool
        var weeklyMileageSummary: Bool
        var monthlyEarningsSummary: Bool
        var thresholdAlerts: Bool
    }
}

struct DataExportService {
    static func exportJSON(
        earnings: [Earning],
        expenses: [Expense],
        trips: [Trip],
        piggyBankEntries: [PiggyBankEntry],
        deductions: [Deduction] = [],
        hoursLogs: [HoursLog] = [],
        quarterlyPayments: [QuarterlyPayment] = [],
        calendarEvents: [TaxCalendarEvent] = [],
        userProfile: UserProfile? = nil,
        appConfig: AppConfig? = nil
    ) -> Data? {
        let export = ExportData(
            earnings: earnings.map {
                ExportData.EarningExport(platform: $0.platform, grossAmount: $0.grossAmount, tips: $0.tips, platformFees: $0.platformFees, netAmount: $0.netAmount, date: $0.date, notes: $0.notes)
            },
            expenses: expenses.map {
                ExportData.ExpenseExport(amount: $0.amount, category: $0.categoryRaw, description: $0.expenseDescription, date: $0.date, notes: $0.notes)
            },
            trips: trips.map {
                ExportData.TripExport(date: $0.date, distanceMiles: $0.distanceMiles, purpose: $0.purpose, classification: $0.classificationRaw, startAddress: $0.startAddress, endAddress: $0.endAddress)
            },
            piggyBankEntries: piggyBankEntries.map {
                ExportData.PiggyBankExport(earnedAmount: $0.earnedAmount, recommendedSetAside: $0.recommendedSetAside, actualSetAside: $0.actualSetAside, date: $0.date)
            },
            deductions: deductions.map {
                ExportData.DeductionExport(gigType: $0.gigTypeRaw, name: $0.name, amount: $0.amount, isChecked: $0.isChecked, category: $0.category)
            },
            hoursLogs: hoursLogs.map {
                ExportData.HoursLogExport(platform: $0.platform, hours: $0.hours, date: $0.date, notes: $0.notes)
            },
            quarterlyPayments: quarterlyPayments.map {
                ExportData.QuarterlyPaymentExport(year: $0.year, quarter: $0.quarter, estimatedAmount: $0.estimatedAmount, paidAmount: $0.paidAmount, paidDate: $0.paidDate, dueDate: $0.dueDate)
            },
            calendarEvents: calendarEvents.map {
                ExportData.CalendarEventExport(title: $0.title, description: $0.eventDescription, date: $0.date, isCompleted: $0.isCompleted, isCustom: $0.isCustom)
            },
            userProfile: userProfile.map {
                ExportData.UserProfileExport(gigTypes: $0.gigTypesRaw, filingStatus: $0.filingStatusRaw, state: $0.stateRaw, estimatedAnnualIncome: $0.estimatedAnnualIncome, hasW2Income: $0.hasW2Income, estimatedW2Income: $0.estimatedW2Income, mileageRate: $0.mileageRate)
            },
            appConfig: appConfig.map {
                ExportData.AppConfigExport(theme: $0.themeRaw, notificationsEnabled: $0.notificationsEnabled, quarterlyReminders: $0.quarterlyReminders, weeklyMileageSummary: $0.weeklyMileageSummary, monthlyEarningsSummary: $0.monthlyEarningsSummary, thresholdAlerts: $0.thresholdAlerts)
            }
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(export)
    }
}
