//
//  Playlist.swift
//  MyApp
//

import Foundation

struct Playlist: Codable, Identifiable {
    let id: String
    var title: String
    var itemIds: [String]
    var createdAt: Date
    var updatedAt: Date
    var ownerId: String

    init(
        id: String,
        title: String,
        itemIds: [String] = [],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        ownerId: String
    ) {
        self.id = id
        self.title = title
        self.itemIds = itemIds
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.ownerId = ownerId
    }
}

struct PlaylistItem: Codable, Identifiable {
    let id: String
    var title: String
    var subtitle: String?
    var duration: TimeInterval?
    var artworkUrl: String?
    var sourceUrl: String?
}
