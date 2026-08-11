import AppKit
import CoreImage
import CoreImage.CIFilterBuiltins
import vImage
import Accelerate

/// AI quality scoring engine — evaluates extracted frames using heuristic metrics
/// Implements: Laplacian variance (clarity), brightness, color richness, contrast, composition
final class QualityScorer {

    struct FrameScore {
        let clarity: Double       // Laplacian variance
        let brightness: Double    // Mean pixel brightness
        let colorRichness: Double  // Color histogram variance
        let contrast: Double       // Pixel std
        let composition: Double    // Rule-of-thirds balance
        let composite: Double      // Weighted total (0-100)
        var passed: Bool           // Passes all thresholds
    }

    // Scoring weights (must sum to 1.0)
    private let clarityWeight = 0.30
    private let brightnessWeight = 0.15
    private let colorWeight = 0.20
    private let contrastWeight = 0.15
    private let compositionWeight = 0.20

    // Thresholds for filtering
    private let clarityThreshold: Double = 100     // < 100 = motion blur
    private let brightnessMin: Double = 40          // < 40 = too dark
    private let brightnessMax: Double = 220         // > 220 = too bright
    private let colorThreshold: Double = 30         // < 30 = color monotony
    private let contrastThreshold: Double = 20      // < 20 = flat image

    /// Score a single frame
    func score(_ image: NSImage) -> FrameScore {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return FrameScore(clarity: 0, brightness: 0, colorRichness: 0, contrast: 0, composition: 0, composite: 0, passed: false)
        }

        let clarity = laplacianVariance(cgImage)
        let brightness = meanBrightness(cgImage)
        let colorRichness = colorVariance(cgImage)
        let contrast = pixelStdDev(cgImage)
        let composition = ruleOfThirdsScore(cgImage)

        // Check thresholds
        let passed = clarity >= clarityThreshold &&
                     brightness >= brightnessMin &&
                     brightness <= brightnessMax &&
                     colorRichness >= colorThreshold &&
                     contrast >= contrastThreshold

        // Normalize each metric to 0-1 range and apply weights
        let clarityN = normalize(clarity, min: clarityThreshold, max: 2000)
        let brightnessN = 1.0 - abs(brightness - 128.0) / 128.0  // Best at 128
        let colorN = normalize(colorRichness, min: colorThreshold, max: 5000)
        let contrastN = normalize(contrast, min: contrastThreshold, max: 80)
        let compositionN = composition / 100.0  // Already 0-100

        let composite = (clarityN * clarityWeight +
                         brightnessN * brightnessWeight +
                         colorN * colorWeight +
                         contrastN * contrastWeight +
                         compositionN * compositionWeight) * 100

        return FrameScore(
            clarity: clarity,
            brightness: brightness,
            colorRichness: colorRichness,
            contrast: contrast,
            composition: composition,
            composite: composite,
            passed: passed
        )
    }

    // MARK: - Laplacian Variance (Clarity / Sharpness)

    /// Laplacian convolution variance — high = sharp, low = blurry
    private func laplacianVariance(_ image: CGImage) -> Double {
        guard let grayData = grayscalePixels(image, maxSize: 512) else { return 0 }

        let width = grayData.width
        let height = grayData.height
        let pixels = grayData.pixels

        // Laplacian kernel: [0,1,0; 1,-4,1; 0,1,0]
        var laplacianValues: [Double] = []
        laplacianValues.reserveCapacity(width * height)

        for y in 1..<(height - 1) {
            for x in 1..<(width - 1) {
                let center = pixels[y * width + x]
                let top = pixels[(y - 1) * width + x]
                let bottom = pixels[(y + 1) * width + x]
                let left = pixels[y * width + (x - 1)]
                let right = pixels[y * width + (x + 1)]

                let lap = Double(top) + Double(bottom) + Double(left) + Double(right) - 4.0 * Double(center)
                laplacianValues.append(lap)
            }
        }

        guard !laplacianValues.isEmpty else { return 0 }
        let mean = laplacianValues.reduce(0, +) / Double(laplacianValues.count)
        let variance = laplacianValues.map { pow($0 - mean, 2) }.reduce(0, +) / Double(laplacianValues.count)

        return variance
    }

    // MARK: - Brightness

    private func meanBrightness(_ image: CGImage) -> Double {
        guard let grayData = grayscalePixels(image, maxSize: 256) else { return 128 }
        let mean = grayData.pixels.reduce(0, +) / Double(grayData.pixels.count)
        return mean
    }

    // MARK: - Color Richness

    private func colorVariance(_ image: CGImage) -> Double {
        guard let rgbData = rgbPixels(image, maxSize: 256) else { return 0 }

        // Build color histogram (quantized to 8 bins per channel)
        var histogram = [Int](repeating: 0, count: 512)  // 8*8*8
        for i in 0..<rgbData.count where i % 4 == 0 {
            let r = rgbData[i] / 32
            let g = rgbData[i + 1] / 32
            let b = rgbData[i + 2] / 32
            let bin = Int(r) * 64 + Int(g) * 8 + Int(b)
            if bin >= 0 && bin < 512 {
                histogram[bin] += 1
            }
        }

        // Variance of histogram = color richness
        let total = histogram.reduce(0, +)
        guard total > 0 else { return 0 }
        let mean = Double(total) / 512.0
        let variance = histogram.map { pow(Double($0) - mean, 2) }.reduce(0, +) / 512.0

        return variance
    }

    // MARK: - Contrast (Pixel Standard Deviation)

    private func pixelStdDev(_ image: CGImage) -> Double {
        guard let grayData = grayscalePixels(image, maxSize: 256) else { return 0 }
        let pixels = grayData.pixels
        guard !pixels.isEmpty else { return 0 }

        let mean = pixels.reduce(0, +) / Double(pixels.count)
        let variance = pixels.map { pow($0 - mean, 2) }.reduce(0, +) / Double(pixels.count)
        return sqrt(variance)
    }

    // MARK: - Composition (Rule of Thirds)

    /// Evaluates brightness balance across the 9 rule-of-thirds zones
    private func ruleOfThirdsScore(_ image: CGImage) -> Double {
        guard let grayData = grayscalePixels(image, maxSize: 90) else { return 50 }

        let w = grayData.width
        let h = grayData.height
        let pixels = grayData.pixels

        let thirdW = w / 3
        let thirdH = h / 3

        // Compute mean brightness for each of 9 zones
        var zones = [[Double]](repeating: [Double](repeating: 0, count: 3), count: 3)
        var counts = [[Int]](repeating: [Int](repeating: 0, count: 3), count: 3)

        for y in 0..<h {
            for x in 0..<w {
                let zy = min(2, y / thirdH)
                let zx = min(2, x / thirdW)
                zones[zy][zx] += pixels[y * w + x]
                counts[zy][zx] += 1
            }
        }

        for i in 0..<3 {
            for j in 0..<3 {
                if counts[i][j] > 0 {
                    zones[i][j] /= Double(counts[i][j])
                }
            }
        }

        // Good composition = balanced but not perfectly uniform (some contrast between zones)
        let allMeans = zones.flatMap { $0 }
        let mean = allMeans.reduce(0, +) / Double(allMeans.count)
        let variance = allMeans.map { pow($0 - mean, 2) }.reduce(0, +) / Double(allMeans.count)

        // Score: moderate variance is good (not too uniform, not too chaotic)
        let score = 100.0 - min(100.0, variance / 50.0)
        return score
    }

    // MARK: - Helpers

    private struct PixelData {
        let pixels: [Double]
        let width: Int
        let height: Int
    }

    private func grayscalePixels(_ image: CGImage, maxSize: Int) -> PixelData? {
        let originalW = image.width
        let originalH = image.height

        let scale = min(1.0, Double(maxSize) / Double(max(originalW, originalH)))
        let w = max(1, Int(Double(originalW) * scale))
        let h = max(1, Int(Double(originalH) * scale))

        let cs = CGColorSpaceCreateDeviceGray()
        var pixels = [UInt8](repeating: 0, count: w * h)

        guard let context = CGContext(
            data: &pixels,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: w,
            space: cs,
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else { return nil }

        context.interpolationQuality = .low
        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))

        return PixelData(pixels: pixels.map { Double($0) }, width: w, height: h)
    }

    private func rgbPixels(_ image: CGImage, maxSize: Int) -> [UInt8] {
        let originalW = image.width
        let originalH = image.height

        let scale = min(1.0, Double(maxSize) / Double(max(originalW, originalH)))
        let w = max(1, Int(Double(originalW) * scale))
        let h = max(1, Int(Double(originalH) * scale))

        let bytesPerPixel = 4
        let bytesPerRow = w * bytesPerPixel
        var pixels = [UInt8](repeating: 0, count: h * bytesPerRow)

        guard let context = CGContext(
            data: &pixels,
            width: w,
            height: h,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return [] }

        context.draw(image, in: CGRect(x: 0, y: 0, width: w, height: h))
        return pixels
    }

    private func normalize(_ value: Double, min: Double, max: Double) -> Double {
        guard max > min else { return 0 }
        let clamped = Swift.max(min, Swift.min(max, value))
        return (clamped - min) / (max - min)
    }
}
