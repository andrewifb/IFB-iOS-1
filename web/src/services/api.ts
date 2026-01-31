import type { User, Playlist, Podcast, PodcastEpisode } from '../types'

const baseURL = import.meta.env.VITE_API_BASE_URL ?? ''
const hasBackend = baseURL.length > 0

async function request<T>(
  path: string,
  options: RequestInit & { token?: string } = {}
): Promise<T> {
  const { token, ...init } = options
  const headers: HeadersInit = {
    'Content-Type': 'application/json',
    ...(init.headers as Record<string, string>),
  }
  if (token) (headers as Record<string, string>)['Authorization'] = `Bearer ${token}`
  const res = await fetch(`${baseURL}${path}`, { ...init, headers })
  if (!res.ok) throw new Error(await res.text().catch(() => res.statusText))
  const text = await res.text()
  return (text ? JSON.parse(text) : null) as T
}

export async function fetchUser(uid?: string, fid?: number): Promise<User | null> {
  if (!hasBackend) return null
  const params = new URLSearchParams()
  if (uid) params.set('uid', uid)
  if (fid != null) params.set('fid', String(fid))
  const q = params.toString()
  return request<User | null>(`/users${q ? `?${q}` : ''}`)
}

export async function mergeAccounts(
  firebaseUid: string,
  fid: number,
  signerUuid: string,
  token?: string
): Promise<void> {
  if (!hasBackend) return
  await request('/users/merge', {
    method: 'POST',
    token,
    body: JSON.stringify({ firebase_uid: firebaseUid, fid, signer_uuid: signerUuid }),
  })
}

export async function fetchPlaylists(ownerId: string): Promise<Playlist[]> {
  if (!hasBackend) return []
  return request<Playlist[]>(`/playlists?owner_id=${encodeURIComponent(ownerId)}`)
}

export async function createPlaylist(title: string, ownerId: string): Promise<Playlist> {
  if (!hasBackend) {
    return { id: `local_${Date.now()}`, title, itemIds: [], createdAt: new Date().toISOString(), updatedAt: new Date().toISOString(), ownerId }
  }
  return request<Playlist>('/playlists', {
    method: 'POST',
    body: JSON.stringify({ title, owner_id: ownerId }),
  })
}

export async function fetchPodcasts(): Promise<Podcast[]> {
  if (!hasBackend) return []
  return request<Podcast[]>('/podcasts')
}

export async function fetchEpisodes(podcastId: string): Promise<PodcastEpisode[]> {
  if (!hasBackend) return []
  return request<PodcastEpisode[]>(`/podcasts/${podcastId}/episodes`)
}

export async function createCheckoutSession(userId: string, returnUrl: string, token?: string): Promise<{ url: string }> {
  if (!hasBackend) throw new Error('Configure VITE_API_BASE_URL and a Stripe checkout backend to enable Premium.')
  return request<{ url: string }>('/premium/checkout', {
    method: 'POST',
    token,
    body: JSON.stringify({ user_id: userId, return_url: returnUrl }),
  })
}

export async function getBillingPortalUrl(userId: string, returnUrl: string, token?: string): Promise<{ url: string }> {
  if (!hasBackend) throw new Error('Configure VITE_API_BASE_URL and a Stripe portal backend to manage subscription.')
  return request<{ url: string }>(`/premium/portal?return_url=${encodeURIComponent(returnUrl)}`, {
    method: 'POST',
    token,
    body: JSON.stringify({ user_id: userId }),
  })
}
