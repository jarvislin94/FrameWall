import AVFoundation
import AppKit
import CoreImage

/// Extracts frames from video at regular intervals using AVFoundation
final class FrameExtractor {

    struct ExtractedFrame {
        let image: NSImage
        let timestamp: Double  // seconds
        let cgImage: CGImage?
    }

    /// Extract frames from a video file at regular intervals
    /// - Parameters:
    ///   - videoPath: Local path to the video file
    ///   - interval: Time in seconds between frames (e.g. 2.0 = one frame per 2 seconds)
    ///   - onProgress: Callback with (currentFrame, totalEstimate)
    /// - Returns: Array of extracted frames
    func extractFrames(
        from videoPath: String,
        interval: Double = 2.0,
        onProgress: ((Int, Int) -> Void)? = nil
    ) async throws -> [ExtractedFrame] {

        let url = URL(fileURLWithPath: videoPath)
        let asset = AVURLAsset(url: url)

        // Load duration
        let durationSeconds = try await loadDuration(asset)
        let totalFrames = max(1, Int(durationSeconds / interval))

        // Get video track
        let tracks = try await asset.loadTracks(withMediaType: .video)
        guard let videoTrack = tracks.first else {
            throw FrameExtractionError.noVideoTrack
        }

        // Setup reader
        let reader = try AVAssetReader(asset: asset)
        let outputSettings: [String: Any] = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
        ]
        let readerOutput = AVAssetReaderTrackOutput(
            track: videoTrack,
            outputSettings: outputSettings
        )
        readerOutput.alwaysCopiesSampleData = false
        reader.add(readerOutput)
        reader.startReading()

        // Calculate natural video frame rate for stepping
        let nominalFrameRate = try await videoTrack.load(.nominalFrameRate)
        let stepSize = max(1, Int(nominalFrameRate * Float(interval)))

        var frames: [ExtractedFrame] = []
        var frameCount = 0
        var sampleIndex = 0

        while let sampleBuffer = readerOutput.copyNextSampleBuffer() {
            sampleIndex += 1

            // Only grab every Nth sample to approximate the target interval
            guard sampleIndex % stepSize == 0 else { continue }

            let time = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)
            let timestamp = CMTimeGetSeconds(time)

            if let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) {
                let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
                let context = CIContext()
                if let cgImage = context.createCGImage(ciImage, from: ciImage.extent) {
                    let nsImage = NSImage(cgImage: cgImage, size: NSSize(width: cgImage.width, height: cgImage.height))
                    frames.append(ExtractedFrame(image: nsImage, timestamp: timestamp, cgImage: cgImage))
                }
            }

            frameCount += 1
            onProgress?(frameCount, totalFrames)

            // Release memory periodically
            if frameCount % 50 == 0 {
                autoreleasepool { }
            }
        }

        reader.cancelReading()
        return frames
    }

    private func loadDuration(_ asset: AVURLAsset) async throws -> Double {
        let cmTime = try await asset.load(.duration)
        return CMTimeGetSeconds(cmTime)
    }
}

enum FrameExtractionError: Error, LocalizedError {
    case noVideoTrack
    case readerInitFailed

    var errorDescription: String? {
        switch self {
        case .noVideoTrack: return "视频文件中没有视频轨道"
        case .readerInitFailed: return "无法初始化视频读取器"
        }
    }
}
