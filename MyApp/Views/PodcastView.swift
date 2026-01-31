//
//  PodcastView.swift
//  MyApp
//

import SwiftUI

struct PodcastView: View {
    @StateObject private var viewModel = PodcastViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.podcasts.isEmpty && !viewModel.isLoading {
                    emptyState
                } else {
                    List {
                        ForEach(viewModel.podcasts) { podcast in
                            NavigationLink(value: podcast) {
                                PodcastRow(podcast: podcast)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Podcast")
            .navigationDestination(for: Podcast.self) { podcast in
                PodcastDetailView(podcast: podcast)
            }
            .refreshable {
                await viewModel.loadPodcasts()
            }
            .task {
                await viewModel.loadPodcasts()
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No podcasts",
            systemImage: "mic.fill",
            description: Text("Podcasts will appear here.")
        )
    }
}

struct PodcastRow: View {
    let podcast: Podcast

    var body: some View {
        HStack(spacing: 12) {
            if let urlString = podcast.artworkUrl, let url = URL(string: urlString) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    case .failure:
                        Image(systemName: "mic.fill")
                            .foregroundColor(.secondary)
                    case .empty:
                        ProgressView()
                    @unknown default:
                        EmptyView()
                    }
                }
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 56, height: 56)
                    .overlay {
                        Image(systemName: "mic.fill")
                            .foregroundColor(.secondary)
                    }
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(podcast.title)
                    .font(.headline)
                if let author = podcast.author {
                    Text(author)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 4)
        }
    }
}

struct PodcastDetailView: View {
    let podcast: Podcast
    @State private var episodes: [PodcastEpisode] = []
    @State private var loading = false

    var body: some View {
        List {
            Section {
                ForEach(episodes) { episode in
                    EpisodeRow(episode: episode)
                }
            } header: {
                Text("Episodes")
            }
        }
        .navigationTitle(podcast.title)
        .task {
            loading = true
            episodes = (try? await APIService.shared.fetchEpisodes(podcastId: podcast.id)) ?? []
            loading = false
        }
    }
}

struct EpisodeRow: View {
    let episode: PodcastEpisode

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(episode.title)
                .font(.subheadline.bold())
            if let duration = episode.duration {
                Text(formatDuration(duration))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }

    private func formatDuration(_ seconds: TimeInterval) -> String {
        let m = Int(seconds) / 60
        let s = Int(seconds) % 60
        return String(format: "%d:%02d", m, s)
    }
}
