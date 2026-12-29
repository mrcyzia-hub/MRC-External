import SwiftUI

enum MainTab: String, CaseIterable, Identifiable {
    case home, mods, logs, settings, tools
    var id: String { rawValue }

    var title: String {
        switch self {
        case .home: return "Home"
        case .mods: return "Mods"
        case .logs: return "Logs"
        case .settings: return "Settings"
        case .tools: return "Tools"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .mods: return "square.grid.2x2.fill"
        case .logs: return "doc.text.fill"
        case .settings: return "gearshape.fill"
        case .tools: return "wrench.and.screwdriver.fill"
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

    @State private var selectedTab: MainTab = .home
    @State private var selectedGame: GameOption = .normal
    @State private var showModsForGame: GameOption? = nil
    @State private var showSettingsSheet = false
    @State private var showLogsSheet = false

    var body: some View {
        ZStack {
            PremiumBackground()

            VStack(spacing: 0) {
                Group {
                    switch selectedTab {
                    case .home:
                        HomePremiumView(
                            selectedGame: $selectedGame,
                            onOpenGame: { game in
                                selectedGame = game
                                showModsForGame = game
                            },
                            onOpenSettings: { selectedTab = .settings }
                        )
                    case .mods:
                        ModsView(selectedGame: $selectedGame)
                    case .logs:
                        LogsEmbeddedView()
                    case .settings:
                        SettingsEmbeddedView()
                    case .tools:
                        ToolsHubView()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .safeAreaInset(edge: .bottom) {
                FloatingTabBar(selected: $selectedTab)
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 6)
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
    @Namespace private var ns

    var body: some View {
        HStack(spacing: 6) {
            ForEach(MainTab.allCases) { tab in
                let isSelected = selected == tab
                Button {
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        selected = tab
                    }
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 14, style: .continuous)
                                    .fill(Color.white.opacity(0.14))
                                    .matchedGeometryEffect(id: "tabbg", in: ns)
                                    .frame(width: 52, height: 38)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .strokeBorder(Color.white.opacity(0.22), lineWidth: 1)
                                    )
                            }
                            Image(systemName: tab.icon)
                                .font(.system(size: 17, weight: .semibold))
                                .foregroundStyle(isSelected ? .white : .white.opacity(0.45))
                        }
                        .frame(height: 38)
                        Text(tab.title)
                            .font(.system(size: 10, weight: .semibold))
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
                        colors: [Color.white.opacity(0.28), Color.white.opacity(0.06), Color.white.opacity(0.18)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
        .shadow(color: .black.opacity(0.45), radius: 20, x: 0, y: 10)
        .shadow(color: .white.opacity(0.05), radius: 1, x: 0, y: -1)
    }
}
