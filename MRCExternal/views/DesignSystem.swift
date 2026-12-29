import SwiftUI
import UIKit

enum AppTheme {
    // Premium black + cool white/glow palette (VIP)
    static let accent = Color.white
    static let accentSoft = Color(white: 0.85)
    static let accentMuted = Color(white: 0.55)
    static let glow = Color.white.opacity(0.18)
    static let gold = Color(red: 0.86, green: 0.74, blue: 0.48)

    static let pageBackground = Color(red: 0.03, green: 0.03, blue: 0.04)
    static let surface = Color.white.opacity(0.06)
    static let surfaceElevated = Color.white.opacity(0.10)
    static let cardBackground = Color(red: 0.10, green: 0.10, blue: 0.12).opacity(0.72)
    static let consoleBackground = Color(red: 0.05, green: 0.05, blue: 0.06)

    static let border = Color.white.opacity(0.10)
    static let borderStrong = Color.white.opacity(0.22)

    static let pageInset: CGFloat = 16
    static let rowIconSize: CGFloat = 17
    static let rowIconFrame: CGFloat = 30
    static let fileRowIconSize: CGFloat = 17
    static let fileRowIconFrame: CGFloat = 30
    static let fileRowHeight: CGFloat = 60
    static let appIconSize: CGFloat = 32
    static let emptyIconSize: CGFloat = 30
    static let selectionIconSize: CGFloat = 18
    static let contentCardCornerRadius: CGFloat = 20
    static let contentCardInset: CGFloat = 16
    static let contentCardPadding: CGFloat = 16

    static func configureAppearance() {
        let nav = UINavigationBarAppearance()
        nav.configureWithTransparentBackground()
        nav.backgroundColor = UIColor.clear
        nav.titleTextAttributes = [.foregroundColor: UIColor(white: 0.96, alpha: 1)]
        nav.largeTitleTextAttributes = [.foregroundColor: UIColor(white: 0.98, alpha: 1)]
        nav.shadowColor = .clear
        UINavigationBar.appearance().standardAppearance = nav
        UINavigationBar.appearance().scrollEdgeAppearance = nav
        UINavigationBar.appearance().compactAppearance = nav
        UINavigationBar.appearance().tintColor = .white

        UITableView.appearance().backgroundColor = .clear
        UICollectionView.appearance().backgroundColor = .clear
        UIScrollView.appearance().keyboardDismissMode = .interactive
    }
}

struct PremiumBackground: View {
    var body: some View {
        ZStack {
            Color.black
            // Dark character-style wallpaper placeholder: uses asset "BackgroundWallpaper" if present,
            // otherwise a cinematic dark gradient.
            if UIImage(named: "BackgroundWallpaper") != nil {
                Image("BackgroundWallpaper")
                    .resizable()
                    .scaledToFill()
                    .grayscale(1)
                    .overlay(Color.black.opacity(0.58))
            } else {
                LinearGradient(
                    colors: [
                        Color(red: 0.10, green: 0.10, blue: 0.12),
                        Color(red: 0.02, green: 0.02, blue: 0.03),
                        Color.black
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                // subtle abstract character-like silhouette shapes
                GeometryReader { geo in
                    Circle()
                        .fill(Color.white.opacity(0.04))
                        .frame(width: geo.size.width * 0.9)
                        .blur(radius: 40)
                        .offset(x: geo.size.width * 0.25, y: -geo.size.height * 0.05)
                    RoundedRectangle(cornerRadius: 120, style: .continuous)
                        .fill(Color.white.opacity(0.03))
                        .frame(width: geo.size.width * 0.7, height: geo.size.height * 0.7)
                        .rotationEffect(.degrees(-12))
                        .blur(radius: 2)
                        .offset(x: -geo.size.width * 0.1, y: geo.size.height * 0.12)
                    LinearGradient(
                        colors: [Color.clear, Color.black.opacity(0.35), Color.black.opacity(0.75)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
            }
        }
        .ignoresSafeArea()
    }
}

struct PremiumPageBackground: ViewModifier {
    func body(content: Content) -> some View {
        ZStack {
            PremiumBackground()
            content
        }
    }
}

extension View {
    func premiumPage() -> some View { modifier(PremiumPageBackground()) }

    func premiumCardStyle(cornerRadius: CGFloat = AppTheme.contentCardCornerRadius) -> some View {
        self
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
            .background(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .fill(Color.white.opacity(0.05))
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.28), Color.white.opacity(0.06), Color.white.opacity(0.14)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: .black.opacity(0.35), radius: 18, x: 0, y: 10)
            .shadow(color: .white.opacity(0.04), radius: 1, x: 0, y: -1)
    }
}

struct AppCardBorder: View {
    var body: some View {
        RoundedRectangle(
            cornerRadius: AppTheme.contentCardCornerRadius,
            style: .continuous
        )
        .strokeBorder(
            LinearGradient(
                colors: [Color.white.opacity(0.28), Color.white.opacity(0.06), Color.white.opacity(0.14)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            lineWidth: 0.8
        )
        .accessibilityHidden(true)
    }
}

struct PremiumCard<Content: View>: View {
    let content: Content
    init(@ViewBuilder content: () -> Content) { self.content = content() }
    var body: some View {
        content
            .padding(AppTheme.contentCardPadding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .premiumCardStyle()
    }
}

struct AppRowIcon: View {
    let systemName: String
    var tint: Color = .white
    var symbolSize: CGFloat = AppTheme.rowIconSize
    var frameSize: CGFloat = AppTheme.rowIconFrame

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .fill(Color.white.opacity(0.08))
            RoundedRectangle(cornerRadius: 9, style: .continuous)
                .strokeBorder(Color.white.opacity(0.14), lineWidth: 0.8)
            Image(systemName: systemName)
                .font(.system(size: symbolSize, weight: .semibold))
                .foregroundStyle(tint.opacity(0.92))
        }
        .frame(width: frameSize, height: frameSize)
        .accessibilityHidden(true)
    }
}

struct AppSearchField: View {
    @Binding var text: String
    let prompt: String
    let clearLabel: String

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.white.opacity(0.7))
                .accessibilityHidden(true)

            TextField(prompt, text: $text)
                .font(.body)
                .foregroundStyle(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .submitLabel(.search)

            if !text.isEmpty {
                Button { text = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 15, weight: .medium))
                        .foregroundStyle(.white.opacity(0.35))
                }
                .buttonStyle(.plain)
                .accessibilityLabel(clearLabel)
            }
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 44)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.07))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
        )
        .padding(.horizontal, AppTheme.pageInset)
        .padding(.vertical, 10)
    }
}

struct AppLogo: View {
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let icon = UIImage(named: "AppIcon60x60")
                ?? Bundle.main.path(forResource: "AppIcon60x60@2x", ofType: "png").flatMap(UIImage.init(contentsOfFile:))
                ?? UIImage(named: "AppIcon") {
                Image(uiImage: icon)
                    .resizable()
                    .scaledToFill()
            } else {
                ZStack {
                    LinearGradient(
                        colors: [Color.white.opacity(0.25), Color.white.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    Image(systemName: "diamond.fill")
                        .font(.system(size: size * 0.36, weight: .semibold))
                        .foregroundStyle(.white)
                }
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.26, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: size * 0.26, style: .continuous)
                .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
        )
        .shadow(color: .white.opacity(0.08), radius: 10, x: 0, y: 4)
        .accessibilityHidden(true)
    }
}

struct GlowToggleStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.label
            Spacer()
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(configuration.isOn ? Color.white.opacity(0.22) : Color.white.opacity(0.08))
                .frame(width: 50, height: 30)
                .overlay(alignment: configuration.isOn ? .trailing : .leading) {
                    Circle()
                        .fill(configuration.isOn ? Color.white : Color.white.opacity(0.45))
                        .frame(width: 24, height: 24)
                        .padding(3)
                        .shadow(color: configuration.isOn ? .white.opacity(0.35) : .clear, radius: 6)
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .strokeBorder(Color.white.opacity(configuration.isOn ? 0.35 : 0.12), lineWidth: 1)
                )
                .onTapGesture { withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) { configuration.isOn.toggle() } }
        }
    }
}
