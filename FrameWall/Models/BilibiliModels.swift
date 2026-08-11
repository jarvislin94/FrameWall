import Foundation

// MARK: - Bilibili UP Master Search
struct BilibiliSearchResponse: Codable {
    let data: BilibiliSearchData
}

struct BilibiliSearchData: Codable {
    let result: [BilibiliUPMaster]
}

struct BilibiliUPMaster: Codable, Identifiable {
    let mid: Int          // UP master ID
    let uname: String     // Username
    let face: String      // Avatar URL
    let fans: Int         // Follower count
    let archiveCount: Int // Video count

    var id: Int { mid }

    enum CodingKeys: String, CodingKey {
        case mid, uname, face, fans
        case archiveCount = "archive_count"
    }

    var avatarURL: URL? { URL(string: face) }
}

// MARK: - Bilibili Video List (by UP master)
struct BilibiliVideoListResponse: Codable {
    let data: BilibiliVideoListData
}

struct BilibiliVideoListData: Codable {
    let list: BilibiliVideoList
}

struct BilibiliVideoList: Codable {
    let vList: [BilibiliVideo]
}

struct BilibiliVideo: Codable, Identifiable {
    let bvid: String      // BV ID (e.g. BV1xx411x7xx)
    let title: String
    let pic: String       // Cover image URL
    let duration: Int     // Seconds
    let play: Int        // Play count

    var id: String { bvid }

    var coverURL: URL? { URL(string: pic) }

    /// yt-dlp compatible URL
    var url: String { "https://www.bilibili.com/video/\(bvid)" }
}
