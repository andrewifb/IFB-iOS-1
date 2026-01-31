//
//  Podcast.swift
//  MyApp
//

import Foundation

struct Podcast: Codable, Identifiable {
    let id: String
    var title: String
    var author: String?
    var description: String?
    var artworkUrl: String?
    var feedUrl: String?
    var episodeIds: [String]

    init(
        id: String,
        title: String,
        author: String? = nil,
        description: String? = nil,
        artworkUrl: String? = nil,
        feedUrl: String? = nil,
        episodeIds: [String] = []
    ) {
        self.id = id
        self.title = title
        self.author = author
        self.description = description
        self.artworkUrl = artworkUrl
        self.feedUrl = feedUrl
        self.episodeIds = episodeIds
    }
}

struct PodcastEpisode: Codable, Identifiable {
    let id: String
    var title: String
    var podcastId: String
    var description: String?
    var duration: TimeInterval?
    var publishedAt: Date?
    var audioUrl: String?
    var artworkUrl: String?
}
