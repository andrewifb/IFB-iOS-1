import { useParams, useLocation, Link } from 'react-router-dom'
import { useEffect, useState } from 'react'
import { useAuth } from '../contexts/AuthContext'
import * as api from '../services/api'
import type { Playlist } from '../types'

export default function PlaylistDetailView() {
  const { id } = useParams<{ id: string }>()
  const location = useLocation()
  const { user } = useAuth()
  const statePlaylist = (location.state as { playlist?: Playlist })?.playlist
  const [playlist, setPlaylist] = useState<Playlist | null>(statePlaylist ?? null)
  const [loading, setLoading] = useState(!statePlaylist)

  useEffect(() => {
    if (statePlaylist || !id || !user?.id) return
    api.fetchPlaylists(user.id).then((list) => {
      setPlaylist(list.find((x) => x.id === id) ?? null)
    }).catch(() => setPlaylist(null)).finally(() => setLoading(false))
  }, [id, user?.id, statePlaylist])

  if (loading) {
    return (
      <div className="p-6 flex items-center justify-center min-h-[200px]">
        <div className="animate-spin rounded-full h-8 w-8 border-2 border-purple-500 border-t-transparent" />
      </div>
    )
  }

  if (!playlist) {
    return (
      <div className="p-6">
        <Link to="/playlist" className="text-purple-600 hover:underline">← Back to Playlist</Link>
        <p className="mt-4 text-gray-500">Playlist not found.</p>
      </div>
    )
  }

  return (
    <div className="p-4 sm:px-6 sm:py-6 pb-20">
      <Link to="/playlist" className="text-sm text-purple-600 hover:underline mb-4 inline-block">← Playlist</Link>
      <h1 className="text-xl font-bold text-gray-900 mb-2">{playlist.title}</h1>
      <p className="text-sm text-gray-500 mb-4">{playlist.itemIds.length} items</p>
      <ul className="space-y-2">
        {playlist.itemIds.length === 0 ? (
          <li className="text-gray-500 text-sm">No items yet.</li>
        ) : (
          playlist.itemIds.map((itemId) => (
            <li key={itemId} className="p-3 rounded-lg bg-white border border-gray-200 text-gray-700">
              Item {itemId}
            </li>
          ))
        )}
      </ul>
    </div>
  )
}
