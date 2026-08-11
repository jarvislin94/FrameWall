import Foundation
import SwiftUI
import SwiftData

@MainActor
final class GalleryViewModel: ObservableObject {

    @Published var wallpapers: [GeneratedWallpaper] = []
    @Published var selectedWallpaperIndex: Int? = nil
    @Published var isMultiSelectMode = false
    @Published var selectedWallpaperIDs: Set<UUID> = []
    @Published var sourceTitle: String = ""

    func setWallpapers(_ wallpapers: [GeneratedWallpaper], source: String) {
        self.wallpapers = wallpapers
        self.sourceTitle = source
        self.selectedWallpaperIDs.removeAll()
        self.isMultiSelectMode = false
    }

    func toggleMultiSelect() {
        isMultiSelectMode.toggle()
        if !isMultiSelectMode {
            selectedWallpaperIDs.removeAll()
        }
    }

    func toggleSelection(wallpaperId: UUID) {
        if selectedWallpaperIDs.contains(wallpaperId) {
            selectedWallpaperIDs.remove(wallpaperId)
        } else {
            selectedWallpaperIDs.insert(wallpaperId)
        }
    }

    /// Get selected GeneratedWallpapers (by index, since GeneratedWallpaper has no UUID)
    func selectedWallpapers() -> [GeneratedWallpaper] {
        guard !selectedWallpaperIDs.isEmpty else { return [] }
        // In practice, selection is by index — this is a simplified version
        return wallpapers.enumerated().compactMap { index, wp in
            selectedWallpaperIDs.contains(UUID(uuidString: "00000000-0000-0000-0000-\(String(format: "%012d", index))") ?? false) ? wp : nil
        }
    }

    // MARK: - Set Wallpaper

    func setWallpaper(at index: Int) {
        guard index < wallpapers.count else { return }
        let wallpaper = wallpapers[index]
        do {
            _ = try WallpaperService.shared.setWallpaperWithFit(image: wallpaper.image)
        } catch {
            print("Failed to set wallpaper: \(error)")
        }
    }

    // MARK: - Favorite

    func favorite(at index: Int, context: ModelContext) {
        guard index < wallpapers.count else { return }
        let wallpaper = wallpapers[index]

        // Create Wallpaper entity and CollectionItem
        let wp = Wallpaper(
            filePath: wallpaper.filePath,
            sourceType: wallpaper.sourceType,
            sourceName: wallpaper.sourceName,
            sourceID: wallpaper.sourceID,
            qualityScore: wallpaper.qualityScore.composite,
            clarityScore: wallpaper.qualityScore.clarity,
            brightnessScore: wallpaper.qualityScore.brightness,
            colorScore: wallpaper.qualityScore.colorRichness,
            contrastScore: wallpaper.qualityScore.contrast,
            compositionScore: wallpaper.qualityScore.composition
        )
        context.insert(wp)

        let item = CollectionItem(wallpaper: wp, sourceLabel: wallpaper.sourceName)
        context.insert(item)

        try? context.save()
    }

    // MARK: - Create Group

    func createGroup(selectedIndices: [Int], name: String, context: ModelContext) -> WallpaperGroup {
        let firstWallpaper = wallpapers.first
        let group = WallpaperGroup(
            name: name,
            sourceType: firstWallpaper?.sourceType ?? .movie,
            sourceName: firstWallpaper?.sourceName ?? ""
        )
        context.insert(group)

        for (order, index) in selectedIndices.enumerated() {
            guard index < wallpapers.count else { continue }
            let wallpaper = wallpapers[index]

            let wp = Wallpaper(
                filePath: wallpaper.filePath,
                sourceType: wallpaper.sourceType,
                sourceName: wallpaper.sourceName,
                sourceID: wallpaper.sourceID,
                qualityScore: wallpaper.qualityScore.composite,
                clarityScore: wallpaper.qualityScore.clarity,
                brightnessScore: wallpaper.qualityScore.brightness,
                colorScore: wallpaper.qualityScore.colorRichness,
                contrastScore: wallpaper.qualityScore.contrast,
                compositionScore: wallpaper.qualityScore.composition
            )
            context.insert(wp)

            let item = WallpaperGroupItem(order: order)
            item.group = group
            item.wallpaper = wp
            context.insert(item)
        }

        try? context.save()
        return group
    }
}
