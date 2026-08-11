import Foundation

/// User-configurable settings persisted in UserDefaults
struct AppSettings {
    var wallpaperCount: Int = 20       // 10 / 20 / 50
    var bilibiliVideoCount: Int = 15    // 10 / 15 / 20
    var frameInterval: Double = 2.0     // 1s / 2s / 3s

    private let defaults = UserDefaults.standard

    init() {
        wallpaperCount = defaults.object(forKey: "wallpaper_count") as? Int ?? 20
        bilibiliVideoCount = defaults.object(forKey: "bilibili_video_count") as? Int ?? 15
        frameInterval = defaults.object(forKey: "frame_interval") as? Double ?? 2.0
    }

    func save() {
        defaults.set(wallpaperCount, forKey: "wallpaper_count")
        defaults.set(bilibiliVideoCount, forKey: "bilibili_video_count")
        defaults.set(frameInterval, forKey: "frame_interval")
    }
}
