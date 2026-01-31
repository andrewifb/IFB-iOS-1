# MyApp — Web (Playlist, Podcast, Premium)

Same app as the iOS version: **Firebase Auth** (email) + **Sign In With Neynar** (Farcaster) + **Stripe** for Premium. Runs in **any browser on any device**.

**→ New to this?** See **[BUILD_AND_DEPLOY.md](./BUILD_AND_DEPLOY.md)** for a full step-by-step walkthrough (Node.js, run locally, build, and deploy to Vercel or Netlify).

## Quick start (view without config)

```bash
cd web
npm install
npm run dev
```

Open **http://localhost:5173**. If you don’t set any env vars, the app runs in **demo mode**: you’re treated as a logged-in user and can browse Playlist, Podcast, and Premium (paywall). Sign out to see the login screen.

## Build for production

```bash
npm run build
npm run preview
```

Then open the URL shown (e.g. http://localhost:4173) or deploy the `dist/` folder to any static host (Vercel, Netlify, GitHub Pages, etc.).

## Environment variables

Copy `.env.example` to `.env` and fill in:

| Variable | Purpose |
|----------|---------|
| `VITE_FIREBASE_*` | Firebase project (Auth, optional Firestore). From Firebase Console. |
| `VITE_NEYNAR_CLIENT_ID` | Neynar SIWN. From [dev.neynar.com](https://dev.neynar.com). |
| `VITE_API_BASE_URL` | Your backend URL for playlists, user, Stripe checkout/portal. |
| `VITE_DEMO` | Set to `1` to force demo mode (fake user). |

- **Demo mode**: If `VITE_FIREBASE_PROJECT_ID` is empty or `VITE_DEMO=1`, the app uses a fake user and no Firebase. Good for UI preview.
- **Backend**: If `VITE_API_BASE_URL` is empty, playlists/podcasts are mocked (empty lists, local create); Stripe buttons show a “configure backend” message.

## Features

- **Auth**: Email/password (Firebase) and “Continue with Farcaster” (Neynar SIWN script).
- **Tabs**: Playlist, Podcast, Premium (bottom nav).
- **Premium**: Locked paywall (Substack-style) with “Unlock Premium” (Stripe Checkout). Unlocked: account card, benefits, “Manage subscription” (Stripe portal), Sign out.
- **Responsive**: Works on mobile and desktop.

## Deploy

- **Vercel**: Connect repo, set root to `web`, build command `npm run build`, output `dist`.
- **Netlify**: Same; publish directory `dist`.
- **Any static host**: Run `npm run build` and upload `dist/`.
