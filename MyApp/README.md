# MyApp — Playlist/Podcast with Farcaster + Email Auth

Native iOS app (Swift/SwiftUI) with **Firebase Auth** (email/password) and **Sign In With Neynar** (Farcaster). Backend: Firebase Firestore or Supabase.

## Structure

```
MyApp/
├── App.swift                 # Main app entry, RootView
├── Views/
│   ├── MainTabView.swift     # Tab bar: Playlist, Podcast, Premium
│   ├── PlaylistView.swift
│   ├── PodcastView.swift
│   ├── PremiumView.swift
│   └── Auth/
│       ├── LoginView.swift   # Farcaster + Email options
│       ├── EmailLoginView.swift
│       └── FarcasterLoginView.swift
├── ViewModels/
│   ├── AuthViewModel.swift
│   ├── PlaylistViewModel.swift
│   └── PodcastViewModel.swift
├── Models/
│   ├── User.swift
│   ├── Playlist.swift
│   └── Podcast.swift
└── Services/
    ├── AuthService.swift     # Firebase + Farcaster (SIWN)
    ├── KeychainService.swift
    └── APIService.swift
```

## Preview in Xcode

1. **Create a new iOS App** in Xcode (SwiftUI, minimum iOS 16).
2. **Add the MyApp source files** to the project (drag the `MyApp` folder into the project navigator; ensure "Copy items if needed" and your app target are selected).
3. **Set the app entry point**: In the app target’s **General → Main Interface**, leave default, and in your main app file ensure the `@main` struct is the one in `App.swift` (and remove or replace the default `ContentView`-based template).
4. **Open the Canvas**: **Editor → Canvas** (or **⌥⌘↩**). Each of these files has **#Preview** providers:
   - **App.swift**: "Logged out" (login screen), "Logged in" (tab bar).
   - **LoginView.swift**: "Login" (Farcaster + Email buttons).
   - **MainTabView.swift**: "Main tabs" (Playlist, Podcast, Premium tabs).
   - **PremiumView.swift**: "Premium – Locked" (paywall), "Premium – Unlocked" (subscriber view).
5. Previews use a mock `AuthViewModel` (no Firebase). To **run in the Simulator**, add Firebase and `GoogleService-Info.plist` as below.

## Xcode setup (full run)

1. **Add these source files** into the project (if not already added for preview). Replace the default `ContentView` usage with the `RootView` + `AuthViewModel` flow from `App.swift`.
2. **Firebase**
   - File → Add Package Dependencies → `https://github.com/firebase/firebase-ios-sdk`
   - Add **FirebaseAuth** and optionally **FirebaseFirestore**.
   - Add `GoogleService-Info.plist` from the Firebase Console.
   - Call `FirebaseApp.configure()` in `init()` (already in `App.swift`).
3. **URL scheme for Farcaster (SIWN)**
   - In the app target → **Info** → **URL Types**:
     - Identifier: `auth`
     - URL Schemes: `myapp` (or your chosen scheme)
     - Role: Editor
   - Ensure your backend and [Neynar Developer Portal](https://dev.neynar.com) use the same redirect URL (e.g. `myapp://auth/farcaster`). Same scheme handles `myapp://premium` for Stripe return.
4. **Assets**
   - Add `AppLogo` and `FarcasterLogo` to the asset catalog (or replace with `Image(systemName:)` in `LoginView` / `FarcasterLoginView`).

## Backend for Sign In With Neynar (SIWN)

SIWN uses a **web flow**. The app opens the Neynar auth URL in `ASWebAuthenticationSession` and receives the callback on your URL scheme.

1. **Backend endpoint: GET /get-auth-url**
   - Query: `redirect_url` (e.g. `myapp://auth/farcaster`).
   - Use the [Neynar server SDK](https://docs.neynar.com/nodejs-sdk/overview) `fetchAuthorizationUrl(clientId, redirectUrl)` and return `{ "url": "https://app.neynar.com/..." }`.
2. **Neynar Developer Portal**
   - [dev.neynar.com](https://dev.neynar.com) → your app → Settings:
     - **Authorized origins / redirect URLs**: include `myapp://auth/farcaster` (or your scheme).
     - **Permissions**: Read and write (or Read only).
3. **Environment**
   - Set `SIWN_BACKEND_URL` (e.g. scheme/run argument or xcconfig) so `AuthService` calls your backend for the auth URL.

Callback query params from Neynar (after redirect): `signer_uuid`, `fid`, and optionally `user`. The app parses these and stores `signer_uuid` and `fid` in the keychain.

## Auth flow

- **Launch**: `AuthViewModel.checkAuthState()` runs in `init()` — Firebase first, then Farcaster (keychain).
- **Login**: `LoginView` offers “Continue with Farcaster” (SIWN) and “Sign in with Email” (sheet → `EmailLoginView`).
- **Merge**: If the user signs in with email and already has Farcaster credentials (or vice versa), `AuthViewModel` can call `APIService.mergeAccounts(...)` so one account links both.

## Dependencies (Swift Package Manager)

| Package | Purpose |
|--------|---------|
| [Firebase iOS SDK](https://github.com/firebase/firebase-ios-sdk) | Auth, optional Firestore |
| (Optional) KeychainSwift | Not required; app uses `KeychainService` (Security framework). |

Alamofire is optional; `APIService` uses `URLSession`.

## Premium tab

- Placeholder for **StoreKit 2** (in-app purchases, subscriptions).
- Feature gating can use `User.isPremium` from your backend.

## References

- [SIWN: Connect Farcaster accounts](https://docs.neynar.com/docs/how-to-let-users-connect-farcaster-accounts-with-write-access-for-free-using-sign-in-with-neynar-siwn)
- [Neynar Developer Portal](https://dev.neynar.com)
- [Firebase Auth](https://firebase.google.com/docs/auth/ios/start)
