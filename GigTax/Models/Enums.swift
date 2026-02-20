import Foundation

enum GigType: String, Codable, CaseIterable, Identifiable {
    case rideshare
    case delivery
    case freelance
    case reseller
    case services
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .rideshare: return "Rideshare"
        case .delivery: return "Delivery"
        case .freelance: return "Freelance"
        case .reseller: return "Etsy/Reseller"
        case .services: return "TaskRabbit/Services"
        case .other: return "Other"
        }
    }

    var emoji: String {
        switch self {
        case .rideshare: return "🚗"
        case .delivery: return "🛵"
        case .freelance: return "💻"
        case .reseller: return "🛍️"
        case .services: return "🔧"
        case .other: return "📦"
        }
    }

    var subtitle: String {
        switch self {
        case .rideshare: return "Uber, Lyft"
        case .delivery: return "DoorDash, Instacart, Grubhub"
        case .freelance: return "Upwork, Fiverr, consulting"
        case .reseller: return "Etsy, eBay, Poshmark"
        case .services: return "TaskRabbit, Thumbtack, Handy"
        case .other: return "Other gig work"
        }
    }
}

enum FilingStatus: String, Codable, CaseIterable, Identifiable {
    case single
    case marriedFilingJointly
    case marriedFilingSeparately
    case headOfHousehold

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .single: return "Single"
        case .marriedFilingJointly: return "Married Filing Jointly"
        case .marriedFilingSeparately: return "Married Filing Separately"
        case .headOfHousehold: return "Head of Household"
        }
    }

    var shortName: String {
        switch self {
        case .single: return "Single"
        case .marriedFilingJointly: return "MFJ"
        case .marriedFilingSeparately: return "MFS"
        case .headOfHousehold: return "HoH"
        }
    }
}

enum USState: String, Codable, CaseIterable, Identifiable {
    case alabama, alaska, arizona, arkansas, california
    case colorado, connecticut, delaware, dc, florida
    case georgia, hawaii, idaho, illinois, indiana
    case iowa, kansas, kentucky, louisiana, maine
    case maryland, massachusetts, michigan, minnesota, mississippi
    case missouri, montana, nebraska, nevada, newHampshire
    case newJersey, newMexico, newYork, northCarolina, northDakota
    case ohio, oklahoma, oregon, pennsylvania, rhodeIsland
    case southCarolina, southDakota, tennessee, texas, utah
    case vermont, virginia, washington, westVirginia, wisconsin
    case wyoming

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .alabama: return "Alabama"
        case .alaska: return "Alaska"
        case .arizona: return "Arizona"
        case .arkansas: return "Arkansas"
        case .california: return "California"
        case .colorado: return "Colorado"
        case .connecticut: return "Connecticut"
        case .delaware: return "Delaware"
        case .dc: return "District of Columbia"
        case .florida: return "Florida"
        case .georgia: return "Georgia"
        case .hawaii: return "Hawaii"
        case .idaho: return "Idaho"
        case .illinois: return "Illinois"
        case .indiana: return "Indiana"
        case .iowa: return "Iowa"
        case .kansas: return "Kansas"
        case .kentucky: return "Kentucky"
        case .louisiana: return "Louisiana"
        case .maine: return "Maine"
        case .maryland: return "Maryland"
        case .massachusetts: return "Massachusetts"
        case .michigan: return "Michigan"
        case .minnesota: return "Minnesota"
        case .mississippi: return "Mississippi"
        case .missouri: return "Missouri"
        case .montana: return "Montana"
        case .nebraska: return "Nebraska"
        case .nevada: return "Nevada"
        case .newHampshire: return "New Hampshire"
        case .newJersey: return "New Jersey"
        case .newMexico: return "New Mexico"
        case .newYork: return "New York"
        case .northCarolina: return "North Carolina"
        case .northDakota: return "North Dakota"
        case .ohio: return "Ohio"
        case .oklahoma: return "Oklahoma"
        case .oregon: return "Oregon"
        case .pennsylvania: return "Pennsylvania"
        case .rhodeIsland: return "Rhode Island"
        case .southCarolina: return "South Carolina"
        case .southDakota: return "South Dakota"
        case .tennessee: return "Tennessee"
        case .texas: return "Texas"
        case .utah: return "Utah"
        case .vermont: return "Vermont"
        case .virginia: return "Virginia"
        case .washington: return "Washington"
        case .westVirginia: return "West Virginia"
        case .wisconsin: return "Wisconsin"
        case .wyoming: return "Wyoming"
        }
    }

    var taxRate: Double {
        switch self {
        case .alaska, .florida, .nevada, .newHampshire, .southDakota, .tennessee, .texas, .washington, .wyoming:
            return 0.0
        case .arizona: return 0.025
        case .colorado: return 0.044
        case .georgia: return 0.0549
        case .idaho: return 0.058
        case .illinois: return 0.0495
        case .indiana: return 0.0305
        case .iowa: return 0.038
        case .kentucky: return 0.04
        case .michigan: return 0.0425
        case .mississippi: return 0.05
        case .missouri: return 0.048
        case .montana: return 0.059
        case .northCarolina: return 0.045
        case .northDakota: return 0.0195
        case .ohio: return 0.035
        case .oklahoma: return 0.0475
        case .pennsylvania: return 0.0307
        case .utah: return 0.0465
        case .alabama: return 0.05
        case .arkansas: return 0.039
        case .california: return 0.133
        case .connecticut: return 0.0699
        case .delaware: return 0.066
        case .dc: return 0.1075
        case .hawaii: return 0.11
        case .kansas: return 0.057
        case .louisiana: return 0.0425
        case .maine: return 0.0715
        case .maryland: return 0.0575
        case .massachusetts: return 0.09
        case .minnesota: return 0.0985
        case .nebraska: return 0.0584
        case .newJersey: return 0.1075
        case .newMexico: return 0.059
        case .newYork: return 0.109
        case .oregon: return 0.099
        case .rhodeIsland: return 0.0599
        case .southCarolina: return 0.064
        case .vermont: return 0.0875
        case .virginia: return 0.0575
        case .westVirginia: return 0.0512
        case .wisconsin: return 0.0765
        }
    }

    var hasNoIncomeTax: Bool {
        taxRate == 0.0
    }
}

enum TripClassification: String, Codable {
    case business
    case personal
}

enum ExpenseCategory: String, Codable, CaseIterable, Identifiable {
    case vehicle
    case supplies
    case phoneInternet
    case insurance
    case marketing
    case professionalServices
    case homeOffice
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .vehicle: return "Vehicle"
        case .supplies: return "Supplies"
        case .phoneInternet: return "Phone & Internet"
        case .insurance: return "Insurance"
        case .marketing: return "Marketing"
        case .professionalServices: return "Professional Services"
        case .homeOffice: return "Home Office"
        case .other: return "Other"
        }
    }

    var emoji: String {
        switch self {
        case .vehicle: return "🚗"
        case .supplies: return "📦"
        case .phoneInternet: return "📱"
        case .insurance: return "🛡️"
        case .marketing: return "📢"
        case .professionalServices: return "👔"
        case .homeOffice: return "🏠"
        case .other: return "📋"
        }
    }
}

enum PlatformType: String, Codable, CaseIterable {
    case rideshare
    case delivery
    case freelance
    case reseller
    case services
    case other
}

enum RecurringFrequency: String, Codable {
    case weekly
    case monthly
    case custom
}

enum AppTheme: String, Codable, CaseIterable {
    case system
    case light
    case dark

    var displayName: String {
        switch self {
        case .system: return "System"
        case .light: return "Light"
        case .dark: return "Dark"
        }
    }
}

struct Platform: Identifiable {
    let id = UUID()
    let name: String
    let emoji: String
    let type: PlatformType

    static let presets: [Platform] = [
        Platform(name: "Uber", emoji: "🚗", type: .rideshare),
        Platform(name: "Lyft", emoji: "🚗", type: .rideshare),
        Platform(name: "DoorDash", emoji: "🛵", type: .delivery),
        Platform(name: "Instacart", emoji: "🛵", type: .delivery),
        Platform(name: "Grubhub", emoji: "🛵", type: .delivery),
        Platform(name: "UberEats", emoji: "🛵", type: .delivery),
        Platform(name: "Etsy", emoji: "🛍️", type: .reseller),
        Platform(name: "eBay", emoji: "🛍️", type: .reseller),
        Platform(name: "Poshmark", emoji: "🛍️", type: .reseller),
        Platform(name: "Upwork", emoji: "💻", type: .freelance),
        Platform(name: "Fiverr", emoji: "💻", type: .freelance),
        Platform(name: "Freelancer", emoji: "💻", type: .freelance),
        Platform(name: "TaskRabbit", emoji: "🔧", type: .services),
        Platform(name: "Thumbtack", emoji: "🔧", type: .services),
    ]
}
