import SwiftUI

/// Root flow: license gate → main panel. On launch a locally valid session
/// unlocks the app immediately (offline grace) and an online verification
/// refreshes the session in the background; a revoked / expired / tampered
/// session locks the app again.
struct MRCRootView: View {
    @State private var unlocked: Bool = false
    @State private var checkedLaunchSession: Bool = false

    var body: some View {
        Group {
            if unlocked {
                ContentView()
            } else {
                MRCLicenseView {
                    withAnimation(.easeInOut(duration: 0.25)) { unlocked = true }
                }
            }
        }
        .task { await checkLaunchSession() }
    }

    private func checkLaunchSession() async {
        guard !checkedLaunchSession else { return }
        checkedLaunchSession = true
        guard let stored = MRCLicenseStore.load(),
              MRCLicenseValidator.isLocallyValid(stored) else {
            unlocked = false
            return
        }
        unlocked = true

        // Background online verification; keeps the session fresh.
        do {
            let response = try await MRCLicenseAPI.verify(
                session: stored,
                deviceID: MRCLicenseCrypto.deviceID(),
                fingerprint: MRCLicenseCrypto.deviceFingerprint(),
                nonce: MRCLicenseCrypto.randomNonce()
            )
            _ = MRCLicenseStore.save(response.session)
        } catch {
            let current = MRCLicenseStore.load()
            if current == nil || !MRCLicenseValidator.isLocallyValid(current!) {
                withAnimation(.easeInOut(duration: 0.25)) { unlocked = false }
            }
        }
    }
}
