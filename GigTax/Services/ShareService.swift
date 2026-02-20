import UIKit
import SwiftUI

struct ShareService {
    static func share(items: [Any]) {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let rootVC = windowScene.windows.first?.rootViewController else { return }

        var presenter = rootVC
        while let presented = presenter.presentedViewController {
            presenter = presented
        }

        let activityVC = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = activityVC.popoverPresentationController {
            popover.sourceView = presenter.view
            popover.sourceRect = CGRect(x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0, height: 0)
        }
        presenter.present(activityVC, animated: true)
    }

    static func generateShareableCard(
        title: String,
        bigNumber: String,
        subtitle: String,
        style: CardStyle = .green
    ) -> UIImage {
        let size = CGSize(width: 1080, height: 1920)
        let renderer = UIGraphicsImageRenderer(size: size)

        return renderer.image { context in
            let ctx = context.cgContext

            // Background gradient
            let colors: [CGColor]
            switch style {
            case .green:
                colors = [
                    UIColor(red: 0.086, green: 0.639, blue: 0.290, alpha: 1).cgColor,
                    UIColor(red: 0.059, green: 0.09, blue: 0.165, alpha: 1).cgColor
                ]
            case .navy:
                colors = [
                    UIColor(red: 0.059, green: 0.09, blue: 0.165, alpha: 1).cgColor,
                    UIColor(red: 0.02, green: 0.04, blue: 0.08, alpha: 1).cgColor
                ]
            case .gold:
                colors = [
                    UIColor(red: 0.918, green: 0.702, blue: 0.031, alpha: 1).cgColor,
                    UIColor(red: 0.059, green: 0.09, blue: 0.165, alpha: 1).cgColor
                ]
            }

            let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors as CFArray, locations: [0, 1])!
            ctx.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: 0, y: size.height), options: [])

            // Title
            let titleAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 48),
                .foregroundColor: UIColor.white.withAlphaComponent(0.9)
            ]
            let titleStr = NSString(string: title)
            let titleSize = titleStr.size(withAttributes: titleAttr)
            titleStr.draw(at: CGPoint(x: (size.width - titleSize.width) / 2, y: size.height * 0.3), withAttributes: titleAttr)

            // Big number
            let numberAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 120, weight: .black),
                .foregroundColor: UIColor.white
            ]
            let numberStr = NSString(string: bigNumber)
            let numberSize = numberStr.size(withAttributes: numberAttr)
            numberStr.draw(at: CGPoint(x: (size.width - numberSize.width) / 2, y: size.height * 0.4), withAttributes: numberAttr)

            // Subtitle
            let subAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 36),
                .foregroundColor: UIColor.white.withAlphaComponent(0.8)
            ]
            let subStr = NSString(string: subtitle)
            let subSize = subStr.size(withAttributes: subAttr)
            subStr.draw(at: CGPoint(x: (size.width - subSize.width) / 2, y: size.height * 0.55), withAttributes: subAttr)

            // Watermark
            let watermarkAttr: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 24),
                .foregroundColor: UIColor.white.withAlphaComponent(0.5)
            ]
            let watermark = NSString(string: "GigTax — 1099 Tax Tracker")
            let wmSize = watermark.size(withAttributes: watermarkAttr)
            watermark.draw(at: CGPoint(x: (size.width - wmSize.width) / 2, y: size.height - 100), withAttributes: watermarkAttr)
        }
    }

    enum CardStyle {
        case green, navy, gold
    }
}
