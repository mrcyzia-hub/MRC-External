import SwiftUI

/// One panel section (M / Holograms / Mode Skins / Extras): game pills on top,
/// then feature rows with an Inject button, matching the MRC reference design.
struct MRCFeatureListView: View {
    let section: MRCPanelSection
    @Binding var selectedGame: GameOption

    @StateObject private var store = MRCFeatureStore.shared
    @State private var searchText: String = ""

    @AppStorage private var enabledRaw: String

    init(section: MRCPanelSection, selectedGame: Binding<GameOption>) {
        self.section = section
        _selectedGame = selectedGame
        _enabledRaw = AppStorage(wrappedValue: "", "mrc.enabled.\(section.rawValue)")
    }

    private var enabledIDs: Set<String> {
        Set(enabledRaw.split(separator: ",").map(String.init))
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                gamePills
                sectionHeader
                if let error = store.lastError { errorStrip(error) }
                featureList
                if store.usesFallback(section: section, game: selectedGame) { fallbackNote }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 120)
        }
        .refreshable { await store.refresh(game: selectedGame) }
        .task(id: "\(section.rawValue)-\(selectedGame.rawValue)") {
            store.restoreCache(game: selectedGame)
            await store.refreshIfNeeded(game: selectedGame)
        }
    }

    // MARK: header

    private var gamePills: some View {
        HStack(spacing: 10) {
            ForEach(GameOption.allCases) { game in
                let isOn = selectedGame == game
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        selectedGame = game
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: game == .max ? "crown.fill" : "bolt.fill")
                        Text(game.panelTitle)
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(isOn ? .white : .white.opacity(0.65))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 11)
                    .background(
                        Capsule().fill(isOn ? AnyShapeStyle(MRCTheme.buttonGradient) : AnyShapeStyle(Color.white.opacity(0.06)))
                    )
                    .overlay(Capsule().strokeBorder(isOn ? Color.white.opacity(0.4) : MRCTheme.border, lineWidth: 1))
                    .shadow(color: isOn ? MRCTheme.pink.opacity(0.35) : .clear, radius: 10, y: 4)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var sectionHeader: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(MRCTheme.surface)
                Image(systemName: section.symbol)
                    .font(.system(size: 17, weight: .bold))
                    .foregroundStyle(MRCTheme.brandGradient)
            }
            .frame(width: 44, height: 44)
            VStack(alignment: .leading, spacing: 3) {
                Text(section.title)
                    .font(.system(size: 19, weight: .heavy, design: .rounded))
                    .foregroundStyle(.white)
                Text(section.subtitle)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
            }
            Spacer()
            MRCBadge(text: "Recommended", color: MRCTheme.blue)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .fill(Color(red: 0.07, green: 0.06, blue: 0.12).opacity(0.85))
        )
        .overlay(
            RoundedRectangle(cornerRadius: MRCTheme.cardCornerRadius, style: .continuous)
                .strokeBorder(MRCTheme.cardStroke, lineWidth: 1.1)
        )
    }

    private func errorStrip(_ message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "wifi.exclamationmark")
            Text("Dashboard unreachable — showing built-in features.")
                .font(.system(size: 12, weight: .semibold, design: .rounded))
        }
        .foregroundStyle(MRCTheme.pinkSoft)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(Capsule().fill(MRCTheme.pink.opacity(0.10)))
    }

    // MARK: features

    private var visibleFeatures: [MRCRemoteFeature] {
        let list = store.features(section: section, game: selectedGame)
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return list }
        return list.filter {
            $0.name.localizedCaseInsensitiveContains(query)
                || $0.description.localizedCaseInsensitiveContains(query)
        }
    }

    private var featureList: some View {
        LazyVStack(spacing: 10) {
            ForEach(visibleFeatures) { feature in
                MRCFeatureRow(
                    feature: feature,
                    enabled: enabledIDs.contains(feature.id),
                    onToggle: { toggle(feature.id) },
                    onDownload: { shareFeature(feature) }
                )
            }
        }
    }

    private var fallbackNote: some View {
        Text("Built-in features — connect to the Admin Dashboard for live updates.")
            .font(.system(size: 11.5, weight: .medium, design: .rounded))
            .foregroundStyle(MRCTheme.textSecondary.opacity(0.8))
    }

    private func toggle(_ id: String) {
        var current = enabledIDs
        if current.contains(id) { current.remove(id) } else { current.insert(id) }
        enabledRaw = current.sorted().joined(separator: ",")
    }

    private func shareFeature(_ feature: MRCRemoteFeature) {
        guard let url = feature.downloadURL else { return }
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        UIApplication.shared.windows.first(where: { $0.isKeyWindow })?.rootViewController?.present(activity, animated: true)
    }
}

// MARK: - Row

struct MRCFeatureRow: View {
    let feature: MRCRemoteFeature
    let enabled: Bool
    let onToggle: () -> Void
    let onDownload: () -> Void

    private var symbol: String {
        let name = feature.name.lowercased()
        if name.contains("drag") || name.contains("aim") { return "scope" }
        if name.contains("holog") || name.contains("holo") { return "cube.transparent.fill" }
        if name.contains("skin") || name.contains("char") || name.contains("mode") { return "tshirt.fill" }
        if name.contains("log") { return "doc.text.fill" }
        if name.contains("ban") || name.contains("safe") { return "shield.checkerboard" }
        if name.contains("fps") || name.contains("boost") || name.contains("cache") { return "gauge.high" }
        return "sparkles"
    }

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 13, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [MRCTheme.pink.opacity(enabled ? 0.85 : 0.35), MRCTheme.blue.opacity(enabled ? 0.8 : 0.30)],
                            startPoint: .topLeading, endPoint: .bottomTrailing
                        )
                    )
                Image(systemName: symbol)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
            }
            .frame(width: 46, height: 46)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 6) {
                    Text(feature.name)
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                    if !feature.version.isEmpty {
                        Text("v\(feature.version)")
                            .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                            .foregroundStyle(MRCTheme.blueSoft)
                    }
                }
                Text(feature.description.isEmpty ? feature.sectionLabel : feature.description)
                    .font(.system(size: 11.5, weight: .medium, design: .rounded))
                    .foregroundStyle(MRCTheme.textSecondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)

            if feature.downloadURL != nil {
                Button(action: onDownload) {
                    Image(systemName: "square.and.arrow.down")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MRCTheme.blueSoft)
                        .padding(9)
                        .background(Circle().fill(MRCTheme.blue.opacity(0.16)))
                }
                .buttonStyle(.plain)
            }

            Button(action: onToggle) {
                HStack(spacing: 5) {
                    Image(systemName: enabled ? "checkmark" : "syringe.fill")
                    Text(enabled ? "Injected" : "Inject")
                        .font(.system(size: 12.5, weight: .heavy, design: .rounded))
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 13)
                .padding(.vertical, 8)
                .background(
                    Capsule().fill(enabled ? AnyShapeStyle(MRCTheme.blue.gradient) : AnyShapeStyle(MRCTheme.pink.gradient))
                )
                .overlay(Capsule().strokeBorder(Color.white.opacity(0.35), lineWidth: 1))
                .shadow(color: (enabled ? MRCTheme.blue : MRCTheme.pink).opacity(0.4), radius: 8, y: 3)
            }
            .buttonStyle(.plain)
        }
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.08, green: 0.07, blue: 0.14).opacity(0.9))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(enabled ? MRCTheme.blue.opacity(0.5) : MRCTheme.cardStroke, lineWidth: 1)
        )
    }
}
