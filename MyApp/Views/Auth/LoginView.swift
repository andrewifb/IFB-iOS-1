//
//  LoginView.swift
//  MyApp
//

import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var showEmailLogin = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            appLogo
            welcomeText
            Spacer()
            buttons
            Spacer()
        }
        .padding(.horizontal, 32)
        .sheet(isPresented: $showEmailLogin) {
            EmailLoginView()
        }
    }

    private var appLogo: some View {
        Image("AppLogo")
            .resizable()
            .scaledToFit()
            .frame(width: 100, height: 100)
            .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var welcomeText: some View {
        Text("Welcome")
            .font(.largeTitle.bold())
    }

    private var buttons: some View {
        VStack(spacing: 16) {
            if authViewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.2)
                    .padding()
            } else {
                farcasterButton
                emailButton
            }
            if let message = authViewModel.errorMessage {
                Text(message)
                    .font(.caption)
                    .foregroundColor(.red)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }
        }
    }

    private var farcasterButton: some View {
        Button {
            guard let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .flatMap(\.windows)
                .first(where: { $0.isKeyWindow }) else { return }
            Task {
                await authViewModel.signInWithFarcaster(presentationAnchor: window)
            }
        } label: {
            HStack(spacing: 12) {
                Image("FarcasterLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                Text("Continue with Farcaster")
                    .fontWeight(.semibold)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.purple)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .disabled(authViewModel.isLoading)
    }

    private var emailButton: some View {
        Button {
            showEmailLogin = true
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "envelope.fill")
                Text("Sign in with Email")
                    .fontWeight(.medium)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(Color.gray.opacity(0.2))
            .foregroundColor(.primary)
            .cornerRadius(12)
        }
        .buttonStyle(.plain)
        .disabled(authViewModel.isLoading)
    }
}

// MARK: - Previews
#if DEBUG
#Preview("Login") {
    LoginView()
        .environmentObject(AuthViewModel(previewLoggedIn: false, previewUser: nil))
}
#endif
