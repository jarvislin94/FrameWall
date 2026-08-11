import Foundation

/// Manages wallpaper group rotation via macOS native folder rotation
final class RotationService {
    static let shared = RotationService()

    private init() {}

    // MARK: - Activate Group Rotation

    /// Activate rotation for a wallpaper group
    /// Writes all wallpapers to ~/Pictures/FrameWall/ and guides user through system setup
    struct ActivationResult {
        let folderWritten: Bool
        let needsSystemSetup: Bool  // First-time setup required
    }

    func activateGroup(wallpaperPaths: [String]) async throws -> ActivationResult {
        // 1. Write wallpapers to folder
        try WallpaperService.shared.writeWallpapersToFolder(wallpaperPaths)

        // 2. Check if system rotation is configured
        let configured = WallpaperService.shared.isFolderRotationConfigured()

        if !configured {
            // First time: open system settings and guide user
            WallpaperService.shared.openSystemWallpaperSettings()
            return ActivationResult(folderWritten: true, needsSystemSetup: true)
        }

        // Already configured: macOS picks up new content automatically
        return ActivationResult(folderWritten: true, needsSystemSetup: false)
    }

    // MARK: - Pause Rotation

    /// Pause rotation by setting a single static wallpaper (overrides folder rotation)
    func pauseRotation(currentWallpaperPath: String) throws {
        try WallpaperService.shared.setWallpaper(imagePath: currentWallpaperPath)
    }

    // MARK: - Switch Group

    /// Switch to a different active group (replace folder content)
    func switchGroup(wallpaperPaths: [String]) async throws {
        try WallpaperService.shared.writeWallpapersToFolder(wallpaperPaths)
        // macOS automatically picks up the change and continues rotating
    }

    // MARK: - Immediate Switch

    /// Pick next wallpaper and set immediately (bypasses system timer)
    func immediateSwitch(wallpaperPaths: [String], currentIndex: Int, random: Bool = false) throws -> Int {
        guard !wallpaperPaths.isEmpty else { return 0 }

        let nextIndex: Int
        if random {
            var candidate = Int.random(in: 0..<wallpaperPaths.count)
            if candidate == currentIndex && wallpaperPaths.count > 1 {
                candidate = (candidate + 1) % wallpaperPaths.count
            }
            nextIndex = candidate
        } else {
            nextIndex = (currentIndex + 1) % wallpaperPaths.count
        }

        try WallpaperService.shared.setWallpaper(imagePath: wallpaperPaths[nextIndex])
        return nextIndex
    }

    // MARK: - User Setup Detection

    /// Called when user returns from system settings — check if they configured the folder
    func checkUserSetup() -> Bool {
        // In MVP, we trust the user — once they come back, mark as configured
        // A more robust check would read the ByHost plist
        let wasConfigured = WallpaperService.shared.isFolderRotationConfigured()
        if !wasConfigured {
            WallpaperService.shared.markRotationConfigured()
        }
        return true
    }
}
