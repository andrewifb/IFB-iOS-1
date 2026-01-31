import { useState } from 'react'
import { useAuth } from '../../contexts/AuthContext'

interface Props {
  onClose: () => void
}

export default function EmailLoginView({ onClose }: Props) {
  const { error, clearError, signInWithEmail, signUpWithEmail } = useAuth()
  const [email, setEmail] = useState('')
  const [password, setPassword] = useState('')
  const [isSignUp, setIsSignUp] = useState(false)
  const [loading, setLoading] = useState(false)

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault()
    clearError()
    setLoading(true)
    try {
      if (isSignUp) await signUpWithEmail(email, password)
      else await signInWithEmail(email, password)
      onClose()
    } catch {
      // error set in context
    } finally {
      setLoading(false)
    }
  }

  return (
    <form onSubmit={handleSubmit} className="p-6 flex flex-col gap-4">
      <div className="flex items-center justify-between">
        <h2 className="text-lg font-semibold text-gray-900">{isSignUp ? 'Sign up' : 'Sign in'}</h2>
        <button type="button" onClick={onClose} className="text-gray-500 hover:text-gray-700">
          Cancel
        </button>
      </div>
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1">Email</label>
        <input
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
          autoComplete="email"
          className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
        />
      </div>
      <div>
        <label className="block text-sm font-medium text-gray-700 mb-1">Password</label>
        <input
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          autoComplete={isSignUp ? 'new-password' : 'current-password'}
          className="w-full px-3 py-2 border border-gray-300 rounded-lg focus:ring-2 focus:ring-purple-500 focus:border-purple-500"
        />
      </div>
      {error && <p className="text-sm text-red-600">{error}</p>}
      <button
        type="submit"
        disabled={loading}
        className="w-full py-3 rounded-lg bg-purple-600 text-white font-medium hover:bg-purple-700 disabled:opacity-50"
      >
        {loading ? '…' : isSignUp ? 'Create account' : 'Sign in'}
      </button>
      <button
        type="button"
        onClick={() => { setIsSignUp(!isSignUp); clearError(); }}
        className="text-sm text-purple-600 hover:text-purple-700"
      >
        {isSignUp ? 'Sign in instead' : 'Sign up'}
      </button>
    </form>
  )
}
