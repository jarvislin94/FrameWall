import AppKit
import CoreGraphics

/// Detects screen resolution and aspect ratio for wallpaper fitting
enum ScreenDetector {

    struct ScreenInfo {
        let width: Int
        let height: Int
        let aspectRatio: Double  // width / height
        let isRetina: Bool
    }

    static func currentScreen() -> ScreenInfo {
        guard let screen = NSScreen.main else {
            return ScreenInfo(width: 1920, height: 1080, aspectRatio: 16.0/9.0, isRetina: false)
        }

        let frame = screen.frame
        let width = Int(frame.width)
        let height = Int(frame.height)
        let ratio = Double(width) / Double(height)
        let isRetina = screen.backingScaleFactor > 1.0

        return ScreenInfo(width: width, height: height, aspectRatio: ratio, isRetina: isRetina)
    }

    /// All detected screens
    static func allScreens() -> [ScreenInfo] {
        NSScreen.screens.map { screen in
            let frame = screen.frame
            let width = Int(frame.width)
            let height = Int(frame.height)
            return ScreenInfo(
                width: width,
                height: height,
                aspectRatio: Double(width) / Double(height),
                isRetina: screen.backingScaleFactor > 1.0
            )
        }
    }
}
