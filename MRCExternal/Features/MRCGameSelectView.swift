import SwiftUI

/// Game selection screen shown after the license gate: Free Fire Normal / Free Fire Max.
struct MRCGameSelectView: View {
    @Binding var selectedGame: GameOption
    var onContinue: () -> Void

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                MRCBrandMark()
                statusCard
                ForEach(GameOption.allCases) { game in
                    gameCard(game)
                }
                Spacer(minLength: 8)
                Text("Choose a game to open its own feature dashboard.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
            }
            .padding(.horizontal, 20)
            .padding(.top, 34)
            .padding(.bottom, 40)
        }
        .preferredColorScheme(.dark)
    }

    private var statusCard: some View {
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(MRCTheme.buttonGradient)
                    .overlay(Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1.4))
                Text("M")
                    .font(.system(size: 24, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
            }
            .frame(width: 58, height: 58)
            .shadow(color: MRCTheme.pink.opacity(0.5), radius: 12, y: 4)

            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 6) {
                    Text("MRC External")
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundStyle(MRCTheme.blueSoft)
                }
                HStack(spacing: 5) {
                    Circle().fill(Color.green).frame(width: 7, height: 7)
                    Text("Online • Premium Panel")
                        .font(.system(size: 11.5, weight: .semibold, design: .rounded))
                        .foregroundStyle(MRCTheme.textSecondary)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Image(systemName: "shield.checkerboard")
                    .foregroundStyle(MRCTheme.blueSoft)
                Text("100% Safe")
                    .font(.system(size: 10, weight: .heavy, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .fill(Color(red: 0.07, green: 0.06, blue: 0.12).opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MRCTheme.cardStroke, lineWidth: 1.2)
        )
        .shadow(color: MRCTheme.pink.opacity(0.18), radius: 22, y: 8)
    }

    private func gameCard(_ game: GameOption) -> some View {
        let isOn = selectedGame == game
        return Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedGame = game
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
                onContinue()
            }
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(isOn ? AnyShapeStyle(MRCTheme.buttonGradient) : AnyShapeStyle(Color.white.opacity(0.07)))
                    Image(systemName: game == .max ? "crown.fill" : "flame.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                }
                .frame(width: 56, height: 56)

                VStack(alignment: .leading, spacing: 4) {
                    Text(game.rawValue)
                        .font(.system(size: 17, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                    Text(game == .max ? "MAX graphics & effects" : "Original experience")
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(MRCTheme.textSecondary)
                }
                Spacer()
                Image(systemName: isOn ? "checkmark.circle.fill" : "chevron.right")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(isOn ? MRCTheme.blueSoft : MRCTheme.pinkSoft)
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                    .fill(Color(red: 0.08, green: 0.07, blue: 0.14).opacity(0.9))
            )
            .overlay(
                RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                    .strokeBorder(isOn ? MRCTheme.blue.opacity(0.6) : MRCTheme.cardStroke, lineWidth: 1.2)
            )
            .shadow(color: isOn ? MRCTheme.blue.opacity(0.30) : MRCTheme.pink.opacity(0.16), radius: 18, y: 7)
        }
        .buttonStyle(.plain)
    }
}
