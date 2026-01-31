export interface User {
  id: string
  email?: string
  fid?: number
  username?: string
  displayName?: string
  pfpUrl?: string
  isPremium: boolean
  authMethods: string[]
}

export interface Playlist {
  id: string
  title: string
  itemIds: string[]
  createdAt: string
  updatedAt: string
  ownerId: string
}

export interface Podcast {
  id: string
  title: string
  author?: string
  description?: string
  artworkUrl?: string
  feedUrl?: string
  episodeIds: string[]
}

export interface PodcastEpisode {
  id: string
  title: string
  podcastId: string
  description?: string
  duration?: number
  publishedAt?: string
  audioUrl?: string
  artworkUrl?: string
}

export function userDisplayLabel(u: User): string {
  return u.displayName ?? u.username ?? u.email ?? 'User'
}
