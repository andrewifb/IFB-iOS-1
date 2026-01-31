//
//  PremiumView.swift
//  MyApp
//
//  Premium tab: locked paywall (Stripe) unless user has paid. Substack-style layout.
//

import SwiftUI
import FirebaseAuth

struct PremiumView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var premiumVM = PremiumViewModel()

    private var isPremium: Bool {
        authViewModel.user?.isPremium ?? false
    }

    var body: some View {
        NavigationStack {
            Group {
                if isPremium {
                    unlockedContent
                } else {
                    lockedPaywall
                }
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.large)
            .onOpenURL(perform: handleStripeReturn)
            .task {
                await authViewModel.refreshUser()
            }
        }
    }

    // MARK: - Locked (paywall)

    private var lockedPaywall: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                // Category label
                Text("PREMIUM")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundStyle(.secondary)
                    .textCase(.uppercase)
                    .padding(.horizontal, 20)
                    .padding(.top, 24)

                // Title
                Text("Unlock the full experience")
                    .font(.title)
                    .fontWeight(.bold)
                    .padding(.horizontal, 20)
                    .padding(.top, 8)

                // Teaser content area (placeholder “article”)
                VStack(alignment: .leading, spacing: 12) {
                    Text("Premium gives you ad-free listening, offline downloads, and exclusive playlists and episodes.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(4)
                    Text("Beyond the paywall you'll find:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .padding(.top, 4)
                    VStack(alignment: .leading, spacing: 6) {
                        paywallBenefit("Ad-free listening")
                        paywallBenefit("Offline downloads")
                        paywallBenefit("Exclusive playlists")
                        paywallBenefit("Early access to new content")
                    }
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
                .padding(20)
                .padding(.top, 8)

                // Logo + CTA block (Substack-style)
                VStack(spacing: 16) {
                    Image(systemName: "star.fill")
                        .font(.system(size: 44))
                        .foregroundStyle(.orange.opacity(0.9))
                    Text("Continue with Premium")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Unlock Premium to access everything.")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 32)
                .padding(.horizontal, 20)

                // Unlock button (orange, lock icon)
                Button {
                    Task {
                        await startCheckout()
                    }
                } label: {
                    HStack(spacing: 10) {
                        if premiumVM.isCheckingOut {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        } else {
                            Image(systemName: "lock.fill")
                                .font(.body.weight(.semibold))
                            Text("Unlock Premium")
                                .fontWeight(.semibold)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(Color.orange)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .disabled(premiumVM.isCheckingOut)
                .padding(.horizontal, 20)
                .padding(.bottom, 24)

                if let message = premiumVM.errorMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 8)
                }
            }
        }
    }

    private func paywallBenefit(_ text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.caption)
                .foregroundStyle(.orange)
            Text(text)
        }
    }

    private func startCheckout() async {
        guard let user = authViewModel.user else { return }
        let token = try? await Auth.auth().currentUser?.getIDToken()
        await premiumVM.startCheckout(userId: user.id, idToken: token)
    }

    // MARK: - Unlocked (subscriber)

    private var unlockedContent: some View {
        List {
            Section {
                accountCard
            } header: {
                Text("Account")
            }

            Section {
                ForEach(PremiumBenefit.all, id: \.title) { benefit in
                    Label(benefit.title, systemImage: benefit.icon)
                        .foregroundStyle(.primary)
                }
            } header: {
                Text("Your benefits")
            }

            Section {
                Button {
                    Task {
                        await openBillingPortal()
                    }
                } label: {
                    HStack {
                        Label("Manage subscription", systemImage: "creditcard")
                        Spacer()
                        if premiumVM.isOpeningPortal {
                            ProgressView()
                                .scaleEffect(0.9)
                        }
                    }
                }
                .disabled(premiumVM.isOpeningPortal)
            } header: {
                Text("Subscription")
            }

            Section {
                Button(role: .destructive) {
                    authViewModel.signOut()
                } label: {
                    Label("Sign out", systemImage: "rectangle.portrait.and.arrow.right")
                }
            }
        }
    }

    private var accountCard: some View {
        HStack(spacing: 12) {
            if let user = authViewModel.user {
                profileImage(user: user)
                VStack(alignment: .leading, spacing: 2) {
                    Text(user.displayLabel)
                        .font(.headline)
                    HStack(spacing: 6) {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                        Text("Premium")
                            .font(.caption)
                            .foregroundStyle(.orange)
                    }
                }
                Spacer()
            }
        }
        .padding(.vertical, 4)
    }

    private func profileImage(user: User) -> some View {
        Group {
            if let pfp = user.pfpUrl, let url = URL(string: pfp) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image.resizable().scaledToFill()
                    default:
                        Image(systemName: "person.circle.fill")
                            .font(.title)
                            .foregroundStyle(.secondary)
                    }
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
            } else {
                Image(systemName: "person.circle.fill")
                    .font(.title)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private func openBillingPortal() async {
        guard let user = authViewModel.user else { return }
        let token = try? await Auth.auth().currentUser?.getIDToken()
        await premiumVM.openBillingPortal(userId: user.id, returnUrl: "myapp://premium", idToken: token)
    }

    // MARK: - Stripe return URL

    private func handleStripeReturn(_ url: URL) {
        guard url.scheme == "myapp", url.host == "premium" else { return }
        Task {
            await authViewModel.refreshUser()
        }
    }
}

private struct PremiumBenefit {
    let title: String
    let icon: String
    static let all: [PremiumBenefit] = [
        PremiumBenefit(title: "Ad-free listening", icon: "speaker.wave.2.fill"),
        PremiumBenefit(title: "Offline downloads", icon: "arrow.down.circle.fill"),
        PremiumBenefit(title: "Exclusive playlists", icon: "music.note.list"),
        PremiumBenefit(title: "Early access to new content", icon: "star.fill"),
    ]
}

// MARK: - Previews
#if DEBUG
#Preview("Premium – Locked") {
    PremiumView()
        .environmentObject(AuthViewModel(
            previewLoggedIn: true,
            previewUser: User(id: "preview", displayName: "Preview User", isPremium: false)
        ))
}

#Preview("Premium – Unlocked") {
    PremiumView()
        .environmentObject(AuthViewModel(
            previewLoggedIn: true,
            previewUser: User(id: "preview", displayName: "Preview User", isPremium: true)
        ))
}
#endif
