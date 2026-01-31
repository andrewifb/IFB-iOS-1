//
//  User.swift
//  MyApp
//

import Foundation

struct User: Codable, Identifiable, Equatable {
    let id: String
    var email: String?
    var fid: Int?           // Farcaster ID
    var username: String?   // Farcaster username (e.g. dwr.eth)
    var displayName: String?
    var pfpUrl: String?
    var isPremium: Bool
    var authMethods: [String]  // ["email", "farcaster"]

    init(
        id: String,
        email: String? = nil,
        fid: Int? = nil,
        username: String? = nil,
        displayName: String? = nil,
        pfpUrl: String? = nil,
        isPremium: Bool = false,
        authMethods: [String] = []
    ) {
        self.id = id
        self.email = email
        self.fid = fid
        self.username = username
        self.displayName = displayName
        self.pfpUrl = pfpUrl
        self.isPremium = isPremium
        self.authMethods = authMethods
    }

    /// Display name for UI: displayName, username, or email
    var displayLabel: String {
        displayName ?? username ?? email ?? "User"
    }
}
