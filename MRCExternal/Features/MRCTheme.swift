import SwiftUI

// MARK: - MRC External design system (professional pink + blue neon)

enum MRCTheme {
    static let pink = Color(red: 1.00, green: 0.17, blue: 0.53)      // #FF2B87
    static let pinkSoft = Color(red: 1.00, green: 0.36, blue: 0.72)  // #FF5CB8
    static let blue = Color(red: 0.16, green: 0.48, blue: 1.00)      // #2A7BFF
    static let blueSoft = Color(red: 0.42, green: 0.66, blue: 1.00)  // #6BA8FF

    static var brandGradient: LinearGradient {
        LinearGradient(colors: [pink, blue], startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static var buttonGradient: LinearGradient {
        LinearGradient(colors: [pinkSoft, pink, blue], startPoint: .leading, endPoint: .trailing)
    }

    static var cardStroke: LinearGradient {
        LinearGradient(
            colors: [pink.opacity(0.55), blue.opacity(0.35), pinkSoft.opacity(0.45)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
    }

    static let pageBackground = Color(red: 0.03, green: 0.02, blue: 0.06)
    static let surface = Color.white.opacity(0.06)
    static let surfaceElevated = Color.white.opacity(0.10)
    static let border = Color.white.opacity(0.10)
    static let borderStrong = Color.white.opacity(0.20)
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.60)

    static let cardCornerRadius: CGFloat = 22
}

/// Dark page background with neon pink / blue glows.
struct MRCBackground: View {
    var body: some View {
        ZStack {
            MRCTheme.pageBackground
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                ZStack {
                    Circle()
                        .fill(MRCTheme.pink.opacity(0.16))
                        .frame(width: w * 1.1, height: w * 1.1)
                        .blur(radius: 90)
                        .offset(x: -w * 0.25, y: -h * 0.30)
                    Circle()
                        .fill(MRCTheme.blue.opacity(0.16))
                        .frame(width: w * 1.2, height: w * 1.2)
                        .blur(radius: 100)
                        .offset(x: w * 0.30, y: h * 0.42)
                    Circle()
                        .fill(MRCTheme.pinkSoft.opacity(0.10))
                        .frame(width: w * 0.9, height: w * 0.9)
                        .blur(radius: 80)
                        .offset(x: w * 0.45, y: -h * 0.15)
                }
            }
        }
        .ignoresSafeArea()
    }
}

/// Big gradient word-mark used on the license gate and panel headers.
struct MRCBrandMark: View {
    var tagline: String = "PLAY SMOOTH • STAY SAFE"
    var compact: Bool = false

    var body: some View {
        VStack(spacing: compact ? 4 : 8) {
            Text("MRC")
                .font(.system(size: compact ? 34 : 46, weight: .black, design: .rounded))
                .foregroundStyle(MRCTheme.brandGradient)
                .shadow(color: MRCTheme.pink.opacity(0.55), radius: 14)
            Text("E X T E R N A L")
                .font(.system(size: compact ? 13 : 16, weight: .bold, design: .rounded))
                .foregroundStyle(MRCTheme.blueSoft)
                .tracking(compact ? 5 : 7)
            if !compact {
                Text(tagline)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
                    .tracking(2)
            }
        }
    }
}

/// Gradient pill button used across the panel.
struct MRCNeonButton: View {
    let title: String
    var systemImage: String? = nil
    var busy: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            guard !busy else { return }
            action()
        } label: {
            HStack(spacing: 8) {
                if busy {
                    ProgressView()
                        .tint(.white)
                } else if let systemImage {
                    Image(systemName: systemImage)
                }
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .background(
                Capsule().fill(MRCTheme.buttonGradient)
            )
            .overlay(
                Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
            )
            .shadow(color: MRCTheme.pink.opacity(0.45), radius: 16, y: 6)
            .opacity(busy ? 0.75 : 1)
        }
        .buttonStyle(.plain)
    }
}

/// Small rounded badge ("NEW", "SAFE", "PRO"…).
struct MRCBadge: View {
    let text: String
    var color: Color = MRCTheme.blue

    var body: some View {
        Text(text)
            .font(.system(size: 10, weight: .heavy, design: .rounded))
            .tracking(0.6)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(color.opacity(0.85)))
            .overlay(Capsule().strokeBorder(Color.white.opacity(0.25), lineWidth: 0.8))
    }
}
