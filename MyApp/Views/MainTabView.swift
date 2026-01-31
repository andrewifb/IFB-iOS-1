//
//  MainTabView.swift
//  MyApp
//

import SwiftUI

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        TabView {
            PlaylistView()
                .tabItem {
                    Label("Playlist", systemImage: "music.note.list")
                }

            PodcastView()
                .tabItem {
                    Label("Podcast", systemImage: "mic.fill")
                }

            PremiumView()
                .tabItem {
                    Label("Premium", systemImage: "star.fill")
                }
        }
    }
}

// MARK: - Previews
#if DEBUG
#Preview("Main tabs") {
    MainTabView()
        .environmentObject(AuthViewModel(
            previewLoggedIn: true,
            previewUser: User(id: "preview", displayName: "Preview User", isPremium: false)
        ))
}
#endif
