import Foundation
import SwiftData

@Model
final class Wallpaper {
    @Attribute(.unique) var id: UUID
    var filePath: String          // Path to the saved image file
    var sourceType: SourceType    // .movie or .bilibili
    var sourceName: String        // Movie name or UP master name
    var sourceID: String         // TMDB movie ID or Bilibili UID
    var qualityScore: Double      // 0-100 composite score
    var clarityScore: Double      // Laplacian variance
    var brightnessScore: Double   // Mean brightness
    var colorScore: Double         // Color histogram variance
    var contrastScore: Double     // Pixel std
    var compositionScore: Double  // Rule of thirds balance
    var pHash: String             // Perceptual hash hex string
    var createdAt: Date
    var width: Int
    var height: Int

    // Reverse relationships
    @Relationship(deleteRule: .nullify, inverse: \CollectionItem.wallpaper)
    var collectionItems: [CollectionItem] = []

    @Relationship(deleteRule: .nullify, inverse: \WallpaperGroupItem.wallpaper)
    var groupItems: [WallpaperGroupItem] = []

    init(
        filePath: String,
        sourceType: SourceType,
        sourceName: String,
        sourceID: String,
        qualityScore: Double,
        clarityScore: Double = 0,
        brightnessScore: Double = 0,
        colorScore: Double = 0,
        contrastScore: Double = 0,
        compositionScore: Double = 0,
        pHash: String = "",
        width: Int = 0,
        height: Int = 0
    ) {
        self.id = UUID()
        self.filePath = filePath
        self.sourceType = sourceType
        self.sourceName = sourceName
        self.sourceID = sourceID
        self.qualityScore = qualityScore
        self.clarityScore = clarityScore
        self.brightnessScore = brightnessScore
        self.colorScore = colorScore
        self.contrastScore = contrastScore
        self.compositionScore = compositionScore
        self.pHash = pHash
        self.createdAt = Date()
        self.width = width
        self.height = height
    }
}

enum SourceType: String, Codable {
    case movie
    case bilibili
}
