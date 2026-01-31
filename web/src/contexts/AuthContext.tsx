import React, { createContext, useCallback, useContext, useEffect, useState } from 'react'
import {
  onAuthStateChanged,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  signOut as firebaseSignOut,
  User as FirebaseUser,
} from 'firebase/auth'
import { auth } from '../lib/firebase'
import * as api from '../services/api'
import type { User } from '../types'
import { userDisplayLabel } from '../types'

const NEYNAR_STORAGE = 'farcaster_signer_uuid'
const NEYNAR_FID = 'farcaster_fid'
const NEYNAR_USER = 'farcaster_neynar_user'

interface NeynarUser {
  fid?: number
  username?: string
  displayName?: string
  pfpUrl?: string
}

interface AuthContextValue {
  user: User | null
  isLoggedIn: boolean
  isLoading: boolean
  error: string | null
  clearError: () => void
  signInWithEmail: (email: string, password: string) => Promise<void>
  signUpWithEmail: (email: string, password: string) => Promise<void>
  signInWithFarcaster: () => void
  signOut: () => Promise<void>
  refreshUser: () => Promise<void>
}

const AuthContext = createContext<AuthContextValue | null>(null)

const DEMO = import.meta.env.VITE_DEMO === '1' || !import.meta.env.VITE_FIREBASE_PROJECT_ID
const DEMO_USER: User = {
  id: 'demo-user',
  displayName: 'Demo User',
  isPremium: false,
  authMethods: ['email'],
}

declare global {
  interface Window {
    onSignInSuccess?: (data: { signer_uuid: string; fid: number; user?: NeynarUser }) => void
  }
}

export function AuthProvider({ children }: { children: React.ReactNode }) {
  const [user, setUser] = useState<User | null>(null)
  const [isLoading, setIsLoading] = useState(true)
  const [error, setError] = useState<string | null>(null)

  const loadFromFirebase = useCallback((firebaseUser: FirebaseUser) => {
    const signerUuid = localStorage.getItem(NEYNAR_STORAGE)
    const fidRaw = localStorage.getItem(NEYNAR_FID)
    const fid = fidRaw ? parseInt(fidRaw, 10) : undefined
    let neynarUser: NeynarUser | null = null
    try {
      const stored = localStorage.getItem(NEYNAR_USER)
      if (stored) neynarUser = JSON.parse(stored)
    } catch {}
    const methods = ['email']
    if (signerUuid) methods.push('farcaster')
    setUser({
      id: firebaseUser.uid,
      email: firebaseUser.email ?? undefined,
      fid,
      username: neynarUser?.username,
      displayName: firebaseUser.displayName ?? neynarUser?.displayName,
      pfpUrl: neynarUser?.pfpUrl,
      isPremium: false,
      authMethods: methods,
    })
  }, [])

  const loadFromFarcaster = useCallback(() => {
    const signerUuid = localStorage.getItem(NEYNAR_STORAGE)
    const fidRaw = localStorage.getItem(NEYNAR_FID)
    if (!signerUuid || !fidRaw) return
    const fid = parseInt(fidRaw, 10)
    let neynarUser: NeynarUser | null = null
    try {
      const stored = localStorage.getItem(NEYNAR_USER)
      if (stored) neynarUser = JSON.parse(stored)
    } catch {}
    setUser({
      id: `fid_${fid}`,
      fid,
      username: neynarUser?.username,
      displayName: neynarUser?.displayName,
      pfpUrl: neynarUser?.pfpUrl,
      isPremium: false,
      authMethods: ['farcaster'],
    })
  }, [])

  useEffect(() => {
    if (DEMO) {
      setUser(DEMO_USER)
      setIsLoading(false)
      return
    }
    const unsub = onAuthStateChanged(auth, (firebaseUser) => {
      if (firebaseUser) {
        loadFromFirebase(firebaseUser)
      } else {
        const signerUuid = localStorage.getItem(NEYNAR_STORAGE)
        if (signerUuid) loadFromFarcaster()
        else setUser(null)
      }
      setIsLoading(false)
    })
    return () => unsub()
  }, [loadFromFirebase, loadFromFarcaster])

  useEffect(() => {
    const clientId = import.meta.env.VITE_NEYNAR_CLIENT_ID
    if (!clientId) return
    window.onSignInSuccess = (data) => {
      localStorage.setItem(NEYNAR_STORAGE, data.signer_uuid)
      localStorage.setItem(NEYNAR_FID, String(data.fid))
      if (data.user) localStorage.setItem(NEYNAR_USER, JSON.stringify(data.user))
      loadFromFarcaster()
      const firebaseUser = auth.currentUser
      if (firebaseUser) {
        api.mergeAccounts(firebaseUser.uid, data.fid, data.signer_uuid).catch(() => {})
        loadFromFirebase(firebaseUser)
      }
    }
    return () => { window.onSignInSuccess = undefined }
  }, [loadFromFarcaster, loadFromFirebase])

  const refreshUser = useCallback(async () => {
    if (!user) return
    const uid = user.id.startsWith('fid_') ? undefined : user.id
    const fid = user.id.startsWith('fid_') ? user.fid : user.fid
    const apiUser = await api.fetchUser(uid, fid)
    if (apiUser) setUser(apiUser)
  }, [user])

  const signInWithEmail = useCallback(async (email: string, password: string) => {
    if (DEMO) { setUser(DEMO_USER); return }
    setError(null)
    try {
      const cred = await signInWithEmailAndPassword(auth, email, password)
      loadFromFirebase(cred.user)
      const signerUuid = localStorage.getItem(NEYNAR_STORAGE)
      const fidRaw = localStorage.getItem(NEYNAR_FID)
      if (signerUuid && fidRaw) {
        await api.mergeAccounts(cred.user.uid, parseInt(fidRaw, 10), signerUuid)
        loadFromFirebase(cred.user)
      }
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Sign in failed')
      throw e
    }
  }, [loadFromFirebase])

  const signUpWithEmail = useCallback(async (email: string, password: string) => {
    if (DEMO) { setUser(DEMO_USER); return }
    setError(null)
    try {
      const cred = await createUserWithEmailAndPassword(auth, email, password)
      loadFromFirebase(cred.user)
      const signerUuid = localStorage.getItem(NEYNAR_STORAGE)
      const fidRaw = localStorage.getItem(NEYNAR_FID)
      if (signerUuid && fidRaw) {
        await api.mergeAccounts(cred.user.uid, parseInt(fidRaw, 10), signerUuid)
        loadFromFirebase(cred.user)
      }
    } catch (e: unknown) {
      setError(e instanceof Error ? e.message : 'Sign up failed')
      throw e
    }
  }, [loadFromFirebase])

  const signInWithFarcaster = useCallback(() => {
    const el = document.querySelector('.neynar_signin') as HTMLElement | null
    if (el) el.click()
  }, [])

  const signOut = useCallback(async () => {
    if (DEMO) { setUser(null); return }
    await firebaseSignOut(auth)
    localStorage.removeItem(NEYNAR_STORAGE)
    localStorage.removeItem(NEYNAR_FID)
    localStorage.removeItem(NEYNAR_USER)
    setUser(null)
  }, [])

  const clearError = useCallback(() => setError(null), [])

  const value: AuthContextValue = {
    user,
    isLoggedIn: !!user,
    isLoading,
    error,
    clearError,
    signInWithEmail,
    signUpWithEmail,
    signInWithFarcaster,
    signOut,
    refreshUser,
  }

  return <AuthContext.Provider value={value}>{children}</AuthContext.Provider>
}

export function useAuth() {
  const ctx = useContext(AuthContext)
  if (!ctx) throw new Error('useAuth must be used within AuthProvider')
  return ctx
}

export { userDisplayLabel }
