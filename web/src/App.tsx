import { useEffect } from 'react'
import { BrowserRouter, Navigate, Route, Routes, useLocation } from 'react-router-dom'
import { useAuth } from './contexts/AuthContext'
import Layout from './views/Layout'
import LoginView from './views/auth/LoginView'
import PlaylistView from './views/PlaylistView'
import PlaylistDetailView from './views/PlaylistDetailView'
import PodcastView from './views/PodcastView'
import PremiumView from './views/PremiumView'

function RequireAuth({ children }: { children: React.ReactNode }) {
  const { isLoggedIn, isLoading } = useAuth()
  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-100">
        <div className="animate-spin rounded-full h-10 w-10 border-2 border-purple-500 border-t-transparent" />
      </div>
    )
  }
  if (!isLoggedIn) return <Navigate to="/login" replace />
  return <>{children}</>
}

function HandleStripeReturn() {
  const location = useLocation()
  const { refreshUser } = useAuth()
  useEffect(() => {
    const params = new URLSearchParams(location.search)
    if (params.get('session_id') || location.pathname === '/premium') {
      refreshUser()
    }
  }, [location, refreshUser])
  return null
}

export default function App() {
  return (
    <BrowserRouter>
      <HandleStripeReturn />
      <Routes>
        <Route path="/login" element={<LoginView />} />
        <Route
          path="/"
          element={
            <RequireAuth>
              <Layout />
            </RequireAuth>
          }
        >
          <Route index element={<Navigate to="/playlist" replace />} />
          <Route path="playlist" element={<PlaylistView />} />
          <Route path="playlist/:id" element={<PlaylistDetailView />} />
          <Route path="podcast" element={<PodcastView />} />
          <Route path="premium" element={<PremiumView />} />
        </Route>
        <Route path="*" element={<Navigate to="/" replace />} />
      </Routes>
    </BrowserRouter>
  )
}
