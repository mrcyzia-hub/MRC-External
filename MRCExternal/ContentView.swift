import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case holograms, modes, m, extras, info
    var id: String { rawValue }

    var title: String {
        switch self {
        case .holograms: return "Holograms"
        case .modes: return "Mode Skin"
        case .m: return "M"
        case .extras: return "Extras"
        case .info: return "More"
        }
    }

    var icon: String {
        switch self {
        case .holograms: return "cube.transparent.fill"
        case .modes: return "tshirt.fill"
        case .m: return "bolt.fill"
        case .extras: return "sparkles.rectangle.stack.fill"
        case .info: return "ellipsis"
        }
    }
}

enum GameOption: String, CaseIterable, Identifiable {
    case normal = "Free Fire Normal"
    case max = "Free Fire MAX"

    var id: String { rawValue }
    var shortName: String { rawValue }
    var subtitle: String {
        switch self {
        case .normal: return "Original experience"
        case .max: return "MAX graphics & effects"
        }
    }
    var icon: String {
        switch self {
        case .normal: return "flame.fill"
        case .max: return "flame.circle.fill"
        }
    }
    var accent: Color {
        switch self {
        case .normal: return .white
        case .max: return Color(red: 0.92, green: 0.82, blue: 0.62)
        }
    }
}

struct ContentView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var patchDraftCoordinator: PatchDraftCoordinator
    @EnvironmentObject private var patchStore: PatchProjectStore
    @EnvironmentObject private var repositoryStore: PackageRepositoryStore

    @State private var selectedTab: MainTab = .m
    @State private var selectedGame: GameOption = .normal
    @State private var showGameSelect: Bool = true
    @State private var showModsForGame: GameOption? = nil
    @State private var showSettingsSheet = false
    @State private var showLogsSheet = false

    var body: some View {
        ZStack {
            PremiumBackground()

            if showGameSelect {
                MRCGameSelectView(selectedGame: $selectedGame) {
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        showGameSelect = false
                    }
                }
            } else {
                VStack(spacing: 0) {
                    Group {
                        switch selectedTab {
                        case .m:
                            MRCFeatureListView(section: .m, selectedGame: $selectedGame)
                        case .holograms:
                            MRCFeatureListView(section: .hologram, selectedGame: $selectedGame)
                        case .modes:
                            MRCFeatureListView(section: .modes, selectedGame: $selectedGame)
                        case .extras:
                            ToolsHubView()
                        case .info:
                            MRCInfoView()
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .safeAreaInset(edge: .bottom) {
                    FloatingTabBar(selected: $selectedTab, onSwitchGame: {
                        withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                            showGameSelect = true
                        }
                    })
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 6)
                }
            }
        }
        .preferredColorScheme(.dark)
        .tint(.white)
        .sheet(item: $showModsForGame) { game in
            NavigationStack {
                ModsView(selectedGame: .constant(game), fixedGame: game)
            }
            .preferredColorScheme(.dark)
        }
        .onChange(of: selectedGame) { newValue in
            GameSelectorBridge.shared.current = newValue
        }
        .onChange(of: patchDraftCoordinator.request?.id) { requestID in
            if requestID != nil { selectedTab = .tools }
        }
        .onChange(of: patchDraftCoordinator.importRequest?.id) { requestID in
            if requestID != nil { selectedTab = .tools }
        }
        .patchStorePresentation(patchStore)
        .repositoryStorePresentation(repositoryStore, patchStore: patchStore)
    }
}

struct FloatingTabBar: View {
    @Binding var selected: MainTab
    var onSwitchGame: () -> Void = {}
    @Namespace private var ns

    private let sideTabs: [MainTab] = [.holograms, .modes, .extras, .info]

    var body: some View {
        HStack(spacing: 6) {
            tabButton(.holograms)
            tabButton(.modes)
            centerM
            tabButton(.extras)
            tabButton(.info)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(Color.black.opacity(0.55))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .strokeBorder(
                    LinearGradient(
                        colors: [MRCTheme.pink.opacity(0.55), Color.white.opacity(0.10), MRCTheme.blue.opacity(0.55)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: MRCTheme.pink.opacity(0.18), radius: 20, x: 0, y: 10)
    }

    private var centerM: some View {
        VStack(spacing: 0) {
            Button {
                withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                    selected = .m
                }
            } label: {
                ZStack {
                    Circle()
                        .fill(MRCTheme.buttonGradient)
                    Circle()
                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 1)
                    Text("M")
                        .font(.system(size: 22, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                }
                .frame(width: 52, height: 52)
                .shadow(color: MRCTheme.pink.opacity(0.55), radius: 14, y: 5)
                .offset(y: -14)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Main dashboard")

            Button(action: onSwitchGame) {
                Text(GameSelectorBridge.shared.current.panelTitle.uppercased())
                    .font(.system(size: 9, weight: .heavy, design: .rounded))
                    .tracking(0.5)
                    .foregroundStyle(MRCTheme.blueSoft)
            }
            .buttonStyle(.plain)
            .offset(y: -6)
        }
        .frame(maxWidth: .infinity)
    }

    private func tabButton(_ tab: MainTab) -> some View {
        let isSelected = selected == tab
        return Button {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selected = tab
            }
        } label: {
            VStack(spacing: 4) {
                ZStack {
                    if isSelected {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(MRCTheme.pink.opacity(0.18))
                            .matchedGeometryEffect(id: "tabbg", in: ns)
                            .frame(width: 52, height: 38)
                            .overlay(
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .strokeBorder(MRCTheme.pinkSoft.opacity(0.5), lineWidth: 1)
                            )
                    }
                    Image(systemName: tab.icon)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(isSelected ? AnyShapeStyle(MRCTheme.brandGradient) : AnyShapeStyle(Color.white.opacity(0.45)))
                }
                .frame(height: 38)
                Text(tab.title)
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .foregroundStyle(isSelected ? .white : .white.opacity(0.42))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(tab.title)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Small bridge so the tab bar can show the selected game without threading
/// another binding through every view.
final class GameSelectorBridge: ObservableObject {
    static let shared = GameSelectorBridge()
    @Published var current: GameOption = .normal
}
