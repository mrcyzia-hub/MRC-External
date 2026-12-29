import SwiftUI

struct ToolsHubView: View {
    @Environment(\.appLanguage) private var language
    @EnvironmentObject private var patchStore: PatchProjectStore
    @EnvironmentObject private var repositoryStore: PackageRepositoryStore

    @State private var showPatches = false
    @State private var showFiles = false
    @State private var showCleaner = false
    @State private var showWallpaper = false
    @State private var showSources = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                header
                toolsGrid
                systemNote
            }
            .padding(.horizontal, 20)
            .padding(.top, 14)
            .padding(.bottom, 120)
        }
        .sheet(isPresented: $showPatches) {
            PatchProjectsView()
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showFiles) {
            AppDataBrowserView(tabSession: .constant(FilesTabSession()), onOpenSettings: {}, onOpenLogs: {})
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showCleaner) {
            CleanerView()
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showWallpaper) {
            WallpaperLabView()
                .preferredColorScheme(.dark)
        }
        .sheet(isPresented: $showSources) {
            NavigationStack {
                RepositorySourcesView(onOpenSettings: {}, onOpenLogs: {})
            }
            .preferredColorScheme(.dark)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Tools")
                .font(.system(size: 30, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
            Text("Essential utilities, kept clean and powerful.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundStyle(.white.opacity(0.55))
        }
    }

    private var toolsGrid: some View {
        VStack(spacing: 12) {
            toolRow(title: "Patch Manager", subtitle: "Manage installed patches & packages", icon: "square.stack.3d.up.fill", badge: "\(patchStore.items.count)") {
                showPatches = true
            }
            toolRow(title: "File Manager", subtitle: "Browse app data and files", icon: "folder.fill", badge: nil) {
                showFiles = true
            }
            toolRow(title: "Cleaner", subtitle: "Free up space safely", icon: "sparkles", badge: nil) {
                showCleaner = true
            }
            toolRow(title: "Wallpaper", subtitle: "Import and apply wallpapers", icon: "photo.on.rectangle.angled", badge: nil) {
                showWallpaper = true
            }
            toolRow(title: "Sources", subtitle: "Manage package sources", icon: "shippingbox.fill", badge: repositoryStore.sources.isEmpty ? nil : "\(repositoryStore.sources.count)") {
                showSources = true
            }
        }
    }

    private func toolRow(title: String, subtitle: String, icon: String, badge: String?, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(Color.white.opacity(0.09))
                        .frame(width: 48, height: 48)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
                        )
                    Image(systemName: icon)
                        .font(.system(size: 19, weight: .semibold))
                        .foregroundStyle(.white)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16, weight: .bold, design: .rounded))
                        .foregroundStyle(.white)
                    Text(subtitle)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundStyle(.white.opacity(0.5))
                }
                Spacer()
                if let badge {
                    Text(badge)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(Capsule().fill(Color.white.opacity(0.10)))
                }
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.35))
            }
            .padding(14)
            .premiumCardStyle(cornerRadius: 20)
        }
        .buttonStyle(.plain)
    }

    private var systemNote: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: "lock.shield.fill")
                .foregroundStyle(.white.opacity(0.8))
            VStack(alignment: .leading, spacing: 4) {
                Text("Core System Intact")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                Text("Backend, backup, and core functions remain unchanged. New features can be added safely.")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(.white.opacity(0.52))
            }
        }
        .padding(16)
        .premiumCardStyle(cornerRadius: 18)
    }
}
