import Foundation
import SwiftData

struct ExportData: Codable {
    var earnings: [EarningExport]
    var expenses: [ExpenseExport]
    var trips: [TripExport]
    var piggyBankEntries: [PiggyBankExport]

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
}

struct DataExportService {
    static func exportJSON(
        earnings: [Earning],
        expenses: [Expense],
        trips: [Trip],
        piggyBankEntries: [PiggyBankEntry]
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
            }
        )

        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try? encoder.encode(export)
    }
}
