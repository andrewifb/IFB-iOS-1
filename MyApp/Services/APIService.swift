//
//  APIService.swift
//  MyApp
//
//  Backend API for playlists, podcasts, and account merge. Use Firebase Firestore or Supabase.
//

import Foundation

enum APIServiceError: LocalizedError {
    case invalidURL
    case noData
    case decoding(Error)
    case server(Int, String?)

    var errorDescription: String? {
        switch self {
        case .invalidURL: return "Invalid URL"
        case .noData: return "No response data"
        case .decoding(let e): return "Decode error: \(e.localizedDescription)"
        case .server(let code, let msg): return "Server \(code): \(msg ?? "Unknown")"
        }
    }
}

final class APIService {
    static let shared = APIService()

    /// Base URL for your backend (Firebase Cloud Functions, Supabase, or custom API).
    var baseURL: String {
        ProcessInfo.processInfo.environment["API_BASE_URL"] ?? "https://your-api.example.com"
    }

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        return URLSession(configuration: config)
    }()

    private init() {}

    // MARK: - User / account merge

    /// Merge Farcaster and email accounts for the same user (e.g. link fid to Firebase uid).
    func mergeAccounts(firebaseUid: String, fid: Int, signerUuid: String, idToken: String?) async throws {
        var components = URLComponents(string: "\(baseURL)/users/merge")!
        var request = URLRequest(url: components.url!)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = idToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let body: [String: Any] = [
            "firebase_uid": firebaseUid,
            "fid": fid,
            "signer_uuid": signerUuid
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (_, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { return }
        if http.statusCode >= 400 {
            throw APIServiceError.server(http.statusCode, nil)
        }
    }

    /// Fetch app user by Firebase UID or FID.
    func fetchUser(uid: String? = nil, fid: Int? = nil) async throws -> User? {
        var components = URLComponents(string: "\(baseURL)/users")!
        var items: [URLQueryItem] = []
        if let uid = uid { items.append(URLQueryItem(name: "uid", value: uid)) }
        if let fid = fid { items.append(URLQueryItem(name: "fid", value: String(fid))) }
        components.queryItems = items.isEmpty ? nil : items
        guard let url = components.url else { throw APIServiceError.invalidURL }
        let (data, response) = try await session.data(from: url)
        guard (response as? HTTPURLResponse)?.statusCode == 200 else { return nil }
        return try? JSONDecoder().decode(User.self, from: data)
    }

    // MARK: - Playlists

    func fetchPlaylists(ownerId: String) async throws -> [Playlist] {
        guard let url = URL(string: "\(baseURL)/playlists?owner_id=\(ownerId)") else {
            throw APIServiceError.invalidURL
        }
        let (data, _) = try await session.data(from: url)
        let list = try JSONDecoder().decode([Playlist].self, from: data)
        return list
    }

    func createPlaylist(title: String, ownerId: String) async throws -> Playlist {
        guard let url = URL(string: "\(baseURL)/playlists") else { throw APIServiceError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let body = ["title": title, "owner_id": ownerId]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, _) = try await session.data(for: request)
        return try JSONDecoder().decode(Playlist.self, from: data)
    }

    // MARK: - Podcasts

    func fetchPodcasts() async throws -> [Podcast] {
        guard let url = URL(string: "\(baseURL)/podcasts") else { throw APIServiceError.invalidURL }
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([Podcast].self, from: data)
    }

    func fetchEpisodes(podcastId: String) async throws -> [PodcastEpisode] {
        guard let url = URL(string: "\(baseURL)/podcasts/\(podcastId)/episodes") else {
            throw APIServiceError.invalidURL
        }
        let (data, _) = try await session.data(from: url)
        return try JSONDecoder().decode([PodcastEpisode].self, from: data)
    }

    // MARK: - Premium / Stripe

    /// Create a Stripe Checkout Session for Premium. Backend returns { "url": "https://checkout.stripe.com/..." }.
    /// success_url / cancel_url should deep-link back to the app (e.g. myapp://premium?session_id=...).
    func createPremiumCheckoutSession(userId: String, returnUrl: String, idToken: String?) async throws -> URL {
        guard let url = URL(string: "\(baseURL)/premium/checkout") else { throw APIServiceError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = idToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        let body: [String: Any] = [
            "user_id": userId,
            "return_url": returnUrl
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIServiceError.noData }
        if http.statusCode >= 400 {
            throw APIServiceError.server(http.statusCode, String(data: data, encoding: .utf8))
        }
        let decoded = try JSONDecoder().decode(StripeCheckoutResponse.self, from: data)
        guard let checkoutURL = URL(string: decoded.url) else { throw APIServiceError.invalidURL }
        return checkoutURL
    }

    /// Get Stripe Customer Billing Portal URL for managing subscription. Backend returns { "url": "https://..." }.
    func getStripeBillingPortalUrl(userId: String, returnUrl: String, idToken: String?) async throws -> URL {
        var components = URLComponents(string: "\(baseURL)/premium/portal")!
        components.queryItems = [URLQueryItem(name: "return_url", value: returnUrl)]
        guard let url = components.url else { throw APIServiceError.invalidURL }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = idToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONSerialization.data(withJSONObject: ["user_id": userId])
        let (data, response) = try await session.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw APIServiceError.noData }
        if http.statusCode >= 400 {
            throw APIServiceError.server(http.statusCode, String(data: data, encoding: .utf8))
        }
        let decoded = try JSONDecoder().decode(StripeCheckoutResponse.self, from: data)
        guard let portalURL = URL(string: decoded.url) else { throw APIServiceError.invalidURL }
        return portalURL
    }
}

private struct StripeCheckoutResponse: Codable {
    let url: String
}
