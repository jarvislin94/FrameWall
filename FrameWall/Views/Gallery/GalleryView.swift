import SwiftUI

struct GalleryView: View {

    @EnvironmentObject var galleryVM: GalleryViewModel
    @EnvironmentObject var searchVM: SearchViewModel
    @State private var selectedIndex: Int? = nil
    @State private var showCreateGroupDialog = false
    @State private var groupName = ""

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView {
            // Source title
            HStack {
                Text(galleryVM.sourceTitle.isEmpty ? "壁纸画廊" : galleryVM.sourceTitle)
                    .font(.system(size: 22, weight: .bold))
                Spacer()

                // Multi-select toggle
                Button {
                    galleryVM.toggleMultiSelect()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: galleryVM.isMultiSelectMode ? "checkmark.circle.fill" : "checkmark.circle")
                        Text(galleryVM.isMultiSelectMode ? "完成" : "多选")
                    }
                    .font(.system(size: 13))
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 8)

            // Grid
            LazyVGrid(columns: columns, spacing: 12) {
                ForEach(Array(searchVM.generatedWallpapers.enumerated()), id: \.offset) { index, wallpaper in
                    WallpaperCard(
                        wallpaper: wallpaper,
                        isMultiSelect: galleryVM.isMultiSelectMode,
                        onTap: {
                            if galleryVM.isMultiSelectMode {
                                // Toggle selection by index
                                // Note: In production, use a proper ID
                            } else {
                                selectedIndex = index
                            }
                        },
                        onSetWallpaper: {
                            galleryVM.setWallpaper(at: index)
                        }
                    )
                }
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        // Full-screen preview sheet
        .sheet(item: Binding(
            get: { selectedIndex.map { IdentifiedIndex(index: $0, wallpapers: searchVM.generatedWallpapers) } },
            set: { selectedIndex = $0?.index }
        )) { identified in
            WallpaperDetailView(
                wallpaper: identified.wallpaper,
                onSetWallpaper: {
                    galleryVM.setWallpaper(at: identified.index)
                }
            )
        }
        // Multi-select action bar
        .overlay(alignment: .bottom) {
            if galleryVM.isMultiSelectMode {
                MultiSelectBar(
                    selectedCount: galleryVM.selectedWallpaperIDs.count,
                    onCreateGroup: { showCreateGroupDialog = true },
                    onSetWallpaper: { /* Set first selected */ },
                    onFavorite: { /* Favorite all selected */ }
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 12)
            }
        }
        // Create group dialog
        .alert("创建壁纸组", isPresented: $showCreateGroupDialog) {
            TextField("壁纸组名称", text: $groupName)
            Button("创建") {
                // Create group with selected wallpapers
                groupName = ""
            }
            Button("取消", role: .cancel) {}
        }
    }
}

// MARK: - Wallpaper Card

struct WallpaperCard: View {
    let wallpaper: GeneratedWallpaper
    let isMultiSelect: Bool
    let onTap: () -> Void
    let onSetWallpaper: () -> Void

    @State private var isHovering = false

    var body: some View {
        let score = Int(wallpaper.qualityScore.composite)

        ZStack(alignment: .topTrailing) {
            // Image
            Image(nsImage: wallpaper.image)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(maxWidth: .infinity)
                .frame(height: 180)
                .clipped()
                .cornerRadius(8)
                .onHover { hovering in
                    withAnimation(.easeInOut(duration: 0.15)) {
                        isHovering = hovering
                    }
                }

            // Score badge
            ScoreBadge(score: score)
                .padding(6)

            // Hover actions
            if isHovering && !isMultiSelect {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        Button(action: onSetWallpaper) {
                            HStack(spacing: 3) {
                                Image(systemName: "desktoppicture")
                                    .font(.system(size: 11))
                                Text("设为壁纸")
                                    .font(.system(size: 12, weight: .medium))
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Capsule().fill(Color.accentColor))
                            .foregroundColor(.white)
                        }
                        .buttonStyle(.plain)
                        .padding(8)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: 180)
            }

            // Multi-select checkbox
            if isMultiSelect {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 22))
                    .foregroundColor(.accentColor)
                    .background(Circle().fill(Color.white))
                    .padding(6)
            }
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}

// MARK: - Score Badge

struct ScoreBadge: View {
    let score: Int

    private var color: Color {
        switch score {
        case 80...: return .green
        case 60..<80: return .yellow
        default: return .gray
        }
    }

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: "sparkles")
                .font(.system(size: 9))
            Text("\(score)")
                .font(.system(size: 11, weight: .bold))
        }
        .padding(.horizontal, 6)
        .padding(.vertical, 3)
        .background(Capsule().fill(color.opacity(0.9)))
        .foregroundColor(.white)
    }
}

// MARK: - Multi-Select Bar

struct MultiSelectBar: View {
    let selectedCount: Int
    let onCreateGroup: () -> Void
    let onSetWallpaper: () -> Void
    let onFavorite: () -> Void

    var body: some View {
        HStack(spacing: 16) {
            Text("已选 \(selectedCount) 张")
                .font(.system(size: 13))
                .foregroundColor(.secondary)

            Spacer()

            Button(action: onSetWallpaper) {
                Label("设为壁纸", systemImage: "desktoppicture")
            }
            .disabled(selectedCount == 0)

            Button(action: onFavorite) {
                Label("收藏", systemImage: "heart")
            }
            .disabled(selectedCount == 0)

            Button(action: onCreateGroup) {
                Label("创建壁纸组", systemImage: "rectangle.stack")
            }
            .buttonStyle(.borderedProminent)
            .disabled(selectedCount == 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(.regularMaterial)
                .shadow(color: .black.opacity(0.1), radius: 6, y: 2)
        }
    }
}

// MARK: - Helper for sheet binding

struct IdentifiedIndex: Identifiable {
    let id = UUID()
    let index: Int
    let wallpapers: [GeneratedWallpaper]

    var wallpaper: GeneratedWallpaper {
        wallpapers[index]
    }
}
