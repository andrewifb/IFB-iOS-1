import { useEffect, useState } from 'react'
import * as api from '../services/api'
import type { Podcast } from '../types'

export default function PodcastView() {
  const [podcasts, setPodcasts] = useState<Podcast[]>([])
  const [loading, setLoading] = useState(true)

  useEffect(() => {
    api.fetchPodcasts().then(setPodcasts).catch(() => setPodcasts([])).finally(() => setLoading(false))
  }, [])

  if (loading) {
    return (
      <div className="p-6 sm:p-8 flex items-center justify-center min-h-[200px]">
        <div className="animate-spin rounded-full h-8 w-8 border-2 border-purple-500 border-t-transparent" />
      </div>
    )
  }

  return (
    <div className="p-4 sm:px-6 sm:py-6 pb-20">
      <h1 className="text-xl font-bold text-gray-900 mb-4">Podcast</h1>
      {podcasts.length === 0 ? (
        <div className="text-center py-12 text-gray-500">
          <p className="text-lg mb-2">No podcasts</p>
          <p className="text-sm">Podcasts will appear here.</p>
        </div>
      ) : (
        <ul className="space-y-3">
          {podcasts.map((p) => (
            <li key={p.id} className="flex gap-3 p-4 rounded-xl bg-white border border-gray-200">
              {p.artworkUrl ? (
                <img src={p.artworkUrl} alt="" className="w-14 h-14 rounded-lg object-cover" />
              ) : (
                <div className="w-14 h-14 rounded-lg bg-gray-200 flex items-center justify-center text-2xl">🎙️</div>
              )}
              <div className="min-w-0 flex-1">
                <p className="font-medium text-gray-900 truncate">{p.title}</p>
                {p.author && <p className="text-sm text-gray-500">{p.author}</p>}
              </div>
            </li>
          ))}
        </ul>
      )}
    </div>
  )
}
