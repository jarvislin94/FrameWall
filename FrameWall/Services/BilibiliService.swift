import Foundation

/// Bilibili API integration for UP master search and video list
final class BilibiliService {
    static let shared = BilibiliService()

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
    }

    // MARK: - Search UP Master

    func searchUPMaster(query: String) async throws -> [BilibiliUPMaster] {
        let encoded = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? query
        let urlString = "https://api.bilibili.com/x/web-interface/wbi/search/type?search_type=bili_user&keyword=\(encoded)"

        guard let url = URL(string: urlString) else {
            throw BilibiliError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("https://www.bilibili.com", forHTTPHeaderField: "Referer")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw BilibiliError.requestFailed
        }

        // Bilibili wraps results in { code: 0, data: { ... } }
        struct BilibiliWrapper: Codable {
            let code: Int
            let data: BilibiliSearchData?
        }

        let wrapper = try JSONDecoder().decode(BilibiliWrapper.self, from: data)
        guard wrapper.code == 0, let searchData = wrapper.data else {
            return []
        }

        return searchData.result
    }

    // MARK: - Fetch Video List by UP Master

    func fetchVideos(uid: Int, count: Int = 15) async throws -> [BilibiliVideo] {
        let urlString = "https://api.bilibili.com/x/space/wbi/arc/search?mid=\(uid)&ps=\(count)&pn=1"

        guard let url = URL(string: urlString) else {
            throw BilibiliError.invalidURL
        }

        var request = URLRequest(url: url)
        request.setValue("https://www.bilibili.com", forHTTPHeaderField: "Referer")
        request.setValue("Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36", forHTTPHeaderField: "User-Agent")

        let (data, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
            throw BilibiliError.requestFailed
        }

        struct BilibiliVideoWrapper: Codable {
            let code: Int
            let data: BilibiliVideoListData?
        }

        let wrapper = try JSONDecoder().decode(BilibiliVideoWrapper.self, from: data)
        guard wrapper.code == 0, let videoData = wrapper.data else {
            return []
        }

        return Array(videoData.list.vList.prefix(count))
    }
}

enum BilibiliError: Error, LocalizedError {
    case invalidURL
    case requestFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "B站 API URL 无效"
        case .requestFailed: return "B站 API 请求失败"
        }
    }
}
