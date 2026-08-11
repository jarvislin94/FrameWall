import Foundation
import SwiftUI
import SwiftData

@MainActor
final class SearchViewModel: ObservableObject {

    // Search state
    @Published var searchText = ""
    @Published var isSearching = false
    @Published var searchResults: [SearchResult] = []
    @Published var errorMessage: String?
    @Published var recentSearches: [SearchHistory] = []

    // Generation state
    @Published var isGenerating = false
    @Published var generationStage: PipelineService.PipelineStage = .searching
    @Published var generationDetail = ""
    @Published var generationProgress: Double = 0
    @Published var generatedWallpapers: [GeneratedWallpaper] = []

    enum SearchResult {
        case movie(TMDBMovie)
        case upMaster(BilibiliUPMaster)
    }

    func search(tab: AppTab, apiKey: String) async {
        guard !searchText.isEmpty else { return }
        isSearching = true
        errorMessage = nil

        do {
            switch tab {
            case .movie:
                let movies = try await TMDBService.shared.searchMovies(query: searchText)
                searchResults = movies.map { .movie($0) }
                if searchResults.isEmpty {
                    errorMessage = "未找到相关电影，换个关键词试试"
                }
            case .bilibili:
                let upMasters = try await BilibiliService.shared.searchUPMaster(query: searchText)
                searchResults = upMasters.map { .upMaster($0) }
                if searchResults.isEmpty {
                    errorMessage = "未找到该 UP 主"
                }
            default:
                break
            }
        } catch {
            errorMessage = error.localizedDescription
        }

        isSearching = false
    }

    // MARK: - Generate Wallpapers

    func generateMovieWallpapers(movie: TMDBMovie, settings: AppSettings, apiKey: String) async {
        isGenerating = true
        generationStage = .searching
        generationProgress = 0

        do {
            generatedWallpapers = try await PipelineService.shared.generateMovieWallpapers(
                movie: movie,
                settings: settings,
                apiKey: apiKey,
                onProgress: { [weak self] update in
                    Task { @MainActor in
                        self?.generationStage = update.stage
                        self?.generationDetail = update.detail
                        self?.generationProgress = update.progress
                    }
                }
            )
        } catch {
            errorMessage = error.localizedDescription
            generationStage = .failed
        }

        isGenerating = false
    }

    func generateBilibiliWallpapers(upMaster: BilibiliUPMaster, settings: AppSettings) async {
        isGenerating = true
        generationStage = .downloadingMetadata
        generationProgress = 0

        do {
            generatedWallpapers = try await PipelineService.shared.generateBilibiliWallpapers(
                upMaster: upMaster,
                settings: settings,
                onProgress: { [weak self] update in
                    Task { @MainActor in
                        self?.generationStage = update.stage
                        self?.generationDetail = update.detail
                        self?.generationProgress = update.progress
                    }
                }
            )
        } catch {
            errorMessage = error.localizedDescription
            generationStage = .failed
        }

        isGenerating = false
    }
}
