import SwiftUI

struct OnboardingView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.english.rawValue
    @State private var step = 0
    var onComplete: () -> Void

    private var language: AppLanguage { AppLanguage(rawValue: languageCode) ?? .english }

    var body: some View {
        ZStack {
            PremiumBackground()
            VStack(spacing: 0) {
                Spacer().frame(height: 24)
                HStack(spacing: 6) {
                    ForEach(0..<3, id: \.self) { i in
                        Capsule()
                            .fill(i <= step ? Color.white : Color.white.opacity(0.18))
                            .frame(width: i == step ? 28 : 10, height: 4)
                    }
                }
                .padding(.bottom, 24)

                TabView(selection: $step) {
                    page(
                        icon: "diamond.fill",
                        title: "Welcome to VIP",
                        message: "A premium, clean, and powerful experience built for performance."
                    ).tag(0)

                    VStack(spacing: 20) {
                        iconBadge("globe")
                        Text("Choose Language")
                            .font(.system(size: 28, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                        VStack(spacing: 10) {
                            ForEach(AppLanguage.allCases) { option in
                                let isOn = languageCode == option.rawValue
                                Button { languageCode = option.rawValue } label: {
                                    HStack {
                                        Text(option.displayName)
                                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                                            .foregroundStyle(.white)
                                        Spacer()
                                        Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                                            .foregroundStyle(isOn ? .white : .white.opacity(0.3))
                                    }
                                    .padding(16)
                                    .premiumCardStyle(cornerRadius: 16)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                    .tag(1)

                    page(
                        icon: "checkmark.shield.fill",
                        title: "Ready to Go",
                        message: "Your core system stays safe and unchanged. Enjoy the premium interface."
                    ).tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(reduceMotion ? nil : .easeInOut, value: step)

                Button {
                    if step < 2 {
                        withAnimation { step += 1 }
                    } else {
                        onComplete()
                    }
                } label: {
                    Text(step < 2 ? "Continue" : "Get Started")
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .foregroundStyle(.black)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Color.white))
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 24)
                .padding(.bottom, 28)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func page(icon: String, title: String, message: String) -> some View {
        VStack(spacing: 20) {
            iconBadge(icon)
            Text(title)
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(message)
                .font(.system(size: 15, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.62))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .padding(.horizontal, 20)
    }

    private func iconBadge(_ name: String) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white.opacity(0.08))
                .frame(width: 96, height: 96)
                .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).strokeBorder(Color.white.opacity(0.18), lineWidth: 1))
            Image(systemName: name)
                .font(.system(size: 38, weight: .semibold))
                .foregroundStyle(.white)
        }
        .shadow(color: .white.opacity(0.08), radius: 18)
    }
}
