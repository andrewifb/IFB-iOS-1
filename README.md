# IFB-neynar — Playlist & Podcast (Farcaster + Email + Premium)

iOS app (Swift/SwiftUI) and **web app** (React) with Firebase Auth, Sign In With Neynar (Farcaster), and Stripe Premium.

## Web app — view in any browser

```bash
cd web
npm install
npm run dev
```

Open **http://localhost:5173**. Works on desktop and mobile. Without env vars it runs in **demo mode** (fake user, no Firebase). See `web/README.md` for env and deploy.

- **Playlist** — create and list playlists  
- **Podcast** — list podcasts (mock until backend)  
- **Premium** — paywall (Stripe) when not subscribed; account + manage subscription when subscribed  
- **Auth** — Email (Firebase) and “Continue with Farcaster” (Neynar SIWN)

## iOS app

See `MyApp/README.md` for Xcode setup, Firebase, Neynar SIWN, and Stripe.

## Repo layout

- `MyApp/` — iOS (Swift/SwiftUI)  
- `web/` — Web (Vite + React + TypeScript + Tailwind)
