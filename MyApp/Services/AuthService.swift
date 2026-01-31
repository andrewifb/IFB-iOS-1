//
//  AuthService.swift
//  MyApp
//
//  Firebase Auth + Farcaster (Sign In With Neynar) auth.
//

import Foundation
import FirebaseAuth
import AuthenticationServices

// MARK: - Farcaster SIWN callback data (matches Neynar SIWN response)
struct FarcasterSignInResult {
    let signerUuid: String
    let fid: Int
    let user: NeynarUser?
}

struct NeynarUser: Codable {
    let fid: Int?
    let username: String?
    let displayName: String?
    let pfpUrl: String?
    let custodyAddress: String?
}

enum AuthServiceError: LocalizedError {
    case noAuthURL
    case invalidCallbackURL
    case missingSignerUuid
    case missingFid
    case firebaseError(Error)

    var errorDescription: String? {
        switch self {
        case .noAuthURL: return "Could not get Farcaster auth URL"
        case .invalidCallbackURL: return "Invalid callback from Farcaster"
        case .missingSignerUuid: return "Missing signer in response"
        case .missingFid: return "Missing Farcaster ID in response"
        case .firebaseError(let e): return e.localizedDescription
        }
    }
}

final class AuthService {
    static let shared = AuthService()

    /// URL scheme for SIWN redirect (e.g. myapp://auth/farcaster). Set in Neynar Developer Portal as authorized origin/redirect.
    static let farcasterRedirectScheme = "myapp"
    static let farcasterRedirectPath = "auth/farcaster"

    /// Backend base URL that provides GET /get-auth-url (returns { url: "https://..." }) for SIWN. Replace with your server.
    var siwnBackendBaseURL: String {
        ProcessInfo.processInfo.environment["SIWN_BACKEND_URL"] ?? "https://your-backend.example.com"
    }

    private let keychain = KeychainService.shared

    private init() {}

    // MARK: - Firebase (Email)

    func signInWithEmail(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await Auth.auth().signIn(withEmail: email, password: password)
        return result.user
    }

    func signUpWithEmail(email: String, password: String) async throws -> FirebaseAuth.User {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        return result.user
    }

    func signOutFirebase() throws {
        try Auth.auth().signOut()
    }

    func currentFirebaseUser() -> FirebaseAuth.User? {
        Auth.auth().currentUser
    }

    // MARK: - Farcaster (Sign In With Neynar)

    /// Fetches SIWN authorization URL from your backend, then opens it in ASWebAuthenticationSession.
    /// Backend should call Neynar's fetchAuthorizationUrl with your client ID and redirect URL.
    func signInWithFarcaster(presentationAnchor: ASPresentationAnchor) async throws -> FarcasterSignInResult {
        let redirectURL = URL(string: "\(Self.farcasterRedirectScheme)://\(Self.farcasterRedirectPath)")!
        let authURL = try await fetchSIWNAuthorizationURL(redirectURL: redirectURL)

        let callbackURL = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<URL, Error>) in
            let session = ASWebAuthenticationSession(
                url: authURL,
                callbackURLScheme: Self.farcasterRedirectScheme
            ) { url, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }
                guard let url = url else {
                    continuation.resume(throwing: AuthServiceError.invalidCallbackURL)
                    return
                }
                continuation.resume(returning: url)
            }
            session.presentationContextProvider = PresentationContextProvider(anchor: presentationAnchor)
            session.prefersEphemeralWebBrowserSession = false
            session.start()
        }

        return try parseSIWNCallback(url: callbackURL)
    }

    /// GET your-backend/get-auth-url?redirect_url=... → { "url": "https://app.neynar.com/..." }
    private func fetchSIWNAuthorizationURL(redirectURL: URL) async throws -> URL {
        var components = URLComponents(string: "\(siwnBackendBaseURL)/get-auth-url")!
        components.queryItems = [URLQueryItem(name: "redirect_url", value: redirectURL.absoluteString)]
        guard let url = components.url else { throw AuthServiceError.noAuthURL }

        let (data, _) = try await URLSession.shared.data(from: url)
        let decoded = try JSONDecoder().decode(SIWNAuthURLResponse.self, from: data)
        guard let authURL = URL(string: decoded.url) else { throw AuthServiceError.noAuthURL }
        return authURL
    }

    private func parseSIWNCallback(url: URL) throws -> FarcasterSignInResult {
        // Neynar may return params in query (?...) or fragment (#...)
        var params: [String: String] = [:]
        if let components = URLComponents(url: url, resolvingAgainstBaseURL: false) {
            if let items = components.queryItems {
                params.merge(Dictionary(uniqueKeysWithValues: items.map { ($0.name, $0.value ?? "") }), uniquingKeysWith: { $1 })
            }
            if let fragment = components.fragment, !fragment.isEmpty {
                let fragmentParams = parseQueryString(fragment)
                params.merge(fragmentParams, uniquingKeysWith: { $1 })
            }
        }
        if params.isEmpty { throw AuthServiceError.invalidCallbackURL }
        guard let signerUuid = params["signer_uuid"], !signerUuid.isEmpty else {
            throw AuthServiceError.missingSignerUuid
        }
        guard let fidStr = params["fid"], let fid = Int(fidStr) else {
            throw AuthServiceError.missingFid
        }
        var neynarUser: NeynarUser?
        if let userJson = params["user"], let data = userJson.data(using: .utf8) {
            neynarUser = try? JSONDecoder().decode(NeynarUser.self, from: data)
        }
        return FarcasterSignInResult(signerUuid: signerUuid, fid: fid, user: neynarUser)
    }

    private func parseQueryString(_ query: String) -> [String: String] {
        query.split(separator: "&").reduce(into: [String: String]()) { acc, pair in
            let parts = pair.split(separator: "=", maxSplits: 1)
            if parts.count == 2 {
                let key = String(parts[0]).removingPercentEncoding ?? String(parts[0])
                let value = String(parts[1]).removingPercentEncoding ?? String(parts[1])
                acc[key] = value
            }
        }
    }

    func saveFarcasterCredentials(signerUuid: String, fid: Int, user: NeynarUser?) {
        keychain.set(signerUuid, forKey: KeychainKeys.signerUuid)
        keychain.set(String(fid), forKey: KeychainKeys.fid)
        if let user = user {
            keychain.setJSON(user, forKey: KeychainKeys.neynarUser)
        }
    }

    func getFarcasterSignerUuid() -> String? {
        keychain.string(forKey: KeychainKeys.signerUuid)
    }

    func getFarcasterFid() -> Int? {
        keychain.string(forKey: KeychainKeys.fid).flatMap(Int.init)
    }

    func getStoredNeynarUser() -> NeynarUser? {
        keychain.json(forKey: KeychainKeys.neynarUser)
    }

    func clearFarcasterCredentials() {
        keychain.remove(key: KeychainKeys.signerUuid)
        keychain.remove(key: KeychainKeys.fid)
        keychain.remove(key: KeychainKeys.neynarUser)
    }

    func signOut() {
        try? signOutFirebase()
        clearFarcasterCredentials()
    }
}

private struct SIWNAuthURLResponse: Codable {
    let url: String
}

private struct KeychainKeys {
    static let signerUuid = "farcaster_signer_uuid"
    static let fid = "farcaster_fid"
    static let neynarUser = "farcaster_neynar_user"
}

private final class PresentationContextProvider: NSObject, ASWebAuthenticationPresentationContextProviding {
    let anchor: ASPresentationAnchor
    init(anchor: ASPresentationAnchor) { self.anchor = anchor }
    func presentationAnchor(for session: ASWebAuthenticationSession) -> ASPresentationAnchor { anchor }
}
