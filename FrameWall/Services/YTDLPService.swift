import Foundation

/// yt-dlp wrapper — manages the embedded binary and executes video downloads
final class YTDLPService {
    static let shared = YTDLPService()

    /// Path to the yt-dlp binary bundled in the app
    private var binaryPath: String {
        // First, check Bundle
        if let bundlePath = Bundle.main.path(forResource: "yt-dlp", ofType: nil) {
            return bundlePath
        }
        // Fallback: check common locations (for dev)
        let devPath = "/opt/homebrew/bin/yt-dlp"
        if FileManager.default.fileExists(atPath: devPath) {
            return devPath
        }
        let usrLocalPath = "/usr/local/bin/yt-dlp"
        if FileManager.default.fileExists(atPath: usrLocalPath) {
            return usrLocalPath
        }
        return devPath
    }

    private init() {}

    // MARK: - Download Video

    struct DownloadResult {
        let videoPath: String    // Path to downloaded video file
        let title: String
    }

    func downloadVideo(url: String, outputDir: String, format: String = "best[ext=mp4]/best") async throws -> DownloadResult {
        // Ensure output directory exists
        try FileManager.default.createDirectory(atPath: outputDir, withIntermediateDirectories: true)

        let outputPath = "\(outputDir)/%(title).80s.%(id)s.%(ext)s"
        let maxResolution = "1920"  // Cap at 1080p for performance

        let arguments = [
            "-f", format,
            "-o", outputPath,
            "--merge-output-format", "mp4",
            "--no-warnings",
            "--no-playlist",
            "--newline",           // Progress to stdout
            "-S", "res:\(maxResolution)",  // Best resolution up to 1080p
            url
        ]

        return try await executeYTDLP(arguments: arguments, url: url, outputDir: outputDir)
    }

    /// Download Bilibili video with appropriate settings
    func downloadBilibili(url: String, outputDir: String) async throws -> DownloadResult {
        // Bilibili-specific: add referer header
        let arguments = [
            "-f", "best[ext=mp4]/best",
            "-o", "\(outputDir)/%(title).80s.%(id)s.%(ext)s",
            "--merge-output-format", "mp4",
            "--no-warnings",
            "--no-playlist",
            "--newline",
            "--add-header", "Referer:https://www.bilibili.com",
            "-S", "res:1920",
            url
        ]

        return try await executeYTDLP(arguments: arguments, url: url, outputDir: outputDir)
    }

    // MARK: - Search YouTube (alternative to TMDB trailer lookup)

    func searchYouTube(query: String, limit: Int = 5) async throws -> [String] {
        let arguments = [
            "ytsearch\(limit):", query,
            "--print", "%(id)s|%(title)s",
            "--flat-playlist",
            "--no-warnings",
            "--no-playlist"
        ]

        let output = try await executeRaw(arguments: arguments)
        return output.split(separator: "\n").map { String($0) }
    }

    // MARK: - Check Binary

    func isAvailable() -> Bool {
        FileManager.default.isExecutableFile(atPath: binaryPath) ||
        FileManager.default.fileExists(atPath: binaryPath)
    }

    func version() async throws -> String {
        let output = try await executeRaw(arguments: ["--version"])
        return output.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: - Private

    private func executeYTDLP(arguments: [String], url: String, outputDir: String) async throws -> DownloadResult {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: binaryPath)
        process.arguments = arguments

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        try process.run()
        process.waitUntilExit()

        guard process.terminationStatus == 0 else {
            let errorData = (process.standardError as? Pipe)?.fileHandleForReading.readDataToEndOfFile()
            let errorMessage = String(data: errorData ?? Data(), encoding: .utf8) ?? "Unknown error"
            throw YTDLPError.downloadFailed(url: url, reason: errorMessage)
        }

        // Find the downloaded file
        let contents = try FileManager.default.contentsOfDirectory(atPath: outputDir)
        guard let videoFile = contents.first(where: { $0.hasSuffix(".mp4") || $0.hasSuffix(".mkv") || $0.hasSuffix(".webm") }) else {
            throw YTDLPError.noFileFound(outputDir: outputDir)
        }

        let videoPath = "\(outputDir)/\(videoFile)"
        let title = (videoFile as NSString).deletingPathExtension

        return DownloadResult(videoPath: videoPath, title: title)
    }

    private func executeRaw(arguments: [String]) async throws -> String {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: binaryPath)
        process.arguments = arguments

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = Pipe()

        try process.run()
        process.waitUntilExit()

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        return String(data: data, encoding: .utf8) ?? ""
    }
}

enum YTDLPError: Error, LocalizedError {
    case downloadFailed(url: String, reason: String)
    case noFileFound(outputDir: String)

    var errorDescription: String? {
        switch self {
        case .downloadFailed(let url, let reason):
            return "下载失败: \(url)\n原因: \(reason)"
        case .noFileFound(let dir):
            return "下载完成但未找到输出文件: \(dir)"
        }
    }
}
