import Foundation
import SwiftData

@Model
final class WallpaperGroup {
    @Attribute(.unique) var id: UUID
    var name: String
    var rotationEnabled: Bool
    var createdAt: Date
    var sourceType: SourceType
    var sourceName: String

    @Relationship(deleteRule: .cascade, inverse: \WallpaperGroupItem.group)
    var items: [WallpaperGroupItem] = []

    init(name: String, sourceType: SourceType, sourceName: String) {
        self.id = UUID()
        self.name = name
        self.rotationEnabled = false
        self.createdAt = Date()
        self.sourceType = sourceType
        self.sourceName = sourceName
    }

    /// Sorted wallpapers in group order
    var sortedItems: [WallpaperGroupItem] {
        items.sorted { $0.order < $1.order }
    }

    var wallpaperCount: Int {
        items.count
    }
}

@Model
final class WallpaperGroupItem {
    @Attribute(.unique) var id: UUID
    var order: Int
    var group: WallpaperGroup?
    var wallpaper: Wallpaper?

    init(order: Int) {
        self.id = UUID()
        self.order = order
    }
}
