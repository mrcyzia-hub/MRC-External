import SwiftUI

struct ModFeature: Identifiable, Equatable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let category: ModCategory
}

enum ModCategory: String, CaseIterable, Identifiable {
    case all = "All"
    case aim = "Aim"
    case movement = "Movement"
    case visual = "Visual"
    var id: String { rawValue }
}

enum ModFeatureCatalog {
    static func features(for game: GameOption) -> [ModFeature] {
        let suffix = game == .max ? "MAX" : "Normal"
        return [
            ModFeature(id: "\(game.rawValue)-mdrag", name: "M Drag", description: "Smooth drag assist for \(suffix)", icon: "hand.draw.fill", category: .aim),
            ModFeature(id: "\(game.rawValue)-mlock", name: "M Lock", description: "Precision lock control for \(suffix)", icon: "scope", category: .aim),
            ModFeature(id: "\(game.rawValue)-mbody", name: "M Body", description: "Body optimization module for \(suffix)", icon: "figure.stand", category: .movement),
            ModFeature(id: "\(game.rawValue)-mrecoil", name: "M Recoil", description: "Stability & recoil balance for \(suffix)", icon: "waveform.path.ecg", category: .movement),
            ModFeature(id: "\(game.rawValue)-mvision", name: "M Vision", description: "Clear visual enhancement for \(suffix)", icon: "eye.fill", category: .visual)
        ]
    }
}

struct ModsView: View {
    @Binding var selectedGame: GameOption
    var fixedGame: GameOption? = nil

    @State private var searchText: String = ""
    @State private var selectedCategory: ModCategory = .all
    @State private var enabledFeatures: Set<String> = []
    @AppStorage("mods.enabled.ids") private var enabledFeaturesRaw: String = ""

    private var activeGame: GameOption { fixedGame ?? selectedGame }

    private var features: [ModFeature] {
        let base = ModFeatureCatalog.features(for: activeGame)
        return base.filter { f in
            let matchesCategory = selectedCategory == .all || f.category == selectedCategory
            let q = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
            let matchesSearch = q.isEmpty
                || f.name.localizedCaseInsensitiveContains(q)
                || f.description.localizedCaseInsensitiveContains(q)
            return matchesCategory && matchesSearch
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                if fixedGame == nil { gamePicker }
                searchBar
                categoryFilters
                featureList
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 120)
        }
        .navigationTitle(fixedGame == nil ? "Mods" : fixedGame!.shortName)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { loadEnabled() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 6) {
            if fixedGame == nil {
                Text("Mods")
                    .font(.system(size: 30, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
            }
            Text("Configure premium features for \(activeGame.shortName).")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.58))
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var gamePicker: some View {
        HStack(spacing: 10) {
            ForEach(GameOption.allCases) { game in
                let isOn = selectedGame == game
                Button {
                    withAnimation(.spring(response: 0.28, dampingFraction: 0.8)) { selectedGame = game }
                } label: {
                    HStack(spacing: 8) {
                        Image(systemName: game.icon)
                            .font(.system(size: 13, weight: .semibold))
                        Text(game == .normal ? "Normal" : "MAX")
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                    }
                    .foregroundStyle(isOn ? .black : .white.opacity(0.75))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(isOn ? Color.white : Color.white.opacity(0.06))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(isOn ? 0.0 : 0.14), lineWidth: 1)
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.white.opacity(0.6))
            TextField("Search features...", text: $searchText)
                .foregroundStyle(.white)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            if !searchText.isEmpty {
                Button { searchText = "" } label: {
                    Image(systemName: "xmark.circle.fill").foregroundStyle(.white.opacity(0.35))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 48)
        .background(RoundedRectangle(cornerRadius: 14, style: .continuous).fill(Color.white.opacity(0.07)))
        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Color.white.opacity(0.12), lineWidth: 1))
    }

    private var categoryFilters: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                ForEach(ModCategory.allCases) { cat in
                    let isOn = selectedCategory == cat
                    Button {
                        withAnimation(.easeInOut(duration: 0.18)) { selectedCategory = cat }
                    } label: {
                        Text(cat.rawValue)
                            .font(.system(size: 13, weight: .semibold, design: .rounded))
                            .foregroundStyle(isOn ? .black : .white.opacity(0.72))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Capsule().fill(isOn ? Color.white : Color.white.opacity(0.07)))
                            .overlay(Capsule().strokeBorder(Color.white.opacity(isOn ? 0 : 0.12), lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var featureList: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Features")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Spacer()
                Text("\(features.count) items")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.45))
            }

            if features.isEmpty {
                VStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 26, weight: .light))
                        .foregroundStyle(.white.opacity(0.5))
                    Text("No features found")
                        .font(.system(size: 15, weight: .semibold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 40)
                .premiumCardStyle(cornerRadius: 20)
            } else {
                ForEach(features) { feature in
                    featureRow(feature)
                }
            }
        }
    }

    private func featureRow(_ feature: ModFeature) -> some View {
        let isOn = enabledFeatures.contains(feature.id)
        return HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(isOn ? 0.16 : 0.07))
                    .frame(width: 48, height: 48)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(isOn ? 0.28 : 0.12), lineWidth: 1)
                    )
                Image(systemName: feature.icon)
                    .font(.system(size: 19, weight: .semibold))
                    .foregroundStyle(.white.opacity(isOn ? 1.0 : 0.72))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(feature.name)
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text(feature.description)
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.5))
                    .lineLimit(2)
            }

            Spacer()

            Toggle("", isOn: Binding(
                get: { enabledFeatures.contains(feature.id) },
                set: { newValue in
                    withAnimation(.spring(response: 0.22, dampingFraction: 0.8)) {
                        if newValue { enabledFeatures.insert(feature.id) } else { enabledFeatures.remove(feature.id) }
                        persistEnabled()
                    }
                }
            ))
            .labelsHidden()
            .tint(.white)
        }
        .padding(14)
        .premiumCardStyle(cornerRadius: 20)
    }

    private func loadEnabled() {
        let ids = enabledFeaturesRaw.split(separator: "|").map(String.init)
        enabledFeatures = Set(ids)
    }

    private func persistEnabled() {
        enabledFeaturesRaw = enabledFeatures.sorted().joined(separator: "|")
    }
}
