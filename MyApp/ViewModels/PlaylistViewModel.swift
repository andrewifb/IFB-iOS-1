//
//  PlaylistViewModel.swift
//  MyApp
//

import Foundation
import SwiftUI

@MainActor
final class PlaylistViewModel: ObservableObject {
    @Published var playlists: [Playlist] = []
    @Published var isLoading = false
    @Published var isCreating = false
    @Published var showCreatePlaylist = false
    @Published var createdPlaylist: Playlist?
    @Published var errorMessage: String?

    private let apiService = APIService.shared

    /// Set from view: authViewModel.user?.id (or "fid_\(fid)" for Farcaster-only).
    var ownerId: String?

    func loadPlaylists() async {
        guard let ownerId = ownerId else {
            playlists = []
            return
        }
        isLoading = true
        errorMessage = nil
        do {
            playlists = try await apiService.fetchPlaylists(ownerId: ownerId)
        } catch {
            errorMessage = error.localizedDescription
            playlists = []
        }
        isLoading = false
    }

    func createPlaylist(title: String) async {
        guard let ownerId = ownerId else { return }
        let trimmed = title.trimmingCharacters(in: .whitespaces)
        guard !trimmed.isEmpty else { return }
        isCreating = true
        errorMessage = nil
        createdPlaylist = nil
        do {
            let playlist = try await apiService.createPlaylist(title: trimmed, ownerId: ownerId)
            createdPlaylist = playlist
            playlists.insert(playlist, at: 0)
        } catch {
            errorMessage = error.localizedDescription
        }
        isCreating = false
    }

    func deletePlaylists(at offsets: IndexSet) {
        // TODO: call API to delete; for now remove locally
        playlists.remove(atOffsets: offsets)
    }
}
