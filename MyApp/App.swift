//
//  App.swift
//  MyApp
//
//  Playlist/Podcast app with Farcaster + Email Auth
//

import SwiftUI
import FirebaseCore

@main
struct MyApp: App {
    @StateObject private var authViewModel = AuthViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authViewModel)
        }
    }
}

/// Root view: show tabs when logged in, login when not.
struct RootView: View {
    @EnvironmentObject var authViewModel: AuthViewModel

    var body: some View {
        Group {
            if authViewModel.isLoggedIn {
                MainTabView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authViewModel.isLoggedIn)
        .onOpenURL { url in
            guard url.scheme == "myapp", url.host == "premium" else { return }
            Task { await authViewModel.refreshUser() }
        }
    }
}

// MARK: - Previews (no Firebase – use preview AuthViewModel)
#if DEBUG
#Preview("Logged out") {
    RootView()
        .environmentObject(AuthViewModel(previewLoggedIn: false, previewUser: nil))
}

#Preview("Logged in") {
    RootView()
        .environmentObject(AuthViewModel(
            previewLoggedIn: true,
            previewUser: User(id: "1", displayName: "Alex", isPremium: false)
        ))
}
#endif
