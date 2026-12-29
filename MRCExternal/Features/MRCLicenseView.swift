import SwiftUI

/// License key gate. A valid dashboard-issued key (or the built-in master key)
/// is required before anything else in the app becomes reachable.
struct MRCLicenseView: View {
    var onUnlocked: () -> Void

    @State private var keyText: String = ""
    @State private var busy: Bool = false
    @State private var errorMessage: String?
    @FocusState private var keyFocused: Bool

    private var formattedKey: String {
        let cleaned = keyText.uppercased().filter { $0.isLetter || $0.isNumber }
        var result = ""
        var count = 0
        for ch in cleaned.prefix(20) {
            if count > 0 && count % 4 == 0 { result.append("-") }
            result.append(ch)
            count += 1
        }
        return result
    }

    var body: some View {
        ZStack {
            MRCBackground()
            ScrollView(showsIndicators: false) {
                VStack(spacing: 22) {
                    header
                    keyCard
                    if let errorMessage { errorCard(errorMessage) }
                    helpCard
                    footer
                }
                .padding(.horizontal, 22)
                .padding(.top, 30)
                .padding(.bottom, 40)
            }
        }
        .preferredColorScheme(.dark)
    }

    private var header: some View {
        VStack(spacing: 18) {
            MRCBrandMark()
            Text("PREMIUM PANEL")
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .tracking(3)
                .foregroundStyle(MRCTheme.pinkSoft)
        }
    }

    private var keyCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "key.fill")
                    .foregroundStyle(MRCTheme.brandGradient)
                Text("ENTER LICENSE KEY")
                    .font(.system(size: 14, weight: .heavy, design: .rounded))
                    .tracking(1.5)
                    .foregroundStyle(.white)
            }

            Text("A valid key from the MRCY Admin Dashboard is required to unlock the panel.")
                .font(.system(size: 12.5, weight: .medium, design: .rounded))
                .foregroundStyle(MRCTheme.textSecondary)

            TextField("MRCY-XXXX-XXXX-XXXX-XXXX", text: $keyText)
                .textFieldStyle(.plain)
                .focused($keyFocused)
                .font(.system(size: 17, weight: .bold, design: .monospaced))
                .foregroundStyle(.white)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.characters)
                .keyboardType(.asciiCapable)
                .padding(14)
                .background(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.06))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .strokeBorder(MRCTheme.cardStroke, lineWidth: 1.2)
                )
                .onSubmit { Task { await activate() } }

            MRCNeonButton(title: busy ? "Verifying…" : "Activate License", systemImage: "checkmark.shield.fill", busy: busy) {
                Task { await activate() }
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .fill(Color(red: 0.07, green: 0.06, blue: 0.12).opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MRCTheme.cardStroke, lineWidth: 1.2)
        )
        .shadow(color: MRCTheme.pink.opacity(0.18), radius: 24, y: 10)
    }

    private func errorCard(_ message: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundStyle(MRCTheme.pink)
            Text(message)
                .font(.system(size: 12.5, weight: .semibold, design: .rounded))
                .foregroundStyle(.white.opacity(0.9))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(MRCTheme.pink.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .strokeBorder(MRCTheme.pink.opacity(0.4), lineWidth: 1)
        )
    }

    private var helpCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label {
                Text("Need a license key?")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            } icon: {
                Image(systemName: "questionmark.circle.fill")
                    .foregroundStyle(MRCTheme.blueSoft)
            }
            MRCNeonButton(title: "Join WhatsApp Channel", systemImage: "bubble.left.and.bubble.right.fill", busy: false) {
                MRCLinks.openWhatsAppChannel()
            }
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .fill(Color.white.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MRCTheme.cardStroke, lineWidth: 1)
        )
    }

    private var footer: some View {
        VStack(spacing: 4) {
            Text("Developer: Mercy")
                .font(.system(size: 12, weight: .bold, design: .rounded))
                .foregroundStyle(MRCTheme.textSecondary)
            Text("MRC External v\(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0")")
                .font(.system(size: 11, weight: .medium, design: .rounded))
                .foregroundStyle(MRCTheme.textSecondary.opacity(0.7))
        }
    }

    // MARK: activation

    private func activate() async {
        guard !busy else { return }
        let raw = formattedKey.replacingOccurrences(of: "-", with: "")
        guard raw.count >= 12 else {
            errorMessage = "Enter the full license key (16 characters)."
            return
        }
        busy = true
        errorMessage = nil
        defer { busy = false }

        // Built-in master key unlocks without the license server.
        if MRCMasterKey.matches(formattedKey) {
            if MRCLicenseStore.save(MRCMasterKey.makeSession()) {
                onUnlocked()
                return
            }
            errorMessage = "Could not save the license session. Try again."
            return
        }

        do {
            let response = try await MRCLicenseAPI.activate(
                key: formattedKey,
                deviceID: MRCLicenseCrypto.deviceID(),
                fingerprint: MRCLicenseCrypto.deviceFingerprint(),
                nonce: MRCLicenseCrypto.randomNonce()
            )
            guard MRCLicenseStore.save(response.session) else {
                throw MRCLicenseAPIError.invalidResponse
            }
            onUnlocked()
        } catch let error as MRCLicenseAPIError {
            errorMessage = error.errorDescription ?? "Activation failed."
        } catch {
            errorMessage = "Could not reach the license server. Check your connection and try again."
        }
    }
}

/// Brand links shared by the gate and the Info tab.
enum MRCLinks {
    /// Official WhatsApp channel (join / copy).
    static let whatsappChannelURL = URL(string: "https://chat.whatsapp.com/IsV6DwhPkeJH40vC17XJV2")!
    static let developer = "Mercy"

    static func openWhatsAppChannel() {
        UIApplication.shared.open(whatsappChannelURL)
    }
}
