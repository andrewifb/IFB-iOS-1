import { useEffect, useState } from 'react'
import { Navigate } from 'react-router-dom'
import { useAuth } from '../../contexts/AuthContext'
import EmailLoginView from './EmailLoginView'

const NEYNAR_CLIENT_ID = import.meta.env.VITE_NEYNAR_CLIENT_ID ?? ''
const DEMO = import.meta.env.VITE_DEMO === '1' || !import.meta.env.VITE_FIREBASE_PROJECT_ID

export default function LoginView() {
  const { isLoggedIn, isLoading, error } = useAuth()
  const [showEmail, setShowEmail] = useState(false)

  useEffect(() => {
    if (!NEYNAR_CLIENT_ID) return
    const script = document.createElement('script')
    script.src = 'https://neynarxyz.github.io/siwn/raw/1.2.0/index.js'
    script.async = true
    document.body.appendChild(script)
    return () => { script.remove() }
  }, [])

  if (isLoggedIn) return <Navigate to="/playlist" replace />
  if (isLoading) {
    return (
      <div className="min-h-screen flex items-center justify-center bg-gray-50">
        <div className="animate-spin rounded-full h-10 w-10 border-2 border-purple-500 border-t-transparent" />
      </div>
    )
  }

  return (
    <div className="min-h-screen flex flex-col items-center justify-center bg-gray-100 px-4 sm:px-8 py-8">
      <div className="w-full max-w-sm flex flex-col items-center gap-6 mx-auto">
        <div className="w-20 h-20 rounded-2xl bg-purple-100 flex items-center justify-center text-3xl">🎵</div>
        <h1 className="text-2xl font-bold text-gray-900">Welcome</h1>
        <div className="w-full flex flex-col gap-3">
          {NEYNAR_CLIENT_ID ? (
            <div
              className="neynar_signin min-h-[52px] flex items-center justify-center"
              data-client_id={NEYNAR_CLIENT_ID}
              data-success-callback="onSignInSuccess"
              data-theme="dark"
            />
          ) : (
            <button
              type="button"
              className="w-full flex items-center justify-center gap-2 py-4 px-4 rounded-xl bg-purple-600 text-white font-semibold hover:bg-purple-700"
            >
              Continue with Farcaster (set VITE_NEYNAR_CLIENT_ID)
            </button>
          )}
          <button
            type="button"
            onClick={() => setShowEmail(true)}
            className="w-full flex items-center justify-center gap-2 py-4 px-4 rounded-xl bg-gray-200 text-gray-800 font-medium hover:bg-gray-300"
          >
            <span>✉️</span>
            <span>Sign in with Email</span>
          </button>
          {DEMO && (
            <p className="text-xs text-gray-500 text-center mt-2">
              Demo mode: sign in with any email/password to continue.
            </p>
          )}
        </div>
        {error && <p className="text-sm text-red-600 text-center">{error}</p>}
      </div>
      {showEmail && (
        <div className="fixed inset-0 z-10 bg-black/40 flex items-center justify-center p-4">
          <div className="bg-white rounded-2xl shadow-xl w-full max-w-md overflow-hidden">
            <EmailLoginView onClose={() => setShowEmail(false)} />
          </div>
        </div>
      )}
    </div>
  )
}
