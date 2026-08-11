import SwiftUI
import SwiftData

@main
struct FrameWallApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
                .frame(minWidth: 900, minHeight: 600)
        }
        .modelContainer(for: [
            Wallpaper.self,
            WallpaperGroup.self,
            CollectionItem.self,
            SearchHistory.self,
        ])
        .windowStyle(.hiddenTitleBar)
    }
}

/// Global app state shared across views
final class AppState: ObservableObject {
    @Published var selectedTab: AppTab = .movie
    @Published var settings = AppSettings()
    @Published var wallpaperGenerator: WallpaperGenerator?
    @Published var currentGallery: GallerySession?
    @Published var recentSearches: [SearchHistory] = []

    var tmdbAPIKey: String {
        // Load from UserDefaults or env; user sets via Settings
        UserDefaults.standard.string(forKey: "tmdb_api_key") ?? ""
    }

    func setTMDBKey(_ key: String) {
        UserDefaults.standard.set(key, forKey: "tmdb_api_key")
    }
}

enum AppTab: String, CaseIterable {
    case movie = "电影"
    case bilibili = "B站UP主"
    case groups = "壁纸组"
    case collection = "收藏夹"

    var icon: String {
        switch self {
        case .movie: return "film"
        case .bilibili: return "play.rectangle.on.rectangle"
        case .groups: return "rectangle.stack"
        case .collection: return "heart"
        }
    }
}
