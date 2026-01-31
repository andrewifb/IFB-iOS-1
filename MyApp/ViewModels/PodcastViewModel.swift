//
//  PodcastViewModel.swift
//  MyApp
//

import Foundation
import SwiftUI

@MainActor
final class PodcastViewModel: ObservableObject {
    @Published var podcasts: [Podcast] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let apiService = APIService.shared

    func loadPodcasts() async {
        isLoading = true
        errorMessage = nil
        do {
            podcasts = try await apiService.fetchPodcasts()
        } catch {
            errorMessage = error.localizedDescription
            podcasts = []
        }
        isLoading = false
    }
}
