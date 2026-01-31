//
//  AuthViewModel.swift
//  MyApp
//
//  Handles Firebase + Farcaster auth state and account merge.
//

import Foundation
import SwiftUI
import FirebaseAuth
import AuthenticationServices

@MainActor
final class AuthViewModel: ObservableObject {
    @Published var isLoggedIn = false
    @Published var user: User?
    @Published var authMethod: AuthMethod?
    @Published var isLoading = false
    @Published var errorMessage: String?

    enum AuthMethod: String, CaseIterable {
        case farcaster
        case email
    }

    private let authService = AuthService.shared
    private let apiService = APIService.shared

    init() {
        checkAuthState()
    }

    /// Use for SwiftUI Previews only; skips Firebase/Farcaster.
    init(previewLoggedIn: Bool, previewUser: User? = nil) {
        isLoggedIn = previewLoggedIn
        user = previewUser
        authMethod = previewUser != nil ? .email : nil
    }

    func checkAuthState() {
        // 1. Firebase (email)
        if let firebaseUser = authService.currentFirebaseUser() {
            isLoggedIn = true
            authMethod = .email
            loadUserFromFirebase(firebaseUser)
            return
        }
        // 2. Farcaster (SIWN)
        if authService.getFarcasterSignerUuid() != nil, let fid = authService.getFarcasterFid() {
            isLoggedIn = true
            authMethod = .farcaster
            loadUserFromFarcaster(fid: fid)
            return
        }
        isLoggedIn = false
        user = nil
        authMethod = nil
    }

    private func loadUserFromFirebase(_ firebaseUser: FirebaseAuth.User) {
        var methods = [AuthMethod.email.rawValue]
        if authService.getFarcasterSignerUuid() != nil {
            methods.append(AuthMethod.farcaster.rawValue)
        }
        user = User(
            id: firebaseUser.uid,
            email: firebaseUser.email,
            fid: authService.getFarcasterFid(),
            username: authService.getStoredNeynarUser()?.username,
            displayName: firebaseUser.displayName ?? authService.getStoredNeynarUser()?.displayName,
            pfpUrl: authService.getStoredNeynarUser()?.pfpUrl,
            isPremium: false,
            authMethods: methods
        )
    }

    private func loadUserFromFarcaster(fid: Int) {
        let neynar = authService.getStoredNeynarUser()
        user = User(
            id: "fid_\(fid)",
            email: nil,
            fid: fid,
            username: neynar?.username,
            displayName: neynar?.displayName,
            pfpUrl: neynar?.pfpUrl,
            isPremium: false,
            authMethods: [AuthMethod.farcaster.rawValue]
        )
    }

    // MARK: - Email Auth

    func signInWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let firebaseUser = try await authService.signInWithEmail(email: email, password: password)
            isLoggedIn = true
            authMethod = .email
            loadUserFromFirebase(firebaseUser)
            await mergeFarcasterIfStored(firebaseUid: firebaseUser.uid)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func signUpWithEmail(email: String, password: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let firebaseUser = try await authService.signUpWithEmail(email: email, password: password)
            isLoggedIn = true
            authMethod = .email
            loadUserFromFirebase(firebaseUser)
            await mergeFarcasterIfStored(firebaseUid: firebaseUser.uid)
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    /// If user previously signed in with Farcaster, link that to this Firebase account.
    private func mergeFarcasterIfStored(firebaseUid: String) async {
        guard let signerUuid = authService.getFarcasterSignerUuid(),
              let fid = authService.getFarcasterFid() else { return }
        let token = try? await Auth.auth().currentUser?.getIDToken()
        try? await apiService.mergeAccounts(
            firebaseUid: firebaseUid,
            fid: fid,
            signerUuid: signerUuid,
            idToken: token
        )
        loadUserFromFirebase(Auth.auth().currentUser!)
    }

    // MARK: - Farcaster Auth (Sign In With Neynar)

    /// Call from a view that can provide the window (presentation anchor).
    func signInWithFarcaster(presentationAnchor: ASPresentationAnchor) async {
        isLoading = true
        errorMessage = nil
        do {
            let result = try await authService.signInWithFarcaster(presentationAnchor: presentationAnchor)
            authService.saveFarcasterCredentials(
                signerUuid: result.signerUuid,
                fid: result.fid,
                user: result.user
            )
            isLoggedIn = true
            authMethod = .farcaster
            loadUserFromFarcaster(fid: result.fid)
            if let firebaseUser = authService.currentFirebaseUser() {
                await mergeFarcasterIfStored(firebaseUid: firebaseUser.uid)
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }

    func signOut() {
        authService.signOut()
        isLoggedIn = false
        user = nil
        authMethod = nil
    }

    func clearError() {
        errorMessage = nil
    }

    /// Refresh user from backend (e.g. after Stripe checkout) so isPremium is up to date.
    func refreshUser() async {
        guard let user = user else { return }
        let uid: String? = user.id.hasPrefix("fid_") ? nil : user.id
        let fid: Int? = user.id.hasPrefix("fid_") ? user.fid : user.fid
        guard let apiUser = try? await apiService.fetchUser(uid: uid, fid: fid) else { return }
        self.user = apiUser
    }
}
