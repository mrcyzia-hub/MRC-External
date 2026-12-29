import SwiftUI

struct HomePremiumView: View {
    @Binding var selectedGame: GameOption
    let onOpenGame: (GameOption) -> Void
    let onOpenSettings: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                header
                heroCard
                gameSection
                quickActions
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 110)
        }
    }

    private var header: some View {
        HStack(alignment: .center, spacing: 14) {
            AppLogo(size: 46)
            VStack(alignment: .leading, spacing: 2) {
                Text("VIP PANEL")
                    .font(.system(size: 11, weight: .bold, design: .rounded))
                    .tracking(2.2)
                    .foregroundStyle(.white.opacity(0.55))
                Text("Welcome Back")
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Spacer()
            Button(action: onOpenSettings) {
                Image(systemName: "bell.fill")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: 40, height: 40)
                    .background(Circle().fill(Color.white.opacity(0.08)))
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.14), lineWidth: 1))
            }
            .buttonStyle(.plain)
        }
    }

    private var heroCard: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color.white.opacity(0.13), Color.white.opacity(0.04)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.35), .white.opacity(0.06), .white.opacity(0.18)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 10) {
                    Text("PREMIUM ACCESS")
                        .font(.system(size: 10, weight: .bold, design: .rounded))
                        .tracking(1.8)
                        .foregroundStyle(.white.opacity(0.6))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                        .overlay(Capsule().strokeBorder(Color.white.opacity(0.12), lineWidth: 1))

                    Text("Dominate\nEvery Match")
                        .font(.system(size: 28, weight: .heavy, design: .rounded))
                        .foregroundStyle(.white)
                        .lineSpacing(2)

                    Text("Clean. Powerful. Built for champions.")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.62))
                        .lineLimit(2)
                }
                Spacer()
                Image(systemName: "crown.fill")
                    .font(.system(size: 54, weight: .light))
                    .foregroundStyle(
                        LinearGradient(colors: [.white, .white.opacity(0.25)],
                                       startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(color: .white.opacity(0.18), radius: 16)
                    .padding(.trailing, 6)
            }
            .padding(22)
        }
        .frame(minHeight: 170)
        .shadow(color: .black.opacity(0.35), radius: 20, x: 0, y: 12)
    }

    private var gameSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("Select Game")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("2 options")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }

            ForEach(GameOption.allCases) { game in
                Button { onOpenGame(game) } label: {
                    gameCard(game)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func gameCard(_ game: GameOption) -> some View {
        HStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.10))
                    .frame(width: 56, height: 56)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.16), lineWidth: 1)
                    )
                Image(systemName: game.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(game.accent)
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(game.shortName)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(game.subtitle)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }

            Spacer()

            HStack(spacing: 6) {
                Text("Open")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                Image(systemName: "arrow.right")
                    .font(.system(size: 11, weight: .bold))
            }
            .foregroundStyle(.black)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Capsule().fill(Color.white)
            )
        }
        .padding(16)
        .premiumCardStyle(cornerRadius: 22)
    }

    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Quick Actions")
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .foregroundStyle(.white)

            HStack(spacing: 12) {
                quickActionTile(title: "Mods", subtitle: "Manage features", icon: "square.grid.2x2.fill") {
                    onOpenGame(selectedGame)
                }
                quickActionTile(title: "Status", subtitle: "System ready", icon: "checkmark.shield.fill") {
                    onOpenGame(selectedGame)
                }
            }
        }
    }

    private func quickActionTile(title: String, subtitle: String, icon: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                    .frame(width: 42, height: 42)
                    .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(Color.white.opacity(0.10)))
                Text(title)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .premiumCardStyle(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }
}
