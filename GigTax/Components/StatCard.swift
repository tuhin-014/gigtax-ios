import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let emoji: String
    var color: Color = .moneyGreen
    var accessibilityLabel: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(emoji)
                .font(.title2)
            Text(value)
                .font(.system(size: 20, weight: .black, design: .rounded))
                .foregroundStyle(color)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Text(title)
                .font(.caption)
                .foregroundStyle(.warmGray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel ?? "\(title): \(value)")
    }
}

struct ChipView: View {
    let label: String
    let emoji: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(emoji)
                Text(label)
                    .font(.subheadline.weight(.medium))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(isSelected ? Color.moneyGreen : Color(.systemGray5))
            .foregroundStyle(isSelected ? .white : .primary)
            .clipShape(Capsule())
        }
        .accessibilityLabel("\(label), \(isSelected ? "selected" : "not selected")")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

struct EmptyStateView: View {
    let emoji: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 16) {
            Text(emoji)
                .font(.system(size: 60))
            Text(title)
                .font(.title2.bold())
            Text(message)
                .font(.body)
                .foregroundStyle(.warmGray)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }
}

struct TooltipButton: View {
    let text: String
    @State private var showTooltip = false

    var body: some View {
        Button {
            showTooltip = true
        } label: {
            Image(systemName: "info.circle")
                .foregroundStyle(.warmGray)
        }
        .accessibilityLabel("More info")
        .alert("What's this?", isPresented: $showTooltip) {
            Button("Got it", role: .cancel) { }
        } message: {
            Text(text)
        }
    }
}
