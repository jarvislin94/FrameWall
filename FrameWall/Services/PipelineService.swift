import Foundation
import AppKit
import SwiftData

/// Orchestrates the full wallpaper generation pipeline:
/// Search → Download → Extract Frames → AI Score → Filter → Return Gallery
@MainActor
final class PipelineService {

    static let shared = PipelineService()

    private init() {}

    // MARK: - Progress Tracking

    enum PipelineStage: String, CaseIterable {
        case searching = "搜索中"
        case downloadingMetadata = "获取元数据"
        case downloadingVideo = "下载视频中"
        case extractingFrames = "抽帧中"
        case scoring = "AI 筛选中"
        case complete = "完成"
        case failed = "失败"
    }

    struct ProgressUpdate {
        let stage: PipelineStage
        let detail: String        // "正在下载第 3/15 个视频"
        let progress: Double      // 0.0 - 1.0
    }

    // MARK: - Movie Pipeline

    func generateMovieWallpapers(
        movie: TMDBMovie,
        settings: AppSettings,
        apiKey: String,
        onProgress: @escaping (ProgressUpdate) -> Void
    ) async throws -> [GeneratedWallpaper] {
        var wallpapers: [GeneratedWallpaper] = []
        let tempDir = createTempDirectory()

        defer { cleanupTemp(tempDir) }

        // 1. Fetch TMDB backdrops (immediate)
        onProgress(.init(stage: .downloadingMetadata, detail: "获取电影背景图", progress: 0.1))

        let backdrops = (try? await TMDBService.shared.fetchBackdrops(movieId: movie.id)) ?? []
        for backdrop in backdrops.prefix(6) {
            if let url = backdrop.url {
                if let data = try? await TMDBService.shared.downloadImage(from: url) {
                    let path = "\(tempDir)/backdrop_\(backdrops.firstIndex(of: backdrop) ?? 0).jpg"
                    try? data.write(to: URL(fileURLWithPath: path))

                    if let nsImage = NSImage(data: data) {
                        let score = QualityScorer().shared.score(nsImage)
                        wallpapers.append(GeneratedWallpaper(
                            image: nsImage,
                            filePath: path,
                            sourceType: .movie,
                            sourceName: movie.title,
                            sourceID: String(movie.id),
                            qualityScore: score
                        ))
                    }
                }
            }
        }

        onProgress(.init(stage: .searching, detail: "搜索预告片", progress: 0.2))

        // 2. Fetch trailers
        let trailers = (try? await TMDBService.shared.fetchTrailers(movieId: movie.id)) ?? []

        guard !trailers.isEmpty else {
            // No trailers — return backdrops only
            onProgress(.init(stage: .complete, detail: "仅 TMDB 背景图可用", progress: 1.0))
            return wallpapers
        }

        // 3. Download trailer video
        onProgress(.init(stage: .downloadingVideo, detail: "下载预告片: \(trailers.first?.name ?? "")", progress: 0.3))

        let trailerURL = TMDBService.shared.trailerURL(trailers[0])
        let downloadResult: DownloadResult?

        do {
            downloadResult = try await YTDLPService.shared.downloadVideo(
                url: trailerURL.absoluteString,
                outputDir: "\(tempDir)/trailer"
            )
        } catch {
            downloadResult = nil
        }

        guard let result = downloadResult else {
            // Download failed — return backdrops only
            onProgress(.init(stage: .complete, detail: "预告片下载失败，仅 TMDB 背景图可用", progress: 1.0))
            return wallpapers
        }

        // 4. Extract frames
        onProgress(.init(stage: .extractingFrames, detail: "提取视频帧", progress: 0.4))

        let frames = try await FrameExtractor().extractFrames(
            from: result.videoPath,
            interval: settings.frameInterval
        ) { current, total in
            // Progress callback is not @MainActor — use Task
        }

        onProgress(.init(stage: .scoring, detail: "AI 评分 (\(frames.count) 帧)", progress: 0.6))

        // 5. Score and filter frames
        let scoredFrames = scoreAndFilterFrames(frames: frames, maxResults: settings.wallpaperCount)

        // 6. Save top wallpapers
        for (index, frame) in scoredFrames.enumerated() {
            let path = "\(tempDir)/wallpaper_\(index).jpg"
            ImageUtils.saveImage(frame.image, to: path, quality: 0.95)

            wallpapers.append(GeneratedWallpaper(
                image: frame.image,
                filePath: path,
                sourceType: .movie,
                sourceName: movie.title,
                sourceID: String(movie.id),
                qualityScore: frame.score
            ))
        }

        // Sort by score and trim
        wallpapers.sort { $0.qualityScore.composite > $1.qualityScore.composite }
        wallpapers = Array(wallpapers.prefix(settings.wallpaperCount))

        onProgress(.init(stage: .complete, detail: "生成 \(wallpapers.count) 张壁纸", progress: 1.0))

        // Copy wallpapers to permanent storage
        let savedDir = ensureWallpaperStorageDir(source: .movie, sourceID: String(movie.id), sourceName: movie.title)
        wallpapers = persistWallpapers(wallpapers, to: savedDir, tempDir: tempDir)

        return wallpapers
    }

    // MARK: - Bilibili Pipeline

    func generateBilibiliWallpapers(
        upMaster: BilibiliUPMaster,
        settings: AppSettings,
        onProgress: @escaping (ProgressUpdate) -> Void
    ) async throws -> [GeneratedWallpaper] {
        var wallpapers: [GeneratedWallpaper] = []
        let tempDir = createTempDirectory()

        defer { cleanupTemp(tempDir) }

        // 1. Fetch video list
        onProgress(.init(stage: .downloadingMetadata, detail: "获取 UP 主视频列表", progress: 0.05))

        let videos = try await BilibiliService.shared.fetchVideos(
            uid: upMaster.mid,
            count: settings.bilibiliVideoCount
        )

        guard !videos.isEmpty else {
            onProgress(.init(stage: .failed, detail: "未找到视频", progress: 0))
            return []
        }

        let videoCount = min(videos.count, settings.bilibiliVideoCount)

        // 2. Download and process each video
        for (index, video) in videos.prefix(videoCount).enumerated() {
            let baseProgress = Double(index) / Double(videoCount)
            let stepProgress = 1.0 / Double(videoCount)

            onProgress(.init(
                stage: .downloadingVideo,
                detail: "下载第 \(index + 1)/\(videoCount) 个视频: \(video.title)",
                progress: baseProgress + stepProgress * 0.4
            ))

            // Download
            let videoTempDir = "\(tempDir)/video_\(index)"
            let downloadResult: DownloadResult?

            do {
                downloadResult = try await YTDLPService.shared.downloadBilibili(
                    url: video.url,
                    outputDir: videoTempDir
                )
            } catch {
                // Skip failed video
                continue
            }

            guard let result = downloadResult else { continue }

            // Extract frames
            onProgress(.init(
                stage: .extractingFrames,
                detail: "抽帧: \(video.title)",
                progress: baseProgress + stepProgress * 0.6
            ))

            let frames: [FrameExtractor.ExtractedFrame]
            do {
                frames = try await FrameExtractor().extractFrames(
                    from: result.videoPath,
                    interval: settings.frameInterval
                )
            } catch {
                continue
            }

            // Score frames
            onProgress(.init(
                stage: .scoring,
                detail: "AI 评分: \(video.title)",
                progress: baseProgress + stepProgress * 0.8
            ))

            let scoredFrames = scoreAndFilterFrames(frames: frames, maxResults: settings.wallpaperCount / videoCount + 5)

            for (fIndex, frame) in scoredFrames.enumerated() {
                let path = "\(tempDir)/wp_\(index)_\(fIndex).jpg"
                ImageUtils.saveImage(frame.image, to: path, quality: 0.95)

                wallpapers.append(GeneratedWallpaper(
                    image: frame.image,
                    filePath: path,
                    sourceType: .bilibili,
                    sourceName: upMaster.uname,
                    sourceID: String(upMaster.mid),
                    qualityScore: frame.score
                ))
            }

            // Clean up downloaded video file
            try? FileManager.default.removeItem(atPath: result.videoPath)
            try? FileManager.default.removeItem(atPath: videoTempDir)
        }

        // Sort by score and trim to wallpaper count
        wallpapers.sort { $0.qualityScore.composite > $1.qualityScore.composite }
        wallpapers = Array(wallpapers.prefix(settings.wallpaperCount))

        onProgress(.init(stage: .complete, detail: "生成 \(wallpapers.count) 张壁纸", progress: 1.0))

        // Persist to permanent storage
        let savedDir = ensureWallpaperStorageDir(source: .bilibili, sourceID: String(upMaster.mid), sourceName: upMaster.uname)
        wallpapers = persistWallpapers(wallpapers, to: savedDir, tempDir: tempDir)

        return wallpapers
    }

    // MARK: - Private Helpers

    private func scoreAndFilterFrames(
        frames: [FrameExtractor.ExtractedFrame],
        maxResults: Int
    ) -> [(image: NSImage, score: QualityScorer.FrameScore, path: String)] {
        let scorer = QualityScorer()
        var scored: [(image: NSImage, score: QualityScorer.FrameScore, path: String)] = []
        var pHashes: [String] = []

        for frame in frames {
            let score = scorer.score(frame.image)

            // Skip failed frames
            guard score.passed else { continue }

            // Check for black bars — crop if needed
            var processedImage = frame.image
            if let cgImage = frame.cgImage,
               let cropRect = ImageUtils.detectBlackBars(cgImage) {
                if let cropped = cgImage.cropping(to: cropRect) {
                    processedImage = NSImage(cgImage: cropped, size: NSSize(width: cropped.width, height: cropped.height))
                }
            }

            // Check for subtitles — skip if detected
            if let cgImage = processedImage.cgImage(forProposedRect: nil, context: nil, hints: nil),
               ImageUtils.hasSubtitle(in: cgImage) {
                continue
            }

            // Check for duplicates via pHash
            let hash = PHash.hash(image: processedImage)
            var isDuplicate = false
            for existingHash in pHashes {
                if PHash.isSimilar(hash, existingHash, threshold: 5) {
                    isDuplicate = true
                    break
                }
            }

            if isDuplicate { continue }
            pHashes.append(hash)

            scored.append((processedImage, score, ""))
        }

        // Sort by composite score and take top N
        scored.sort { $0.score.composite > $1.score.composite }
        return Array(scored.prefix(maxResults))
    }

    private func createTempDirectory() -> String {
        let tempDir = NSTemporaryDirectory() + "FrameWall_\(UUID().uuidString)/"
        try? FileManager.default.createDirectory(atPath: tempDir, withIntermediateDirectories: true)
        return tempDir
    }

    private func cleanupTemp(_ path: String) {
        try? FileManager.default.removeItem(atPath: path)
    }

    // MARK: - Storage

    private func ensureWallpaperStorageDir(source: SourceType, sourceID: String, sourceName: String) -> String {
        let appSupport = FileManager.default.homeDirectoryForCurrentUser
            .appendingPathComponent("Library/Application Support/FrameWall/Wallpapers")
        let safeName = sourceName.replacingOccurrences(of: "/", with: "_")
        let dir = appSupport.appendingPathComponent("\(source.rawValue)_\(sourceID)_\(safeName)")
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir.path
    }

    private func persistWallpapers(_ wallpapers: [GeneratedWallpaper], to destDir: String, tempDir: String) -> [GeneratedWallpaper] {
        var result: [GeneratedWallpaper] = []
        for (index, wp) in wallpapers.enumerated() {
            let ext = (wp.filePath as NSString).pathExtension
            let destPath = "\(destDir)/wallpaper_\(String(format: "%03d", index)).\(ext.isEmpty ? "jpg" : ext)"
            try? FileManager.default.copyItem(atPath: wp.filePath, toPath: destPath)
            result.append(GeneratedWallpaper(
                image: wp.image,
                filePath: destPath,
                sourceType: wp.sourceType,
                sourceName: wp.sourceName,
                sourceID: wp.sourceID,
                qualityScore: wp.qualityScore
            ))
        }
        return result
    }
}

// MARK: - Support Types

struct GeneratedWallpaper {
    let image: NSImage
    let filePath: String
    let sourceType: SourceType
    let sourceName: String
    let sourceID: String
    let qualityScore: QualityScorer.FrameScore
}

extension QualityScorer {
    static var shared: QualityScorer { QualityScorer() }
}
