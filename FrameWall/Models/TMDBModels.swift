import Foundation

// MARK: - TMDB Search Response
struct TMDBSearchResponse: Codable {
    let page: Int
    let results: [TMDBMovie]
    let totalPages: Int
    let totalResults: Int
}

struct TMDBMovie: Codable, Identifiable {
    let id: Int
    let title: String
    let originalTitle: String?
    let overview: String?
    let posterPath: String?
    let backdropPath: String?
    let releaseDate: String?
    let voteAverage: Double?

    var posterURL: URL? {
        guard let posterPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w500\(posterPath)")
    }

    var backdropURL: URL? {
        guard let backdropPath else { return nil }
        return URL(string: "https://image.tmdb.org/t/p/w1920_and_h1080_bestv2\(backdropPath)")
    }

    var releaseYear: String? {
        guard let releaseDate, releaseDate.count >= 4 else { return nil }
        return String(releaseDate.prefix(4))
    }
}

// MARK: - TMDB Movie Details (for backdrops + trailer info)
struct TMDBMovieDetails: Codable {
    let id: Int
    let title: String
    let backdrops: [TMDBImage]?
    let videos: TMDBVideos?

    enum CodingKeys: String, CodingKey {
        case id, title
        case backdrops = "images"
        case videos
    }
}

struct TMDBImages: Codable {
    let backdrops: [TMDBImage]
}

struct TMDBImage: Codable {
    let filePath: String
    let width: Int
    let height: Int

    var url: URL? {
        URL(string: "https://image.tmdb.org/t/p/w1920_and_h1080_bestv2\(filePath)")
    }
}

struct TMDBVideos: Codable {
    let results: [TMDBVideo]
}

struct TMDBVideo: Codable {
    let id: String
    let key: String        // YouTube video ID
    let name: String
    let site: String       // "YouTube"
    let type: String       // "Trailer", "Teaser"
    let official: Bool
}
