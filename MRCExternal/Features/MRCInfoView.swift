import SwiftUI

/// Info tab: official WhatsApp channel, supported devices, developer & brand.
struct MRCInfoView: View {
    @AppStorage("mrc.selected.game.raw") private var selectedGameRaw: String = ""

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                brandCard
                channelCard
                devicesCard
                aboutCard
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 120)
        }
    }

    private var brandCard: some View {
        VStack(spacing: 14) {
            MRCBrandMark()
            HStack(spacing: 10) {
                MRCBadge(text: "Premium Panel", color: MRCTheme.pink)
                MRCBadge(text: "iOS 16 – 26", color: MRCTheme.blue)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 22)
        .background(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .fill(Color(red: 0.07, green: 0.06, blue: 0.12).opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MRCTheme.cardStroke, lineWidth: 1.2)
        )
    }

    private var channelCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            MRCInfoRowHeader(symbol: "bubble.left.and.bubble.right.fill", title: "Official WhatsApp Channel", subtitle: "News, updates & support")
            MRCNeonButton(title: "Join Channel", systemImage: "arrow.up.right", busy: false) {
                MRCLinks.openWhatsAppChannel()
            }
        }
        .padding(16)
        .background(MRCPanelCard())
    }

    private var devicesCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            MRCInfoRowHeader(symbol: "iphone.gen3", title: "Supported Devices", subtitle: "Works on iOS 16 – 26")
            VStack(alignment: .leading, spacing: 8) {
                MRCInfoBullet(text: "iPhone 7 and newer (iOS 16.0 – 26.x)")
                MRCInfoBullet(text: "No jailbreak required")
                MRCInfoBullet(text: "Device: \(AppInfo.displayMachineName) · iOS \(AppInfo.osVersion)")
            }
        }
        .padding(16)
        .background(MRCPanelCard())
    }

    private var aboutCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            MRCInfoRowHeader(symbol: "person.crop.circle.badge.shield.checkmark.fill", title: "About", subtitle: "Official information")
            MRCInfoKeyValue(key: "Developer", value: MRCLinks.developer)
            MRCInfoKeyValue(key: "Brand", value: "MRC External")
            MRCInfoKeyValue(key: "Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")
            MRCInfoKeyValue(key: "License", value: licenseSummary)
        }
        .padding(16)
        .background(MRCPanelCard())
    }

    private var licenseSummary: String {
        if let session = MRCLicenseStore.load(), MRCLicenseValidator.isLocallyValid(session) {
            return session.maskedKey
        }
        return "Not activated"
    }
}

// MARK: - Building blocks

struct MRCPanelCard: View {
    var body: some View {
        RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
            .fill(Color.white.opacity(0.05))
    }
}

struct MRCInfoRowHeader: View {
    let symbol: String
    let title: String
    let subtitle: String

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(MRCTheme.surface)
                Image(systemName: symbol)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(MRCTheme.brandGradient)
            }
            .frame(width: 38, height: 38)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(subtitle)
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
            }
            Spacer()
        }
    }
}

struct MRCInfoBullet: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(MRCTheme.blueSoft)
                .font(.system(size: 12))
            Text(text)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundStyle(MRCTheme.textSecondary)
        }
    }
}

struct MRCInfoKeyValue: View {
    let key: String
    let value: String

    var body: some View {
        HStack {
            Text(key)
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundStyle(MRCTheme.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 12.5, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
                .lineLimit(1)
        }
    }
}
