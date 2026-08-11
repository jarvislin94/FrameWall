import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins
import vImage

/// Image processing utilities for wallpaper preparation and quality analysis
enum ImageUtils {

    // MARK: - Wallpaper Fitting

    /// Crop/scale an image to fit the target screen dimensions
    static func fitToScreen(_ image: NSImage, width: Int, height: Int) -> NSImage {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return image
        }

        let imageW = CGFloat(cgImage.width)
        let imageH = CGFloat(cgImage.height)
        let targetW = CGFloat(width)
        let targetH = CGFloat(height)

        let imageRatio = imageW / imageH
        let targetRatio = targetW / targetH

        var cropRect: CGRect

        if imageRatio > targetRatio {
            // Image is wider — crop sides
            let newWidth = imageH * targetRatio
            let xOffset = (imageW - newWidth) / 2
            cropRect = CGRect(x: xOffset, y: 0, width: newWidth, height: imageH)
        } else {
            // Image is taller — crop top/bottom
            let newHeight = imageW / targetRatio
            let yOffset = (imageH - newHeight) / 2
            cropRect = CGRect(x: 0, y: yOffset, width: imageW, height: newHeight)
        }

        guard let cropped = cgImage.cropping(to: cropRect) else { return image }

        // Scale to target size
        let scaled = NSImage(cgImage: cropped, size: NSSize(width: targetW, height: targetH))
        return scaled
    }

    // MARK: - Black Bar Detection

    /// Detects black bars on any edge of the image.
    /// Returns the crop rect to remove black bars, or nil if none found.
    static func detectBlackBars(_ cgImage: CGImage, threshold: UInt8 = 10) -> CGRect? {
        let width = cgImage.width
        let height = cgImage.height

        guard let pixelData = pixelData(from: cgImage) else { return nil }

        let bytesPerPixel = 4
        let bytesPerRow = cgImage.bytesPerRow

        // Detect top black bar
        var topInset = 0
        for y in 0..<height/4 {
            if isRowBlack(pixelData, width: width, height: height, row: y, bytesPerRow: bytesPerRow, threshold: threshold) {
                topInset = y + 1
            } else {
                break
            }
        }

        // Detect bottom black bar
        var bottomInset = height - 1
        for y in stride(from: height - 1, to: height * 3 / 4, by: -1) {
            if isRowBlack(pixelData, width: width, height: height, row: y, bytesPerRow: bytesPerRow, threshold: threshold) {
                bottomInset = y - 1
            } else {
                break
            }
        }

        // Detect left black bar
        var leftInset = 0
        for x in 0..<width/4 {
            if isColumnBlack(pixelData, width: width, col: x, bytesPerRow: bytesPerRow, threshold: threshold) {
                leftInset = x + 1
            } else {
                break
            }
        }

        // Detect right black bar
        var rightInset = width - 1
        for x in stride(from: width - 1, to: width * 3 / 4, by: -1) {
            if isColumnBlack(pixelData, width: width, col: x, bytesPerRow: bytesPerRow, threshold: threshold) {
                rightInset = x - 1
            } else {
                break
            }
        }

        // If black bars take up > 5% of any dimension, return crop rect
        let blackArea = (topInset * width) + ((height - bottomInset - 1) * width) +
                        (leftInset * height) + ((width - rightInset - 1) * height)
        let totalArea = width * height

        guard blackArea > totalArea / 20 else { return nil }  // > 5%

        return CGRect(
            x: leftInset,
            y: topInset,
            width: max(1, rightInset - leftInset + 1),
            height: max(1, bottomInset - topInset + 1)
        )
    }

    // MARK: - Subtitle Detection

    /// Detects if there's subtitle text in the bottom 15% of the image.
    /// Uses brightness variance — text creates high variance in that region.
    static func hasSubtitle(in cgImage: CGImage) -> Bool {
        let width = cgImage.width
        let height = cgImage.height
        let subtitleRegionHeight = height / 7  // ~14% bottom

        guard let pixelData = pixelData(from: cgImage) else { return false }

        let bytesPerRow = cgImage.bytesPerRow
        var brightnessValues: [Double] = []

        for y in (height - subtitleRegionHeight)..<height {
            for x in 0..<width {
                let pixelOffset = y * bytesPerRow + x * 4
                guard pixelOffset + 2 < pixelData.count else { continue }
                let r = Double(pixelData[pixelOffset])
                let g = Double(pixelData[pixelOffset + 1])
                let b = Double(pixelData[pixelOffset + 2])
                let brightness = (r + g + b) / 3
                brightnessValues.append(brightness)
            }
        }

        guard !brightnessValues.isEmpty else { return false }
        let mean = brightnessValues.reduce(0, +) / Double(brightnessValues.count)
        let variance = brightnessValues.map { pow($0 - mean, 2) }.reduce(0, +) / Double(brightnessValues.count)

        // High variance in subtitle region suggests text presence
        // Tunable threshold: higher = more sensitive
        return variance > 800
    }

    // MARK: - Helpers

    private static func pixelData(from cgImage: CGImage) -> [UInt8]? {
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel
        var pixelData = [UInt8](repeating: 0, count: height * bytesPerRow)

        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return nil
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return pixelData
    }

    private static func isRowBlack(_ data: [UInt8], width: Int, height: Int, row: Int, bytesPerRow: Int, threshold: UInt8) -> Bool {
        var darkPixels = 0
        for x in 0..<width {
            let offset = row * bytesPerRow + x * 4
            guard offset + 2 < data.count else { continue }
            let r = data[offset]
            let g = data[offset + 1]
            let b = data[offset + 2]
            if r < threshold && g < threshold && b < threshold {
                darkPixels += 1
            }
        }
        return darkPixels > width / 2  // > 50% dark pixels
    }

    private static func isColumnBlack(_ data: [UInt8], width: Int, col: Int, bytesPerRow: Int, threshold: UInt8) -> Bool {
        var darkPixels = 0
        for y in 0..<(data.count / bytesPerRow) {
            let offset = y * bytesPerRow + col * 4
            guard offset + 2 < data.count else { continue }
            let r = data[offset]
            let g = data[offset + 1]
            let b = data[offset + 2]
            if r < threshold && g < threshold && b < threshold {
                darkPixels += 1
            }
        }
        return darkPixels > (data.count / bytesPerRow) / 2
    }

    /// Save NSImage to a file path as JPEG
    static func saveImage(_ image: NSImage, to path: String, quality: Double = 0.95) {
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let data = rep.representation(using: .jpeg, properties: [.compressionFactor: quality]) else {
            return
        }
        try? data.write(to: URL(fileURLWithPath: path))
    }

    /// Save NSImage as PNG
    static func savePNG(_ image: NSImage, to path: String) {
        guard let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let data = rep.representation(using: .png, properties: [:]) else {
            return
        }
        try? data.write(to: URL(fileURLWithPath: path))
    }
}
