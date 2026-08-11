import Foundation
import SwiftUI
import SwiftData

@MainActor
final class GroupViewModel: ObservableObject {

    @Published var groups: [WallpaperGroup] = []
    @Published var activationError: String?
    @Published var needsSystemSetup = false
    @Published var showSetupGuide = false

    func loadGroups(context: ModelContext) {
        let descriptor = FetchDescriptor<WallpaperGroup>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        groups = (try? context.fetch(descriptor)) ?? []
    }

    func createGroup(name: String, sourceType: SourceType, sourceName: String, context: ModelContext) -> WallpaperGroup {
        let group = WallpaperGroup(name: name, sourceType: sourceType, sourceName: sourceName)
        context.insert(group)
        try? context.save()
        loadGroups(context: context)
        return group
    }

    func deleteGroup(_ group: WallpaperGroup, context: ModelContext) {
        context.delete(group)
        try? context.save()
        loadGroups(context: context)
    }

    func reorderItems(in group: WallpaperGroup, from source: IndexSet, to destination: Int, context: ModelContext) {
        let items = group.sortedItems
        var reordered = items
        reordered.move(fromOffsets: source, toOffset: destination)

        for (index, item) in reordered.enumerated() {
            item.order = index
        }

        try? context.save()
    }

    // MARK: - Rotation

    func activateRotation(group: WallpaperGroup, context: ModelContext) async {
        let paths = group.sortedItems.compactMap { $0.wallpaper?.filePath }

        guard !paths.isEmpty else {
            activationError = "壁纸组为空"
            return
        }

        do {
            let result = try await RotationService.shared.activateGroup(wallpaperPaths: paths)

            group.rotationEnabled = true
            try? context.save()

            if result.needsSystemSetup {
                needsSystemSetup = true
                showSetupGuide = true
            }
        } catch {
            activationError = error.localizedDescription
        }
    }

    func pauseRotation(group: WallpaperGroup, context: ModelContext) {
        guard let currentPath = group.sortedItems.first?.wallpaper?.filePath else { return }

        do {
            try RotationService.shared.pauseRotation(currentWallpaperPath: currentPath)
            group.rotationEnabled = false
            try? context.save()
        } catch {
            activationError = error.localizedDescription
        }
    }

    func immediateSwitch(group: WallpaperGroup, currentIndex: Int, context: ModelContext) {
        let paths = group.sortedItems.compactMap { $0.wallpaper?.filePath }

        do {
            _ = try RotationService.shared.immediateSwitch(
                wallpaperPaths: paths,
                currentIndex: currentIndex
            )
        } catch {
            activationError = error.localizedDescription
        }
    }

    func switchToGroup(_ group: WallpaperGroup, context: ModelContext) async {
        let paths = group.sortedItems.compactMap { $0.wallpaper?.filePath }

        guard !paths.isEmpty else {
            activationError = "壁纸组为空"
            return
        }

        // Pause all other groups
        for g in groups where g.rotationEnabled {
            g.rotationEnabled = false
        }

        do {
            try await RotationService.shared.switchGroup(wallpaperPaths: paths)
            group.rotationEnabled = true
            try? context.save()
        } catch {
            activationError = error.localizedDescription
        }
    }

    func openSystemSettings() {
        WallpaperService.shared.openSystemWallpaperSettings()
    }
}
