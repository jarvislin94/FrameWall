import SwiftUI
import SwiftData

struct GroupDetailView: View {

    @ObservedObject var group: WallpaperGroup
    @EnvironmentObject var groupVM: GroupViewModel
    @Environment(\.modelContext) private var modelContext

    @State private var groupName: String = ""
    @State private var currentIndex = 0

    private let columns = [
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
        GridItem(.flexible(), spacing: 8),
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                TextField("壁纸组名称", text: $groupName)
                    .font(.system(size: 20, weight: .bold))
                    .textFieldStyle(.plain)
                    .onSubmit {
                        group.name = groupName
                        try? modelContext.save()
                    }

                Spacer()

                Toggle("", isOn: Binding(
                    get: { group.rotationEnabled },
                    set: { enabled in
                        Task {
                            if enabled {
                                await groupVM.activateRotation(group: group, context: modelContext)
                            } else {
                                groupVM.pauseRotation(group: group, context: modelContext)
                            }
                        }
                    }
                ))
                .toggleStyle(.switch)
                .labelsHidden()
            }
            .padding()
            .background(.regularMaterial)

            Divider()

            // Wallpaper grid
            ScrollView {
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(group.sortedItems) { item in
                        if let wallpaper = item.wallpaper {
                            GroupWallpaperItem(wallpaper: wallpaper)
                        }
                    }
                }
                .padding()
            }

            Divider()

            // Bottom rotation control bar
            rotationControlBar
                .padding()
                .background(.regularMaterial)
        }
        .onAppear {
            groupName = group.name
        }
        .sheet(isPresented: $groupVM.showSetupGuide) {
            SystemSetupGuide()
        }
    }

    // MARK: - Rotation Control Bar

    private var rotationControlBar: some View {
        HStack(spacing: 16) {
            if group.rotationEnabled {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("轮播中（系统管理）")
                            .font(.system(size: 14, weight: .medium))
                    }
                    Text("轮播由 macOS 系统管理，App 关闭后也会自动切换")
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Spacer()

                Button {
                    groupVM.immediateSwitch(group: group, currentIndex: currentIndex, context: modelContext)
                    currentIndex = (currentIndex + 1) % max(1, group.sortedItems.count)
                } label: {
                    Label("立即换一张", systemImage: "arrow.triangle.2.circlepath")
                }
                .buttonStyle(.bordered)

                Button {
                    groupVM.openSystemSettings()
                } label: {
                    Label("系统壁纸设置", systemImage: "gear")
                }
                .buttonStyle(.borderless)
            } else {
                Button {
                    Task {
                        await groupVM.activateRotation(group: group, context: modelContext)
                    }
                } label: {
                    Label("启动轮播", systemImage: "play.circle.fill")
                        .font(.system(size: 15, weight: .medium))
                }
                .buttonStyle(.borderedProminent)

                Spacer()

                Text("\(group.wallpaperCount) 张壁纸")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Group Wallpaper Item

struct GroupWallpaperItem: View {
    let wallpaper: Wallpaper

    var body: some View {
        Group {
            if let img = NSImage(contentsOfFile: wallpaper.filePath) {
                Image(nsImage: img)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(height: 120)
                    .clipped()
                    .cornerRadius(6)
            } else {
                Rectangle()
                    .fill(Color.secondary.opacity(0.1))
                    .frame(height: 120)
                    .cornerRadius(6)
                    .overlay {
                        Image(systemName: "photo")
                            .foregroundColor(.secondary)
                    }
            }
        }
        .overlay(alignment: .bottomTrailing) {
            Text("\(Int(wallpaper.qualityScore))")
                .font(.system(size: 10, weight: .bold))
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
                .background(Capsule().fill(Color.black.opacity(0.6)))
                .foregroundColor(.white)
                .padding(4)
        }
    }
}

// MARK: - System Setup Guide

struct SystemSetupGuide: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "gearshape.2.fill")
                .font(.system(size: 36))
                .foregroundColor(.accentColor)

            Text("首次设置壁纸轮播")
                .font(.system(size: 20, weight: .bold))

            VStack(alignment: .leading, spacing: 12) {
                setupStep("1", "已自动打开系统设置 > 壁纸页")
                setupStep("2", "点击\"添加文件夹\"，选择 ~/Pictures/FrameWall/")
                setupStep("3", "选择该文件夹作为壁纸来源")
                setupStep("4", "开启\"自动轮换\"并选择切换间隔")
                setupStep("5", "完成后回到 FrameWall 即可")
            }
            .padding()

            Text("此操作仅需一次，之后切换壁纸组 App 会自动替换文件夹内容")
                .font(.system(size: 12))
                .foregroundColor(.secondary)

            Button("打开壁纸文件夹") {
                let folder = FileManager.default.homeDirectoryForCurrentUser
                    .appendingPathComponent("Pictures/FrameWall")
                NSWorkspace.shared.open(folder)
            }
            .buttonStyle(.bordered)

            Button("完成") {
                dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding(32)
        .frame(width: 460)
    }

    private func setupStep(_ num: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text(num)
                .font(.system(size: 12, weight: .bold))
                .frame(width: 22, height: 22)
                .background(Circle().fill(Color.accentColor))
                .foregroundColor(.white)

            Text(text)
                .font(.system(size: 13))
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
