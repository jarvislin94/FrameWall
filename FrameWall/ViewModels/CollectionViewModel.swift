import Foundation
import SwiftUI
import SwiftData

@MainActor
final class CollectionViewModel: ObservableObject {

    @Published var collectionItems: [CollectionItem] = []

    func loadCollection(context: ModelContext) {
        let descriptor = FetchDescriptor<CollectionItem>(
            sortBy: [SortDescriptor(\.savedAt, order: .reverse)]
        )
        collectionItems = (try? context.fetch(descriptor)) ?? []
    }

    func remove(_ item: CollectionItem, context: ModelContext) {
        context.delete(item)
        try? context.save()
        loadCollection(context: context)
    }

    func setWallpaper(_ item: CollectionItem) {
        guard let wallpaper = item.wallpaper else { return }
        do {
            try WallpaperService.shared.setWallpaper(imagePath: wallpaper.filePath)
        } catch {
            print("Failed to set wallpaper: \(error)")
        }
    }
}
