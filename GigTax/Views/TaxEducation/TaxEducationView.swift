import SwiftUI

struct TaxEducationView: View {
    @State private var bookmarked: Set<Int> = {
        let saved = UserDefaults.standard.array(forKey: "taxEducationBookmarks") as? [Int] ?? []
        return Set(saved)
    }()

    let cards: [(String, String)] = [
        ("What is Schedule C?", "It's just a form that tells the IRS how much your gig made and spent. Think of it as your gig's report card."),
        ("Self-Employment Tax Explained", "When you have a regular job, your employer pays half of Social Security + Medicare. When you're self-employed, you pay BOTH halves = 15.3%. But you can deduct half of it!"),
        ("What Can I Deduct?", "Anything \"ordinary and necessary\" for your gig. If you need it to do your job, it's probably deductible."),
        ("1099-K vs 1099-NEC", "1099-K = payments through apps/platforms. 1099-NEC = payments directly from clients. Both mean the IRS knows what you earned."),
        ("Quarterly Estimated Taxes", "W-2 employees have taxes taken out every paycheck. You don't — so the IRS wants you to pay 4 times a year instead. Skip it and there's a small penalty."),
        ("Standard Mileage vs Actual Expenses", "Two ways to deduct car costs. Standard = $0.70/mile (easy). Actual = track every gas receipt, oil change, insurance payment (harder but sometimes bigger)."),
        ("The Home Office Deduction", "Use a room exclusively for work? Deduct $5/sq ft (up to 300 sq ft = $1,500) OR calculate actual costs. The room must be ONLY for work."),
        ("What Happens If I Don't File?", "The IRS charges penalties + interest. But here's the thing: filing and OWING is better than not filing at all. The penalty for not filing is 10x worse."),
        ("How to Pay Quarterly Taxes", "IRS Direct Pay (free), EFTPS (free), or pay with your return. Takes 5 minutes online. GigTax calculates how much — you just go pay it."),
        ("Estimated Tax Safe Harbor", "Pay 100% of LAST year's tax (110% if income > $150K) across your 4 quarterly payments and you won't owe a penalty, no matter what."),
        ("Tax Deductions vs Tax Credits", "A deduction reduces your taxable INCOME. A credit reduces your actual TAX. Credits are better. Most gig workers deal with deductions."),
        ("Should I Form an LLC?", "An LLC doesn't change your taxes (single-member LLC = same as sole proprietor). It protects your personal assets. Useful but not a tax strategy."),
        ("What Records Should I Keep?", "Keep receipts and records for 3 years (7 if the IRS suspects fraud). GigTax stores everything on your phone. Export regularly as backup."),
        ("Health Insurance Deduction", "If you're not eligible for an employer plan, you can deduct 100% of your health insurance premiums. This is ABOVE the line — you get it even with standard deduction."),
        ("The 1099-K Threshold", "Starting 2024, platforms report to the IRS if they pay you $5,000+. This doesn't mean new taxes — you always owed them. It just means the IRS can see it now.")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(Array(cards.enumerated()), id: \.offset) { index, card in
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Text(card.0)
                                .font(.headline)
                            Spacer()
                            Button {
                                if bookmarked.contains(index) {
                                    bookmarked.remove(index)
                                } else {
                                    bookmarked.insert(index)
                                }
                                UserDefaults.standard.set(Array(bookmarked), forKey: "taxEducationBookmarks")
                            } label: {
                                Image(systemName: bookmarked.contains(index) ? "bookmark.fill" : "bookmark")
                                    .foregroundStyle(bookmarked.contains(index) ? .goldAccent : .warmGray)
                            }
                            .accessibilityLabel(bookmarked.contains(index) ? "Remove bookmark" : "Bookmark this tip")
                        }

                        Text(card.1)
                            .font(.body)
                            .foregroundStyle(.secondary)

                        HStack {
                            Button {
                                let image = ShareService.generateShareableCard(
                                    title: card.0,
                                    bigNumber: "💡",
                                    subtitle: String(card.1.prefix(80)) + "...",
                                    style: .navy
                                )
                                ShareService.share(items: [image])
                            } label: {
                                Label("Share", systemImage: "square.and.arrow.up")
                                    .font(.caption)
                            }
                            .accessibilityLabel("Share this tip")
                        }
                    }
                    .cardStyle()
                }
            }
            .padding()
        }
        .navigationTitle("Tax Education 📚")
    }
}
