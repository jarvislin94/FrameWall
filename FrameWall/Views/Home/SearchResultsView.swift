import SwiftUI

/// Displays search results (movies or UP masters)
struct SearchResultsView: View {

    let results: [SearchViewModel.SearchResult]
    let onSelect: (SearchViewModel.SearchResult) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(Array(results.enumerated()), id: \.offset) { _, result in
                    resultRow(result)
                        .onTapGesture {
                            onSelect(result)
                        }
                }
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 8)
        }
    }

    private func resultRow(_ result: SearchViewModel.SearchResult) -> some View {
        switch result {
        case .movie(let movie):
            return movieRow(movie)
        case .upMaster(let up):
            return upMasterRow(up)
        }
    }

    private func movieRow(_ movie: TMDBMovie) -> some View {
        HStack(spacing: 12) {
            // Poster thumbnail
            AsyncImage(url: movie.posterURL) { phase in
                switch phase {
                case .empty:
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 48, height: 72)
                case .success(let image):
                    image.resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 48, height: 72)
                        .cornerRadius(4)
                default:
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 48, height: 72)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(movie.title)
                    .font(.system(size: 15, weight: .semibold))
                HStack(spacing: 8) {
                    if let year = movie.releaseYear {
                        Text(year)
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                    }
                    if let rating = movie.voteAverage, rating > 0 {
                        HStack(spacing: 2) {
                            Image(systemName: "star.fill")
                                .font(.system(size: 9))
                            Text(String(format: "%.1f", rating))
                                .font(.system(size: 11))
                        }
                        .foregroundColor(.orange)
                    }
                }
                if let overview = movie.overview, !overview.isEmpty {
                    Text(overview)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.tertiary)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(nsColor: .controlBackgroundColor))
        }
        .contentShape(Rectangle())
    }

    private func upMasterRow(_ up: BilibiliUPMaster) -> some View {
        HStack(spacing: 12) {
            // Avatar
            AsyncImage(url: up.avatarURL) { phase in
                switch phase {
                case .empty:
                    Circle()
                        .fill(Color.secondary.opacity(0.2))
                        .frame(width: 48, height: 48)
                case .success(let image):
                    image.resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 48, height: 48)
                        .clipShape(Circle())
                default:
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.secondary)
                }
            }

            VStack(alignment: .leading, spacing: 4) {
                Text(up.uname)
                    .font(.system(size: 15, weight: .semibold))
                HStack(spacing: 12) {
                    HStack(spacing: 3) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 10))
                        Text("\(up.fans)")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.secondary)

                    HStack(spacing: 3) {
                        Image(systemName: "play.rectangle.fill")
                            .font(.system(size: 10))
                        Text("\(up.archiveCount) 个视频")
                            .font(.system(size: 12))
                    }
                    .foregroundColor(.secondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .foregroundColor(.tertiary)
        }
        .padding(12)
        .background {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(nsColor: .controlBackgroundColor))
        }
        .contentShape(Rectangle())
    }
}
