import Foundation
import SwiftData

@Model
final class CollectionItem {
    @Attribute(.unique) var id: UUID
    var wallpaper: Wallpaper?
    var savedAt: Date
    var sourceLabel: String  // "盗梦空间" or "linksphotoshop"

    init(wallpaper: Wallpaper, sourceLabel: String) {
        self.id = UUID()
        self.wallpaper = wallpaper
        self.savedAt = Date()
        self.sourceLabel = sourceLabel
    }
}
