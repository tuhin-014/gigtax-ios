import SwiftUI

extension Color {
    static let moneyGreen = Color(red: 0.180, green: 0.800, blue: 0.443) // #2ECC71
    static let deepNavy = Color(red: 0.106, green: 0.165, blue: 0.290) // #1B2A4A
    static let goldAccent = Color(red: 0.953, green: 0.612, blue: 0.071) // #F39C12
    static let softSage = Color(red: 0.863, green: 0.988, blue: 0.906)
    static let cloudWhite = Color(red: 0.980, green: 0.980, blue: 0.980) // #FAFAFA
    static let warmGray = Color(red: 0.420, green: 0.447, blue: 0.502)
    static let coralAlert = Color(red: 0.976, green: 0.451, blue: 0.086)
    static let successTeal = Color(red: 0.078, green: 0.722, blue: 0.651)
}

extension ShapeStyle where Self == Color {
    static var moneyGreen: Color { .moneyGreen }
    static var deepNavy: Color { .deepNavy }
    static var goldAccent: Color { .goldAccent }
    static var softSage: Color { .softSage }
    static var cloudWhite: Color { .cloudWhite }
    static var warmGray: Color { .warmGray }
    static var coralAlert: Color { .coralAlert }
    static var successTeal: Color { .successTeal }
}

extension View {
    func cardStyle() -> some View {
        self.padding()
            .background(.regularMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .shadow(color: .black.opacity(0.05), radius: 5, y: 2)
    }

    func primaryButton() -> some View {
        self.font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.moneyGreen)
            .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

struct CurrencyFormatter {
    static let shared: NumberFormatter = {
        let f = NumberFormatter()
        f.numberStyle = .currency
        f.locale = Locale(identifier: "en_US")
        return f
    }()

    static func format(_ value: Double) -> String {
        shared.string(from: NSNumber(value: value)) ?? "$\(String(format: "%.2f", value))"
    }

    static func formatShort(_ value: Double) -> String {
        if value >= 1000 {
            return "$\(String(format: "%.1fK", value / 1000))"
        }
        return format(value)
    }
}
