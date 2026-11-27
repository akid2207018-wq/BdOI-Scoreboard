import SwiftUI

struct AvatarView: View {
    let initials: String
    let hexColor: String
    var size: CGFloat = 42

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hex: hexColor).gradient)
            Text(initials)
                .font(.system(size: size * 0.38, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

struct RankBadge: View {
    let rank: Int

    var body: some View {
        HStack(spacing: 4) {
            if rank <= 3 {
                Image(systemName: "medal.fill")
                    .font(.caption.weight(.bold))
            }
            Text("#\(rank)")
                .font(.subheadline.weight(.bold))
                .monospacedDigit()
        }
        .foregroundStyle(foregroundColor)
        .padding(.horizontal, 9)
        .padding(.vertical, 4)
        .background(backgroundColor, in: Capsule())
    }

    private var foregroundColor: Color {
        switch rank {
        case 1: Color(red: 0.65, green: 0.45, blue: 0.02)
        case 2: Color(red: 0.32, green: 0.36, blue: 0.42)
        case 3: Color(red: 0.58, green: 0.28, blue: 0.08)
        default: .secondary
        }
    }

    private var backgroundColor: Color {
        switch rank {
        case 1: Color.yellow.opacity(0.24)
        case 2: Color.gray.opacity(0.20)
        case 3: Color.orange.opacity(0.20)
        default: Color.secondary.opacity(0.12)
        }
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let systemImage: String
    var tint: Color = .teal

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: systemImage)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
            }
            Text(value)
                .font(.title3.weight(.bold))
                .monospacedDigit()
                .foregroundStyle(.primary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(.background.secondary, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (15, 118, 110)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
