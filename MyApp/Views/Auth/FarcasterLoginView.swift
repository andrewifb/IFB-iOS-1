//
//  FarcasterLoginView.swift
//  MyApp
//
//  Dedicated Farcaster/SIWN flow (e.g. for re-auth or “Add Farcaster” from settings).
//  Main entry for “Continue with Farcaster” is in LoginView; this view can be used
//  when you need a standalone Farcaster-only screen.
//

import SwiftUI
import AuthenticationServices

struct FarcasterLoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Image("FarcasterLogo")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 80, height: 80)
                Text("Connect Farcaster")
                    .font(.title2.bold())
                Text("Sign in with Neynar to use your Farcaster identity.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                Spacer()
                if authViewModel.isLoading {
                    ProgressView()
                } else {
                    Button {
                        let window = UIApplication.shared.connectedScenes
                            .compactMap { $0 as? UIWindowScene }
                            .flatMap { $0.windows }
                            .first { $0.isKeyWindow }
                        let anchor = window ?? ASPresentationAnchor()
                        Task {
                            await authViewModel.signInWithFarcaster(presentationAnchor: anchor)
                            if authViewModel.isLoggedIn {
                                dismiss()
                            }
                        }
                    } label: {
                        HStack {
                            Image("FarcasterLogo")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                            Text("Continue with Farcaster")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    }
                    .padding(.horizontal)
                }
                if let message = authViewModel.errorMessage {
                    Text(message)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }
                Spacer()
            }
            .padding()
            .navigationTitle("Farcaster")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        authViewModel.clearError()
                        dismiss()
                    }
                }
            }
        }
    }
}
