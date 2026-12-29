import SwiftUI

struct SettingsEmbeddedView: View {
    @EnvironmentObject private var appState: AppState
    @AppStorage(AppLanguage.storageKey) private var languageCode = AppLanguage.english.rawValue

    private var language: AppLanguage { AppLanguage(rawValue: languageCode) ?? .english }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                profileCard
                languageCard
                deviceCard
                statusCard
                aboutCard
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 120)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Settings")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Personalize your premium experience")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
        }
    }

    private var profileCard: some View {
        HStack(spacing: 14) {
            AppLogo(size: 56)
            VStack(alignment: .leading, spacing: 4) {
                Text("3105 VIP")
                    .font(.system(size: 20, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Version \(appVersion)")
                    .font(.system(size: 13, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.55))
            }
            Spacer()
            Text("PRO")
                .font(.system(size: 11, weight: .heavy, design: .rounded))
                .tracking(1)
                .foregroundStyle(.black)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(Capsule().fill(Color.white))
        }
        .padding(18)
        .premiumCardStyle(cornerRadius: 22)
    }

    private var languageCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("Language", icon: "globe")
            HStack(spacing: 10) {
                ForEach(AppLanguage.allCases) { option in
                    let isOn = languageCode == option.rawValue
                    Button { languageCode = option.rawValue } label: {
                        Text(option.displayName)
                            .font(.system(size: 14, weight: .semibold, design: .rounded))
                            .foregroundStyle(isOn ? .black : .white.opacity(0.8))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .background(RoundedRectangle(cornerRadius: 12, style: .continuous).fill(isOn ? Color.white : Color.white.opacity(0.06)))
                            .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Color.white.opacity(isOn ? 0 : 0.12), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .padding(18)
        .premiumCardStyle(cornerRadius: 22)
    }

    private var deviceCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("Device", icon: "iphone")
            infoRow("Model", AppInfo.displayMachineName)
            divider
            infoRow("iOS Version", "\(AppInfo.osVersion) (\(AppInfo.osBuild))")
        }
        .padding(18)
        .premiumCardStyle(cornerRadius: 22)
    }

    private var statusCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionTitle("System Status", icon: "shield.checkered")
            HStack {
                Text("Compatibility")
                    .font(.system(size: 14, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Text(appState.isSupported ? "Supported" : "Limited")
                    .font(.system(size: 12, weight: .bold, design: .rounded))
                    .foregroundStyle(appState.isSupported ? .black : .white)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Capsule().fill(appState.isSupported ? Color.white : Color.white.opacity(0.15)))
            }
            divider
            infoRow("Supported Range", "iOS 17 – 26 / 27 beta")
        }
        .padding(18)
        .premiumCardStyle(cornerRadius: 22)
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionTitle("About", icon: "info.circle")
            Text("Premium dark interface with a clean, modern experience. Core system functions remain stable and untouched.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(18)
        .premiumCardStyle(cornerRadius: 22)
    }

    private func sectionTitle(_ title: String, icon: String) -> some View {
        Label(title, systemImage: icon)
            .font(.system(size: 15, weight: .bold, design: .rounded))
            .foregroundStyle(.white)
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.62))
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .semibold, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.trailing)
        }
    }

    private var divider: some View {
        Rectangle().fill(Color.white.opacity(0.08)).frame(height: 1)
    }

    private var appVersion: String {
        Bundle.main.object(forInfoDictionaryKey: "AppReleaseDisplayVersion") as? String
            ?? Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
            ?? "1.0"
    }
}
