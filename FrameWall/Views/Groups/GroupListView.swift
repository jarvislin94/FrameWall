import SwiftUI
import SwiftData

struct GroupListView: View {

    @EnvironmentObject var groupVM: GroupViewModel
    @Environment(\.modelContext) private var modelContext

    private let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("壁纸组")
                        .font(.system(size: 22, weight: .bold))
                    Spacer()
                }

                if groupVM.groups.isEmpty {
                    emptyState
                } else {
                    LazyVGrid(columns: columns, spacing: 16) {
                        ForEach(groupVM.groups) { group in
                            GroupCard(group: group, onTap: {
                                // Navigate to detail — handled via NavigationLink or sheet
                            })
                            .contextMenu {
                                Button("删除壁纸组") {
                                    groupVM.deleteGroup(group, context: modelContext)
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
            groupVM.loadGroups(context: modelContext)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "rectangle.stack")
                .font(.system(size: 36))
                .foregroundColor(.secondary)
            Text("还没有壁纸组")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
            Text("在画廊中多选壁纸，点击\"创建壁纸组\"即可创建")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
}

// MARK: - Group Card

struct GroupCard: View {
    let group: WallpaperGroup
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            // First wallpaper thumbnail
            if let firstItem = group.sortedItems.first,
               let wallpaper = firstItem.wallpaper {
                let img = NSImage(contentsOfFile: wallpaper.filePath)
                Group {
                    if let img {
                        Image(nsImage: img)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                    } else {
                        Rectangle().fill(Color.secondary.opacity(0.2))
                    }
                }
                .frame(height: 140)
                .clipped()
                .cornerRadius(8)
            } else {
                Rectangle()
                    .fill(Color.secondary.opacity(0.1))
                    .frame(height: 140)
                    .cornerRadius(8)
                    .overlay {
                        Image(systemName: "photo")
                            .font(.system(size: 24))
                            .foregroundColor(.secondary)
                    }
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(group.name)
                    .font(.system(size: 14, weight: .semibold))
                    .lineLimit(1)

                HStack(spacing: 6) {
                    Text("\(group.wallpaperCount) 张")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)

                    if group.rotationEnabled {
                        HStack(spacing: 3) {
                            Circle()
                                .fill(Color.green)
                                .frame(width: 6, height: 6)
                            Text("轮播中")
                                .font(.system(size: 11))
                                .foregroundColor(.green)
                        }
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .background {
            RoundedRectangle(cornerRadius: 10)
                .fill(Color(nsColor: .controlBackgroundColor))
        }
        .contentShape(Rectangle())
        .onTapGesture(perform: onTap)
    }
}
