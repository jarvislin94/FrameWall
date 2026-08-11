import SwiftUI
import SwiftData

struct CollectionView: View {

    @EnvironmentObject var collectionVM: CollectionViewModel
    @Environment(\.modelContext) private var modelContext

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("收藏夹")
                    .font(.system(size: 22, weight: .bold))

                if collectionVM.collectionItems.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(collectionVM.collectionItems) { item in
                            CollectionCard(item: item) {
                                collectionVM.setWallpaper(item)
                            }
                            .contextMenu {
                                Button("设为壁纸") {
                                    collectionVM.setWallpaper(item)
                                }
                                Button("删除", role: .destructive) {
                                    collectionVM.remove(item, context: modelContext)
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 16)
        }
        .onAppear {
            collectionVM.loadCollection(context: modelContext)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "heart")
                .font(.system(size: 36))
                .foregroundColor(.secondary)
            Text("还没有收藏的壁纸")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
            Text("在画廊中点击壁纸的收藏按钮即可添加")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
}

// MARK: - Collection Card

struct CollectionCard: View {
    let item: CollectionItem
    let onSetWallpaper: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            if let wallpaper = item.wallpaper,
               let img = NSImage(contentsOfFile: wallpaper.filePath) {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 160)
                    .clipped()
                    .cornerRadius(8)
            } else {
                Rectangle()
                    .fill(Color.secondary.opacity(0.1))
                    .frame(height: 160)
                    .cornerRadius(8)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.secondary)
                    }
            }

            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text(item.sourceLabel)
                        .font(.system(size: 12, weight: .medium))
                        .lineLimit(1)
                    Text(item.savedAt, style: .date)
                        .font(.system(size: 10))
                        .foregroundColor(.secondary)
                }
                Spacer()
                Button(action: onSetWallpaper) {
                    Image(systemName: "desktoppicture")
                        .font(.system(size: 12))
                }
                .buttonStyle(.borderless)
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(nsColor: .controlBackgroundColor))
        }
    }
}
