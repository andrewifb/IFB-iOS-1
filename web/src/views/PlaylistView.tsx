import { useEffect, useState } from 'react'
import { Link } from 'react-router-dom'
import { useAuth } from '../contexts/AuthContext'
import * as api from '../services/api'
import type { Playlist } from '../types'

export default function PlaylistView() {
  const { user } = useAuth()
  const [playlists, setPlaylists] = useState<Playlist[]>([])
  const [loading, setLoading] = useState(true)
  const [showCreate, setShowCreate] = useState(false)
  const [newTitle, setNewTitle] = useState('')
  const [creating, setCreating] = useState(false)

  const ownerId = user?.id ?? ''

  useEffect(() => {
    if (!ownerId) return
    api.fetchPlaylists(ownerId).then(setPlaylists).catch(() => setPlaylists([])).finally(() => setLoading(false))
  }, [ownerId])

  const handleCreate = async (e: React.FormEvent) => {
    e.preventDefault()
    if (!ownerId || !newTitle.trim() || creating) return
    setCreating(true)
    try {
      const p = await api.createPlaylist(newTitle.trim(), ownerId)
      setPlaylists((prev) => [p, ...prev])
      setNewTitle('')
      setShowCreate(false)
    } catch {
      // ignore
    } finally {
      setCreating(false)
    }
  }

  if (loading) {
    return (
      <div className="p-6 sm:p-8 flex items-center justify-center min-h-[200px]">
        <div className="animate-spin rounded-full h-8 w-8 border-2 border-purple-500 border-t-transparent" />
      </div>
    )
  }

  return (
    <div className="p-4 sm:px-6 sm:py-6 pb-20">
      <div className="flex items-center justify-between mb-4">
        <h1 className="text-xl font-bold text-gray-900">Playlist</h1>
        <button
          type="button"
          onClick={() => setShowCreate(true)}
          className="p-2 rounded-full bg-purple-100 text-purple-600 hover:bg-purple-200"
        >
          +
        </button>
      </div>
      {playlists.length === 0 && !showCreate ? (
        <div className="text-center py-12 text-gray-500">
          <p className="text-lg mb-2">No playlists</p>
          <p className="text-sm">Tap + to create one.</p>
        </div>
      ) : (
        <ul className="space-y-2">
          {playlists.map((p) => (
            <li key={p.id}>
              <Link
                to={`/playlist/${p.id}`}
                state={{ playlist: p }}
                className="block p-4 rounded-xl bg-white border border-gray-200 hover:border-purple-200"
              >
                <p className="font-medium text-gray-900">{p.title}</p>
                <p className="text-sm text-gray-500">{p.itemIds.length} items</p>
              </Link>
            </li>
          ))}
        </ul>
      )}
      {showCreate && (
        <form onSubmit={handleCreate} className="mt-4 p-4 rounded-xl bg-white border border-gray-200">
          <input
            type="text"
            value={newTitle}
            onChange={(e) => setNewTitle(e.target.value)}
            placeholder="Playlist name"
            className="w-full px-3 py-2 border border-gray-300 rounded-lg mb-3 focus:ring-2 focus:ring-purple-500"
          />
          <div className="flex gap-2">
            <button
              type="button"
              onClick={() => { setShowCreate(false); setNewTitle(''); }}
              className="flex-1 py-2 rounded-lg border border-gray-300 text-gray-700"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={!newTitle.trim() || creating}
              className="flex-1 py-2 rounded-lg bg-purple-600 text-white font-medium disabled:opacity-50"
            >
              {creating ? '…' : 'Create'}
            </button>
          </div>
        </form>
      )}
    </div>
  )
}
