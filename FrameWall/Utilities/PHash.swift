import Foundation
import CoreImage
import AppKit

/// Perceptual hash (pHash) implementation for image deduplication.
/// Uses DCT (Discrete Cosine Transform) on a downscaled grayscale image.
enum PHash {

    /// Compute pHash as a hex string
    static func hash(image: NSImage, hashSize: Int = 32) -> String {
        guard let cgImage = image.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return ""
        }

        // Downscale to hashSize x hashSize grayscale
        let grayscale = convertToGrayscale(cgImage, size: hashSize)
        let dctResult = dct2D(grayscale, n: hashSize)

        // Use top-left 8x8 low-frequency components
        let lowFreq = extractLowFreq(dctResult, n: hashSize, lowN: 8)
        let median = computeMedian(lowFreq)

        // Build hash bit string
        var bits: UInt64 = 0
        for (i, val) in lowFreq.enumerated() where i < 64 {
            if val > median {
                bits |= (1 << i)
            }
        }

        return String(bits, radix: 16, uppercase: false)
    }

    /// Hamming distance between two hex hashes
    static func hammingDistance(_ a: String, _ b: String) -> Int {
        guard let va = UInt64(a, radix: 16), let vb = UInt64(b, radix: 16) else {
            return Int.max
        }
        return (va ^ vb).nonzeroBitCount
    }

    /// Returns true if two hashes are similar (distance < threshold)
    static func isSimilar(_ a: String, _ b: String, threshold: Int = 5) -> Bool {
        hammingDistance(a, b) < threshold
    }

    // MARK: - Private

    private static func convertToGrayscale(_ image: CGImage, size: Int) -> [Double] {
        let cs = CGColorSpaceCreateDeviceGray()
        var pixels = [UInt8](repeating: 0, count: size * size)

        guard let context = CGContext(
            data: &pixels,
            width: size,
            height: size,
            bitsPerComponent: 8,
            bytesPerRow: size,
            space: cs,
            bitmapInfo: CGImageAlphaInfo.none.rawValue
        ) else {
            return []
        }

        context.interpolationQuality = .high
        context.draw(image, in: CGRect(x: 0, y: 0, width: size, height: size))

        return pixels.map { Double($0) }
    }

    private static func dct2D(_ input: [Double], n: Int) -> [[Double]] {
        // Build 2D matrix
        var matrix = [[Double]](repeating: [Double](repeating: 0, count: n), count: n)
        for i in 0..<n {
            for j in 0..<n {
                matrix[i][j] = input[i * n + j]
            }
        }

        // Apply 1D DCT to rows then columns
        var result = matrix
        for i in 0..<n {
            result[i] = dct1D(result[i])
        }
        for j in 0..<n {
            let col = (0..<n).map { result[$0][j] }
            let dctCol = dct1D(col)
            for i in 0..<n {
                result[i][j] = dctCol[i]
            }
        }

        return result
    }

    private static func dct1D(_ input: [Double]) -> [Double] {
        let n = input.count
        var output = [Double](repeating: 0, count: n)

        for k in 0..<n {
            var sum = 0.0
            for i in 0..<n {
                sum += input[i] * cos(.pi * Double(k) * (Double(i) + 0.5) / Double(n))
            }
            let scale = k == 0 ? sqrt(1.0 / Double(n)) : sqrt(2.0 / Double(n))
            output[k] = scale * sum
        }

        return output
    }

    private static func extractLowFreq(_ dct: [[Double]], n: Int, lowN: Int) -> [Double] {
        var result: [Double] = []
        for i in 0..<min(lowN, n) {
            for j in 0..<min(lowN, n) {
                result.append(dct[i][j])
            }
        }
        return result
    }

    private static func computeMedian(_ values: [Double]) -> Double {
        let sorted = values.sorted()
        let count = sorted.count
        if count == 0 { return 0 }
        return count % 2 == 0
            ? (sorted[count / 2 - 1] + sorted[count / 2]) / 2.0
            : sorted[count / 2]
    }
}
