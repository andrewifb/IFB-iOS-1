import { useEffect, useState } from 'react'
import { useAuth } from '../contexts/AuthContext'
import { userDisplayLabel } from '../types'
import * as api from '../services/api'

const benefits = [
  { title: 'Ad-free listening', icon: '🔇' },
  { title: 'Offline downloads', icon: '⬇️' },
  { title: 'Exclusive playlists', icon: '🎵' },
  { title: 'Early access to new content', icon: '⭐' },
]

export default function PremiumView() {
  const { user, refreshUser, signOut } = useAuth()
  const [checkoutLoading, setCheckoutLoading] = useState(false)
  const [portalLoading, setPortalLoading] = useState(false)
  const [error, setError] = useState<string | null>(null)

  const isPremium = user?.isPremium ?? false

  useEffect(() => {
    refreshUser()
  }, [refreshUser])

  useEffect(() => {
    const params = new URLSearchParams(window.location.search)
    if (params.get('session_id')) refreshUser()
  }, [])

  const handleCheckout = async () => {
    if (!user || checkoutLoading) return
    setError(null)
    setCheckoutLoading(true)
    try {
      const returnUrl = `${window.location.origin}/premium?session_id={CHECKOUT_SESSION_ID}`
      const token = undefined // add Firebase idToken if your API requires it
      const { url } = await api.createCheckoutSession(user.id, returnUrl, token)
      window.location.href = url
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Checkout failed')
    } finally {
      setCheckoutLoading(false)
    }
  }

  const handlePortal = async () => {
    if (!user || portalLoading) return
    setError(null)
    setPortalLoading(true)
    try {
      const returnUrl = `${window.location.origin}/premium`
      const token = undefined
      const { url } = await api.getBillingPortalUrl(user.id, returnUrl, token)
      window.location.href = url
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Failed to open portal')
    } finally {
      setPortalLoading(false)
    }
  }

  if (isPremium) {
    return (
      <div className="p-4 sm:px-6 sm:py-6 pb-20">
        <h1 className="text-xl font-bold text-gray-900 mb-4">Premium</h1>
        <div className="rounded-xl bg-white border border-gray-200 p-4 mb-4">
          <div className="flex items-center gap-3">
            {user?.pfpUrl ? (
              <img src={user.pfpUrl} alt="" className="w-12 h-12 rounded-full object-cover" />
            ) : (
              <div className="w-12 h-12 rounded-full bg-gray-200 flex items-center justify-center text-xl">👤</div>
            )}
            <div>
              <p className="font-medium text-gray-900">{user ? userDisplayLabel(user) : 'User'}</p>
              <p className="text-sm text-orange-600 font-medium">Premium</p>
            </div>
          </div>
        </div>
        <section className="mb-4">
          <h2 className="text-sm font-semibold text-gray-500 uppercase mb-2">Your benefits</h2>
          <ul className="rounded-xl bg-white border border-gray-200 divide-y divide-gray-100">
            {benefits.map((b) => (
              <li key={b.title} className="flex items-center gap-3 px-4 py-3">
                <span>{b.icon}</span>
                <span className="text-gray-900">{b.title}</span>
              </li>
            ))}
          </ul>
        </section>
        <section className="mb-4">
          <button
            type="button"
            onClick={handlePortal}
            disabled={portalLoading}
            className="w-full flex items-center justify-center gap-2 py-3 rounded-xl border border-gray-300 text-gray-700 font-medium hover:bg-gray-50 disabled:opacity-50"
          >
            {portalLoading ? '…' : 'Manage subscription'}
          </button>
        </section>
        <button
          type="button"
          onClick={() => signOut()}
          className="w-full py-3 rounded-xl text-red-600 font-medium hover:bg-red-50"
        >
          Sign out
        </button>
      </div>
    )
  }

  return (
    <div className="p-4 sm:px-6 sm:py-6 pb-20 max-w-lg mx-auto">
      <h1 className="text-xl font-bold text-gray-900 mb-1">Premium</h1>
      <p className="text-xs font-medium text-gray-500 uppercase mb-6">Premium</p>
      <h2 className="text-2xl font-bold text-gray-900 mb-2">Unlock the full experience</h2>
      <p className="text-gray-600 text-sm leading-relaxed mb-4">
        Premium gives you ad-free listening, offline downloads, and exclusive playlists and episodes.
      </p>
      <p className="text-gray-700 font-medium mb-2">Beyond the paywall you'll find:</p>
      <ul className="space-y-1 text-sm text-gray-600 mb-8">
        {benefits.map((b) => (
          <li key={b.title} className="flex items-center gap-2">
            <span className="text-orange-500">✓</span> {b.title}
          </li>
        ))}
      </ul>
      <div className="text-center mb-6">
        <div className="inline-flex w-14 h-14 rounded-full bg-orange-100 items-center justify-center text-2xl mb-3">⭐</div>
        <p className="text-sm text-gray-600">Continue with Premium</p>
        <p className="text-xs text-gray-400">Unlock Premium to access everything.</p>
      </div>
      <button
        type="button"
        onClick={handleCheckout}
        disabled={checkoutLoading}
        className="w-full flex items-center justify-center gap-2 py-4 rounded-xl bg-orange-500 text-white font-semibold hover:bg-orange-600 disabled:opacity-50"
      >
        {checkoutLoading ? (
          <span className="inline-block w-5 h-5 border-2 border-white border-t-transparent rounded-full animate-spin" />
        ) : (
          <>
            <span>🔒</span>
            <span>Unlock Premium</span>
          </>
        )}
      </button>
      {error && <p className="mt-3 text-sm text-red-600 text-center">{error}</p>}
    </div>
  )
}
