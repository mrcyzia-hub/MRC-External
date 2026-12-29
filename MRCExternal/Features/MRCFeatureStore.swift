import Foundation
import SwiftUI

// MARK: - Remote feature catalog (served by the Admin Dashboard)

/// One feature card coming from the dashboard's patch feed:
/// `GET /api/public/v1/patch/options?category=<game>&product=external_1`
struct MRCRemoteFeature: Identifiable, Codable, Equatable {
    let id: String
    let name: String
    let description: String
    let version: String
    let tag: String
    let section: String
    let sectionLabel: String
    let downloadURL: URL?

    enum CodingKeys: String, CodingKey {
        case id, name, title, description, version, tag, section
        case sectionLabel = "section_label"
        case downloadURL = "download_url"
        case hasFile = "has_file"
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        id = try c.decode(String.self, forKey: .id)
        name = (try? c.decode(String.self, forKey: .name)) ?? (try c.decode(String.self, forKey: .title))
        description = (try? c.decode(String.self, forKey: .description)) ?? ""
        version = (try? c.decode(String.self, forKey: .version)) ?? ""
        tag = (try? c.decode(String.self, forKey: .tag)) ?? ""
        section = (try? c.decode(String.self, forKey: .section)) ?? ""
        sectionLabel = (try? c.decode(String.self, forKey: .sectionLabel)) ?? ""
        downloadURL = try? c.decode(URL.self, forKey: .downloadURL)
    }

    init(id: String, name: String, description: String, version: String, tag: String, section: String, sectionLabel: String, downloadURL: URL?) {
        self.id = id
        self.name = name
        self.description = description
        self.version = version
        self.tag = tag
        self.section = section
        self.sectionLabel = sectionLabel
        self.downloadURL = downloadURL
    }
}

// MARK: - Panel sections (match the dashboard section keys)

enum MRCPanelSection: String, CaseIterable, Identifiable {
    case m = "m"
    case hologram = "hologram"
    case modes = "modes"
    case extras = "extras"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .m: return "M"
        case .hologram: return "Holograms"
        case .modes: return "Mode Skins"
        case .extras: return "Extras"
        }
    }

    var subtitle: String {
        switch self {
        case .m: return "Main features · MDRAG, MBODY, MLOG…"
        case .hologram: return "Location, Prefire & Hologram options"
        case .modes: return "Bundle files, skins & modes"
        case .extras: return "Extra tools & options"
        }
    }

    var symbol: String {
        switch self {
        case .m: return "bolt.fill"
        case .hologram: return "square.stack.3d.up.fill"
        case .modes: return "tshirt.fill"
        case .extras: return "sparkles.rectangle.stack.fill"
        }
    }

    static let fallbackFeatures: [MRCPanelSection: [MRCRemoteFeature]] = [
        .m: [
            MRCRemoteFeature(id: "fb-m-mdrag", name: "MDRAG", description: "Aim Drag", version: "1.0", tag: "SAFE", section: "m", sectionLabel: "M", downloadURL: nil),
            MRCRemoteFeature(id: "fb-m-mbody", name: "MBODY", description: "Aim Body", version: "1.0", tag: "SAFE", section: "m", sectionLabel: "M", downloadURL: nil),
            MRCRemoteFeature(id: "fb-m-mlog", name: "MLOG", description: "Match Log", version: "1.0", tag: "SAFE", section: "m", sectionLabel: "M", downloadURL: nil),
            MRCRemoteFeature(id: "fb-m-magic", name: "Aim Magic", description: "Magic aim assist", version: "1.0", tag: "SAFE", section: "m", sectionLabel: "M", downloadURL: nil),
            MRCRemoteFeature(id: "fb-m-head", name: "Aim Head", description: "Headshot assist", version: "1.0", tag: "SAFE", section: "m", sectionLabel: "M", downloadURL: nil)
        ],
        .hologram: [
            MRCRemoteFeature(id: "fb-holo-ring", name: "Holo Ring", description: "Enemy ring highlight", version: "1.0", tag: "LOCATION", section: "hologram", sectionLabel: "HOLOGRAMS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-holo-trace", name: "Holo Trace", description: "Trace markers", version: "1.0", tag: "LOCATION", section: "hologram", sectionLabel: "HOLOGRAMS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-holo-sky", name: "Holo Sky", description: "Sky hologram mode", version: "1.0", tag: "LOCATION", section: "hologram", sectionLabel: "HOLOGRAMS", downloadURL: nil)
        ],
        .modes: [
            MRCRemoteFeature(id: "fb-mode-evo", name: "Evo Skin Unlock", description: "Evo skins", version: "1.0", tag: "SKIN", section: "modes", sectionLabel: "MODE SKINS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-mode-char", name: "Character Style", description: "Character bundles", version: "1.0", tag: "SKIN", section: "modes", sectionLabel: "MODE SKINS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-mode-gun", name: "Gun Skin", description: "Weapon skins", version: "1.0", tag: "SKIN", section: "modes", sectionLabel: "MODE SKINS", downloadURL: nil)
        ],
        .extras: [
            MRCRemoteFeature(id: "fb-extra-antiban", name: "Anti Ban", description: "Protection layer", version: "1.0", tag: "SAFE", section: "extras", sectionLabel: "EXTRAS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-extra-fps", name: "FPS Boost", description: "Performance boost", version: "1.0", tag: "SAFE", section: "extras", sectionLabel: "EXTRAS", downloadURL: nil),
            MRCRemoteFeature(id: "fb-extra-cache", name: "Cache Cleaner", description: "Free memory", version: "1.0", tag: "SAFE", section: "extras", sectionLabel: "EXTRAS", downloadURL: nil)
        ]
    ]
}

// MARK: - Store

/// Fetches and caches the dashboard feature feed for the selected game.
@MainActor
final class MRCFeatureStore: ObservableObject {
    static let shared = MRCFeatureStore()

    @Published private(set) var featuresBySection: [String: [MRCRemoteFeature]] = [:]
    @Published private(set) var lastUpdated: Date?
    @Published private(set) var loading: Bool = false
    @Published private(set) var lastError: String?

    private static let cacheKey = "mrc.features.cache.v1"
    private var loadedCategory: String?

    func features(section: MRCPanelSection, game: GameOption) -> [MRCRemoteFeature] {
        let remote = featuresBySection[section.rawValue] ?? []
        return remote.isEmpty ? (MRCPanelSection.fallbackFeatures[section] ?? []) : remote
    }

    func usesFallback(section: MRCPanelSection, game: GameOption) -> Bool {
        (featuresBySection[section.rawValue] ?? []).isEmpty
    }

    func refreshIfNeeded(game: GameOption) async {
        let category = game.dashboardCategory
        guard loadedCategory != category else { return }
        await refresh(game: game)
    }

    func refresh(game: GameOption) async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        do {
            let options = try await Self.fetch(category: game.dashboardCategory)
            var bySection: [String: [MRCRemoteFeature]] = [:]
            for option in options {
                bySection[option.section, default: []].append(option)
            }
            featuresBySection = bySection
            lastUpdated = Date()
            lastError = nil
            loadedCategory = game.dashboardCategory
            Self.saveCache(bySection, category: game.dashboardCategory)
        } catch {
            lastError = error.localizedDescription
        }
    }

    func restoreCache(game: GameOption) {
        guard featuresBySection.isEmpty,
              let raw = UserDefaults.standard.string(forKey: Self.cacheKey),
              let data = raw.data(using: .utf8),
              let wrapper = try? JSONDecoder().decode(CacheEntry.self, from: data),
              wrapper.category == game.dashboardCategory else { return }
        featuresBySection = wrapper.features
        loadedCategory = wrapper.category
    }

    private struct CacheEntry: Codable {
        let category: String
        let features: [String: [MRCRemoteFeature]]
    }

    private static func saveCache(_ features: [String: [MRCRemoteFeature]], category: String) {
        guard let data = try? JSONEncoder().encode(CacheEntry(category: category, features: features)),
              let raw = String(data: data, encoding: .utf8) else { return }
        UserDefaults.standard.set(raw, forKey: cacheKey)
    }

    private static func fetch(category: String) async throws -> [MRCRemoteFeature] {
        guard let base = await MRCLicenseConfiguration.resolveServerBaseURL() else {
            throw MRCLicenseAPIError.notConfigured
        }
        var request = URLRequest(url: base.appendingPathComponent("api/public/v1/patch/options"))
        request.httpMethod = "GET"
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.timeoutInterval = MRCLicenseConfiguration.requestTimeout
        var components = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)!
        components.queryItems = [
            URLQueryItem(name: "category", value: category),
            URLQueryItem(name: "product", value: MRCLicenseConfiguration.productIdentifier)
        ]
        request.url = components.url
        let (data, response) = try await MRCNetworking.session.data(for: request)
        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw MRCLicenseAPIError.invalidResponse
        }
        struct Payload: Decodable { let options: [MRCRemoteFeature] }
        let payload = try JSONDecoder().decode(Payload.self, from: data)
        return payload.options
    }
}

enum MRCNetworking {
    /// Same ephemeral, cache-free session used for license calls.
    static let session: URLSession = {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.requestCachePolicy = .reloadIgnoringLocalCacheData
        configuration.timeoutIntervalForRequest = MRCLicenseConfiguration.requestTimeout
        configuration.waitsForConnectivity = false
        return URLSession(configuration: configuration)
    }()
}

extension GameOption {
    /// Dashboard game categories: `free_fire_india` / `pubg_mobile`.
    var dashboardCategory: String {
        self == .max ? "pubg_mobile" : "free_fire_india"
    }

    var panelTitle: String {
        self == .max ? "FF Max" : "FF Normal"
    }
}
