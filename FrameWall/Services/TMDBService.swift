import Foundation

/// TMDB API integration for movie search, backdrops, and trailer lookup
final class TMDBService {
    static let shared = TMDBService()

    private let baseURL = "https://api.themoviedb.org/3"
    private let imageBaseURL = "https://image.tmdb.org/t/p"
    private let session = URLSession.shared

    var apiKey: String = ""

    private init() {}

    // MARK: - Search Movies

    func searchMovies(query: String) async throws -> [TMDBMovie] {
        guard !apiKey.isEmpty else { throw TMDBError.apiKeyNotSet }
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let url = URL(string: "\(baseURL)/search/movie?api_key=\(apiKey)&query=\(encoded)&language=zh-CN&page=1")!

        let (data, _) = try await session.data(from: url)
        let response = try JSONDecoder().decode(TMDBSearchResponse.self, from: data)
        return response.results
    }

    // MARK: - Movie Backdrops (High-res still images)

    func fetchBackdrops(movieId: Int) async throws -> [TMDBImage] {
        guard !apiKey.isEmpty else { throw TMDBError.apiKeyNotSet }
        let url = URL(string: "\(baseURL)/movie/\(movieId)/images?api_key=\(apiKey)&include_image_language=zh,en,null")!

        let (data, _) = try await session.data(from: url)
        let images = try JSONDecoder().decode(TMDBImages.self, from: data)
        return images.backdrops
    }

    // MARK: - Movie Trailers (YouTube keys)

    func fetchTrailers(movieId: Int) async throws -> [TMDBVideo] {
        guard !apiKey.isEmpty else { throw TMDBError.apiKeyNotSet }
        let url = URL(string: "\(baseURL)/movie/\(movieId)/videos?api_key=\(apiKey)&language=en-US")!

        let (data, _) = try await session.data(from: url)
        let videos = try JSONDecoder().decode(TMDBVideos.self, from: data)

        // Filter: YouTube trailers/teasers, prefer official
        let trailers = videos.results.filter { $0.site == "YouTube" }
        let official = trailers.filter { $0.official }.sorted { $0.type == "Trailer" }
        let unofficial = trailers.filter { !$0.official }.sorted { $0.type == "Trailer" }

        return (official + unofficial).filter { $0.type == "Trailer" || $0.type == "Teaser" }
    }

    // MARK: - Download Backdrop Image

    func downloadImage(from url: URL) async throws -> Data {
        let (data, _) = try await session.data(from: url)
        return data
    }

    /// Get YouTube URL for trailer
    func trailerURL(_ video: TMDBVideo) -> URL {
        URL(string: "https://www.youtube.com/watch?v=\(video.key)")!
    }
}

enum TMDBError: Error, LocalizedError {
    case apiKeyNotSet

    var errorDescription: String? {
        switch self {
        case .apiKeyNotSet:
            return "TMDB API Key 未设置，请在设置中配置"
        }
    }
}
