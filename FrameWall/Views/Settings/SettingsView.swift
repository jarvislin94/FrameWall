import SwiftUI

struct SettingsView: View {

    @EnvironmentObject var settingsVM: SettingsViewModel

    var body: some View {
        Form {
            Section("生成设置") {
                Picker("壁纸数量", selection: $settingsVM.wallpaperCount) {
                    Text("10 张").tag(10)
                    Text("20 张").tag(20)
                    Text("50 张").tag(50)
                }
                .pickerStyle(.segmented)

                Picker("B站视频数量", selection: $settingsVM.bilibiliVideoCount) {
                    Text("10 个").tag(10)
                    Text("15 个").tag(15)
                    Text("20 个").tag(20)
                }
                .pickerStyle(.segmented)

                Picker("抽帧间隔", selection: $settingsVM.frameInterval) {
                    Text("1 秒").tag(1.0)
                    Text("2 秒").tag(2.0)
                    Text("3 秒").tag(3.0)
                }
                .pickerStyle(.segmented)
            }

            Section("API 设置") {
                SecureField("TMDB API Key", text: $settingsVM.tmdbAPIKey)
                    .textFieldStyle(.roundedBorder)
                    .help("在 https://www.themoviedb.org/settings/api 免费申请")

                if settingsVM.tmdbAPIKey.isEmpty {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 11))
                        Text("电影搜索需要 TMDB API Key")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 11))
                        Text("TMDB API Key 已设置")
                            .font(.system(size: 11))
                            .foregroundColor(.secondary)
                    }
                }
            }

            Section("关于") {
                HStack {
                    Text("FrameWall")
                        .font(.system(size: 14, weight: .medium))
                    Spacer()
                    Text("v1.0.0")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("分发方式")
                    Spacer()
                    Text("DMG + Developer ID 公证")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                HStack {
                    Text("价格")
                    Spacer()
                    Text("¥1")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }

                HStack {
                    Spacer()
                    Link("申请 TMDB API Key",
                         destination: URL(string: "https://www.themoviedb.org/settings/api")!)
                        .font(.system(size: 12))
                }
            }

            Section {
                Button("保存设置") {
                    settingsVM.save()
                }
                .buttonStyle(.borderedProminent)
                .frame(maxWidth: .infinity)
            }
        }
        .formStyle(.grouped)
        .padding()
        .frame(width: 400, height: 520)
    }
}
