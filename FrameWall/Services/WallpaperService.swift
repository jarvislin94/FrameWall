import AppKit
import CoreImage

/// Manages macOS desktop wallpaper operations
final class WallpaperService {
    static let shared = WallpaperService()

    private init() {}

    // MARK: - Set Single Wallpaper

    /// Set a single image as the desktop wallpaper
    func setWallpaper(imagePath: String) throws {
        let url = URL(fileURLWithPath: imagePath)
        guard FileManager.default.fileExists(atPath: imagePath) else {
            throw WallpaperError.fileNotFound(path: imagePath)
        }

        // Try NSWorkspace first (most reliable)
        do {
            try NSWorkspace.shared.setDesktopImageURL(url, options: [:])
        } catch {
            // Fallback: AppleScript
            try setWallpaperViaAppleScript(url: url)
        }
    }

    /// Set wallpaper with auto-crop to fit screen
    func setWallpaperWithFit(image: NSImage, originalPath: String? = nil) throws -> String {
        let screen = ScreenDetector.currentScreen()
        let fitted = ImageUtils.fitToScreen(image, width: screen.width, height: screen.height)

        // Save fitted image to temp
        let tempDir = NSTemporaryDirectory()
        let fileName = "wallpaper_\(Int(Date().timeIntervalSince1970)).jpg"
        let fittedPath = "\(tempDir)\(fileName)"
        ImageUtils.saveImage(fitted, to: fittedPath, quality: 0.95)

        try setWallpaper(imagePath: fittedPath)
        return fittedPath
    }

    // MARK: - Wallpaper Folder Management

    /// The FrameWall wallpaper folder path for system rotation
    var frameWallFolder: String {
        let picturesDir = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Pictures/FrameWall")
            .path
        return picturesDir
    }

    /// Ensure the FrameWall folder exists
    func ensureFrameWallFolder() throws {
        try FileManager.default.createDirectory(
            atPath: frameWallFolder,
            withIntermediateDirectories: true
        )
    }

    /// Write a set of wallpapers to the FrameWall folder (replacing existing content)
    func writeWallpapersToFolder(_ imagePaths: [String]) throws {
        try ensureFrameWallFolder()

        // Clear existing content
        let contents = try FileManager.default.contentsOfDirectory(atPath: frameWallFolder)
        for item in contents {
            let itemPath = "\(frameWallFolder)/\(item)"
            try FileManager.default.removeItem(atPath: itemPath)
        }

        // Copy new wallpapers
        for (index, path) in imagePaths.enumerated() {
            let ext = (path as NSString).pathExtension
            let destPath = "\(frameWallFolder)/wallpaper_\(String(format: "%03d", index)).\(ext)"
            try FileManager.default.copyItem(atPath: path, toPath: destPath)
        }
    }

    // MARK: - System Settings Deep Link

    /// Open System Settings > Wallpaper page
    func openSystemWallpaperSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.Wallpaper-Settings.extension")!
        NSWorkspace.shared.open(url)
    }

    /// Check if the FrameWall folder is likely configured as system wallpaper source
    /// (Heuristic: check if any wallpaper plist references our folder)
    func isFolderRotationConfigured() -> Bool {
        // Check macOS desktop preferences for our folder
        let desktopPrefs = UserDefaults.standard
        // This is a heuristic — actual detection requires reading ByHost plist
        // For MVP, we track this in app state after first setup
        return desktopPrefs.bool(forKey: "framewall_rotation_configured")
    }

    /// Mark that the user has configured folder rotation
    func markRotationConfigured() {
        UserDefaults.standard.set(true, forKey: "framewall_rotation_configured")
    }

    // MARK: - Private

    private func setWallpaperViaAppleScript(url: URL) throws {
        let script = """
        tell application "System Events"
            set picture of every desktop to POSIX file "\(url.path)"
        end tell
        """

        var error: NSDictionary?
        _ = NSAppleScript(source: script)?.executeAndReturnError(&error)

        if error != nil {
            throw WallpaperError.setFailed
        }
    }
}

enum WallpaperError: Error, LocalizedError {
    case fileNotFound(path: String)
    case setFailed

    var errorDescription: String? {
        switch self {
        case .fileNotFound(let path):
            return "壁纸文件未找到: \(path)"
        case .setFailed:
            return "设置壁纸失败，请检查系统权限"
        }
    }
}
