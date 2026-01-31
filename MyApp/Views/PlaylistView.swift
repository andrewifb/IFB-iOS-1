//
//  PlaylistView.swift
//  MyApp
//

import SwiftUI

struct PlaylistView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var viewModel = PlaylistViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if viewModel.playlists.isEmpty && !viewModel.isLoading {
                    emptyState
                } else {
                    List {
                        ForEach(viewModel.playlists) { playlist in
                            NavigationLink(value: playlist) {
                                PlaylistRow(playlist: playlist)
                            }
                        }
                        .onDelete(perform: viewModel.deletePlaylists)
                    }
                }
            }
            .navigationTitle("Playlist")
            .navigationDestination(for: Playlist.self) { playlist in
                PlaylistDetailView(playlist: playlist)
            }
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button {
                        viewModel.showCreatePlaylist = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                    }
                }
            }
            .refreshable {
                await viewModel.loadPlaylists()
            }
            .onAppear {
                viewModel.ownerId = authViewModel.user?.id
            }
            .onChange(of: authViewModel.user?.id) { _, newId in
                viewModel.ownerId = newId
                Task { await viewModel.loadPlaylists() }
            }
            .task {
                viewModel.ownerId = authViewModel.user?.id
                await viewModel.loadPlaylists()
            }
            .sheet(isPresented: $viewModel.showCreatePlaylist) {
                CreatePlaylistSheet(viewModel: viewModel)
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView(
            "No playlists",
            systemImage: "music.note.list",
            description: Text("Tap + to create a playlist.")
        )
    }
}

struct PlaylistRow: View {
    let playlist: Playlist

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(playlist.title)
                .font(.headline)
            Text("\(playlist.itemIds.count) items")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding(.vertical, 4)
    }
}

struct PlaylistDetailView: View {
    let playlist: Playlist

    var body: some View {
        List {
            Section {
                ForEach(playlist.itemIds, id: \.self) { id in
                    Text("Item \(id)")
                        .font(.subheadline)
                }
            } header: {
                Text("Tracks")
            }
        }
        .navigationTitle(playlist.title)
    }
}

struct CreatePlaylistSheet: View {
    @ObservedObject var viewModel: PlaylistViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""

    var body: some View {
        NavigationStack {
            Form {
                TextField("Playlist name", text: $title)
                    .textContentType(.none)
            }
            .navigationTitle("New playlist")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Create") {
                        Task {
                            await viewModel.createPlaylist(title: title)
                            if viewModel.createdPlaylist != nil {
                                dismiss()
                            }
                        }
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isCreating)
                }
            }
        }
        .presentationDetents([.medium])
    }
}
