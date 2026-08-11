import SwiftUI

struct HomeView: View {
    let searchType: AppTab

    @EnvironmentObject var appState: AppState
    @EnvironmentObject var searchVM: SearchViewModel
    @EnvironmentObject var galleryVM: GalleryViewModel

    @State private var showGallery = false

    var body: some View {
        VStack(spacing: 24) {
            if searchVM.isGenerating {
                // Generation progress view
                GenerationProgressView(
                    stage: searchVM.generationStage,
                    detail: searchVM.generationDetail,
                    progress: searchVM.generationProgress
                )
            } else if !searchVM.generatedWallpapers.isEmpty {
                // Gallery view
                GalleryView()
                    .environmentObject(galleryVM)
                    .environmentObject(searchVM)
            } else if searchVM.isSearching {
                // Searching indicator
                VStack(spacing: 16) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("搜索中...")
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if searchVM.searchResults.isEmpty && !searchVM.searchText.isEmpty {
                // Empty state
                emptyState
            } else {
                // Home/search page
                searchHome
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Search Home

    private var searchHome: some View {
        VStack(spacing: 32) {
            Spacer()

            // App icon / title
            VStack(spacing: 8) {
                Image(systemName: "rectangle.stack.badge.play.fill")
                    .font(.system(size: 48))
                    .foregroundColor(.accentColor)

                Text("FrameWall")
                    .font(.system(size: 28, weight: .bold))

                Text(searchType == .movie ? "搜索电影名，自动获取精美壁纸" : "搜索 UP 主，自动提取视频壁纸")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }

            // Search box
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)

                TextField(searchType == .movie ? "搜索电影名，如：盗梦空间" : "搜索 UP 主名或 UID，如：linksphotoshop",
                         text: $searchVM.searchText)
                    .textFieldStyle(.plain)
                    .font(.system(size: 16))
                    .onSubmit {
                        Task {
                            await searchVM.search(tab: searchType, apiKey: appState.tmdbAPIKey)
                        }
                    }

                if !searchVM.searchText.isEmpty {
                    Button {
                        searchVM.searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
            .background {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(nsColor: .controlBackgroundColor))
                    .shadow(color: .black.opacity(0.08), radius: 8, y: 2)
            }

            // Recent searches
            if appState.recentSearches.contains(where: { $0.searchType == (searchType == .movie ? .movie : .bilibili) }) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("最近搜索")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                    HStack(spacing: 8) {
                        ForEach(appState.recentSearches.filter { $0.searchType == (searchType == .movie ? .movie : .bilibili) }.prefix(5)) { history in
                            Button {
                                searchVM.searchText = history.query
                                Task {
                                    await searchVM.search(tab: searchType, apiKey: appState.tmdbAPIKey)
                                }
                            } label: {
                                Text(history.query)
                                    .font(.system(size: 12))
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .background(Capsule().fill(Color.accentColor.opacity(0.1)))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            // Example cards
            HStack(spacing: 12) {
                if searchType == .movie {
                    exampleCard("盗梦空间", icon: "film")
                    exampleCard("星际穿越", icon: "film")
                    exampleCard("银翼杀手2049", icon: "film")
                } else {
                    exampleCard("linksphotoshop", icon: "person.crop.circle")
                    exampleCard("影视飓风", icon: "person.crop.circle")
                    exampleCard("老番茄", icon: "person.crop.circle")
                }
            }

            Spacer()
        }
    }

    private func exampleCard(_ title: String, icon: String) -> some View {
        Button {
            searchVM.searchText = title
            Task {
                await searchVM.search(tab: searchType, apiKey: appState.tmdbAPIKey)
            }
        } label: {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(.accentColor)
                Text(title)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(12)
            .frame(width: 100, height: 70)
            .background {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(nsColor: .controlBackgroundColor))
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 36))
                .foregroundColor(.secondary)
            Text(searchVM.errorMessage ?? "未找到结果")
                .font(.system(size: 16))
                .foregroundColor(.secondary)
            Button("重试") {
                searchVM.searchText = ""
                searchVM.errorMessage = nil
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
