import Foundation
import SwiftUI

@MainActor
final class SettingsViewModel: ObservableObject {

    @Published var wallpaperCount: Int
    @Published var bilibiliVideoCount: Int
    @Published var frameInterval: Double
    @Published var tmdbAPIKey: String

    init() {
        let settings = AppSettings()
        wallpaperCount = settings.wallpaperCount
        bilibiliVideoCount = settings.bilibiliVideoCount
        frameInterval = settings.frameInterval
        tmdbAPIKey = UserDefaults.standard.string(forKey: "tmdb_api_key") ?? ""
    }

    func save() {
        UserDefaults.standard.set(wallpaperCount, forKey: "wallpaper_count")
        UserDefaults.standard.set(bilibiliVideoCount, forKey: "bilibili_video_count")
        UserDefaults.standard.set(frameInterval, forKey: "frame_interval")
        UserDefaults.standard.set(tmdbAPIKey, forKey: "tmdb_api_key")
    }

    func currentSettings() -> AppSettings {
        var s = AppSettings()
        s.wallpaperCount = wallpaperCount
        s.bilibiliVideoCount = bilibiliVideoCount
        s.frameInterval = frameInterval
        return s
    }
}
