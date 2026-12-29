<p align="center">
  <b>MRC EXTERNAL</b>
</p>

<h1 align="center">MRC External</h1>

<p align="center">
  Premium external panel for <b>Free Fire Normal</b> and <b>Free Fire Max</b>.<br>
  Developer: <b>Mercy</b> · Controlled by the <b>MRCY Admin Dashboard</b>
</p>

| Item | Value |
| --- | --- |
| App | MRC External (External 1) |
| Supported iOS | **16.0 – 26.x** |
| Version | 1.0.0 (Build 1) |
| Base source | 3105 2.0 codebase (patch engine, file tools, container access, marketplace) |
| Bundle ID | `com.apple.mobile.MobileHouseArrest` (kept for backend compatibility) |
| UI theme | Professional pink + blue neon |
| Dashboard | Same Admin Dashboard as External 2 (single control center) |

## Flow

1. **License Gate** — a valid license key from the Admin Dashboard is required on first launch (server-backed activation/verification with offline grace, device binding and per-key app scope).
2. **Game Selection** — Free Fire Normal / Free Fire Max, each with its own separate feature configuration.
3. **Main Panel** — brand header, Online/Premium status card, FF Normal / FF Max switcher and a floating bottom dock with the **M** button in the centre.
4. **Feature Dashboard (M button)** — five sections:
   - **M** — main features (MDRAG, MBODY, MLOG…) with enable/disable per feature
   - **Holograms** — hologram-related features
   - **Mode Skins** — mode & skin options
   - **Extras** — additional tools & settings
   - **Info** — official WhatsApp channel, supported devices, Developer: Mercy, contacts

## Admin Dashboard connection

The app is controlled from the single Admin Dashboard (`dashboard/` in the
`Mercy-External-Super-Build` project):

- License keys are generated there with an **app scope** (`external_1`,
  `mercy_external`, or both).
- Feature sections (`m` / `hologram` / `modes` / `extras`) and every feature's
  enabled state, version and patch file are served per game via
  `GET /api/public/v1/patch/options?category=<cat>&product=external_1`.
- App updates (version, required flag, IPA file) are delivered per app via
  `GET /api/v1/app/update?product=external_1`.
- Devices report their iOS version, so the dashboard enforces the supported
  range (16.0 – 26) server-side.

## Build

- GitHub Actions: `.github/workflows/build-ipa.yml` builds
  `MRCExternal-<version>-unsigned.ipa` on every push to `main` / `master`
  or manual dispatch.
- Locally (macOS + Xcode 16+):
  ```bash
  xcodebuild -project MRCExternal.xcodeproj -scheme MRCExternal -configuration Release \
    -destination 'generic/platform=iOS' -derivedDataPath build \
    CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO CODE_SIGN_IDENTITY="" build
  ```

## License

GPL-3.0 — see [`LICENSE`](LICENSE) and [`THIRD_PARTY_NOTICES.md`](THIRD_PARTY_NOTICES.md).
