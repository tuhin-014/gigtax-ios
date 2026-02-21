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

    /// Graduated state tax brackets: [(upperLimit, marginalRate)]
    /// For flat-tax states, returns a single bracket. For no-tax states, returns empty.
    var taxBrackets: [(Double, Double)] {
        switch self {
        // No income tax states
        case .alaska, .florida, .nevada, .newHampshire, .southDakota, .tennessee, .texas, .washington, .wyoming:
            return []

        // Flat-tax states (single bracket)
        case .arizona: return [(Double.greatestFiniteMagnitude, 0.025)]
        case .colorado: return [(Double.greatestFiniteMagnitude, 0.044)]
        case .illinois: return [(Double.greatestFiniteMagnitude, 0.0495)]
        case .indiana: return [(Double.greatestFiniteMagnitude, 0.0305)]
        case .kentucky: return [(Double.greatestFiniteMagnitude, 0.04)]
        case .michigan: return [(Double.greatestFiniteMagnitude, 0.0425)]
        case .mississippi: return [(Double.greatestFiniteMagnitude, 0.05)]
        case .northCarolina: return [(Double.greatestFiniteMagnitude, 0.045)]
        case .northDakota: return [(Double.greatestFiniteMagnitude, 0.0195)]
        case .pennsylvania: return [(Double.greatestFiniteMagnitude, 0.0307)]
        case .utah: return [(Double.greatestFiniteMagnitude, 0.0465)]
        case .massachusetts: return [(Double.greatestFiniteMagnitude, 0.09)]
        case .iowa: return [(Double.greatestFiniteMagnitude, 0.038)]

        // Graduated-bracket states
        case .alabama:
            return [(500, 0.02), (3000, 0.04), (Double.greatestFiniteMagnitude, 0.05)]
        case .arkansas:
            return [(4300, 0.00), (8500, 0.02), (12700, 0.03), (24300, 0.034), (Double.greatestFiniteMagnitude, 0.039)]
        case .california:
            return [
                (10412, 0.01), (24684, 0.02), (38959, 0.04), (54081, 0.06),
                (68350, 0.08), (349137, 0.093), (418961, 0.103), (698271, 0.113),
                (Double.greatestFiniteMagnitude, 0.133)
            ]
        case .connecticut:
            return [(10000, 0.03), (50000, 0.05), (100000, 0.055), (200000, 0.06), (250000, 0.065), (500000, 0.069), (Double.greatestFiniteMagnitude, 0.0699)]
        case .delaware:
            return [(2000, 0.00), (5000, 0.022), (10000, 0.039), (20000, 0.048), (25000, 0.052), (60000, 0.0555), (Double.greatestFiniteMagnitude, 0.066)]
        case .dc:
            return [(10000, 0.04), (40000, 0.06), (60000, 0.065), (250000, 0.085), (500000, 0.0925), (1000000, 0.0975), (Double.greatestFiniteMagnitude, 0.1075)]
        case .georgia:
            return [(750, 0.01), (2250, 0.02), (3750, 0.03), (5250, 0.04), (7000, 0.05), (Double.greatestFiniteMagnitude, 0.0549)]
        case .hawaii:
            return [
                (2400, 0.014), (4800, 0.032), (9600, 0.055), (14400, 0.064),
                (19200, 0.068), (24000, 0.072), (36000, 0.076), (48000, 0.079),
                (150000, 0.0825), (175000, 0.09), (200000, 0.10), (Double.greatestFiniteMagnitude, 0.11)
            ]
        case .idaho:
            return [(1662, 0.01), (4987, 0.03), (8311, 0.045), (Double.greatestFiniteMagnitude, 0.058)]
        case .kansas:
            return [(15000, 0.031), (30000, 0.0525), (Double.greatestFiniteMagnitude, 0.057)]
        case .louisiana:
            return [(12500, 0.0185), (50000, 0.035), (Double.greatestFiniteMagnitude, 0.0425)]
        case .maine:
            return [(24500, 0.058), (58050, 0.0675), (Double.greatestFiniteMagnitude, 0.0715)]
        case .maryland:
            return [(1000, 0.02), (2000, 0.03), (3000, 0.04), (100000, 0.0475), (125000, 0.05), (150000, 0.0525), (250000, 0.055), (Double.greatestFiniteMagnitude, 0.0575)]
        case .minnesota:
            return [(30070, 0.0535), (98760, 0.068), (171220, 0.0785), (Double.greatestFiniteMagnitude, 0.0985)]
        case .missouri:
            return [(1207, 0.02), (2414, 0.025), (3621, 0.03), (4828, 0.035), (6035, 0.04), (7242, 0.045), (8449, 0.05), (Double.greatestFiniteMagnitude, 0.048)]
        case .montana:
            return [(3600, 0.01), (6300, 0.02), (9700, 0.03), (13000, 0.04), (16800, 0.05), (21600, 0.06), (Double.greatestFiniteMagnitude, 0.059)]
        case .nebraska:
            return [(3700, 0.0246), (22170, 0.0351), (35730, 0.0501), (Double.greatestFiniteMagnitude, 0.0584)]
        case .newJersey:
            return [(20000, 0.014), (35000, 0.0175), (40000, 0.035), (75000, 0.05525), (500000, 0.0637), (1000000, 0.0897), (Double.greatestFiniteMagnitude, 0.1075)]
        case .newMexico:
            return [(5500, 0.017), (11000, 0.032), (16000, 0.047), (210000, 0.049), (Double.greatestFiniteMagnitude, 0.059)]
        case .newYork:
            return [
                (8500, 0.04), (11700, 0.045), (13900, 0.0525), (80650, 0.0585),
                (215400, 0.0625), (1077550, 0.0685), (5000000, 0.0965),
                (25000000, 0.103), (Double.greatestFiniteMagnitude, 0.109)
            ]
        case .ohio:
            return [(26050, 0.00), (46100, 0.02765), (92150, 0.03226), (Double.greatestFiniteMagnitude, 0.035)]
        case .oklahoma:
            return [(1000, 0.0025), (2500, 0.0075), (3750, 0.0175), (4900, 0.0275), (7200, 0.0375), (Double.greatestFiniteMagnitude, 0.0475)]
        case .oregon:
            return [(3750, 0.0475), (9450, 0.0675), (125000, 0.0875), (Double.greatestFiniteMagnitude, 0.099)]
        case .rhodeIsland:
            return [(73450, 0.0375), (166950, 0.0475), (Double.greatestFiniteMagnitude, 0.0599)]
        case .southCarolina:
            return [(3200, 0.00), (16040, 0.03), (Double.greatestFiniteMagnitude, 0.064)]
        case .vermont:
            return [(45400, 0.0355), (110050, 0.066), (229550, 0.076), (Double.greatestFiniteMagnitude, 0.0875)]
        case .virginia:
            return [(3000, 0.02), (5000, 0.03), (17000, 0.05), (Double.greatestFiniteMagnitude, 0.0575)]
        case .westVirginia:
            return [(10000, 0.0236), (25000, 0.0315), (40000, 0.0354), (60000, 0.0472), (Double.greatestFiniteMagnitude, 0.0512)]
        case .wisconsin:
            return [(14320, 0.0354), (28640, 0.0465), (315310, 0.053), (Double.greatestFiniteMagnitude, 0.0765)]
        }
    }

    /// Calculate state tax using graduated brackets
    func calculateStateTax(taxableIncome: Double) -> Double {
        let brackets = taxBrackets
        if brackets.isEmpty { return 0 }
        var tax: Double = 0
        var previousLimit: Double = 0
        for (limit, rate) in brackets {
            if taxableIncome <= previousLimit { break }
            let taxableAtRate = min(taxableIncome, limit) - previousLimit
            tax += taxableAtRate * rate
            previousLimit = limit
        }
        return tax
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
