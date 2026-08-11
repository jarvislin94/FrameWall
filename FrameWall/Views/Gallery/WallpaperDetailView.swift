import SwiftUI

struct WallpaperDetailView: View {
    let wallpaper: GeneratedWallpaper
    let onSetWallpaper: () -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var showSuccessToast = false

    var body: some View {
        VStack(spacing: 0) {
            // Image
            Image(nsImage: wallpaper.image)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.black)

            // Bottom action bar
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(wallpaper.sourceName)
                        .font(.system(size: 14, weight: .semibold))
                    Text("质量分: \(Int(wallpaper.qualityScore.composite))")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                Spacer()

                Button {
                    // Favorite
                } label: {
                    Label("收藏", systemImage: "heart")
                }
                .buttonStyle(.bordered)

                Button {
                    onSetWallpaper()
                    showSuccessToast = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        showSuccessToast = false
                    }
                } label: {
                    Label("设为壁纸", systemImage: "desktoppicture")
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(.regularMaterial)
        }
        .overlay(alignment: .topTrailing) {
            if showSuccessToast {
                Text("壁纸已设置 ✓")
                    .font(.system(size: 14, weight: .medium))
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Capsule().fill(Color.green.opacity(0.9)))
                    .foregroundColor(.white)
                    .transition(.move(edge: .top).combined(with: .opacity))
                    .padding(.top, 16)
            }
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}
