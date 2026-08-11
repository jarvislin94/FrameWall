import Foundation
import SwiftData

@Model
final class SearchHistory {
    @Attribute(.unique) var id: UUID
    var query: String
    var searchType: SourceType  // .movie or .bilibili
    var searchedAt: Date

    init(query: String, searchType: SourceType) {
        self.id = UUID()
        self.query = query
        self.searchType = searchType
        self.searchedAt = Date()
    }
}
