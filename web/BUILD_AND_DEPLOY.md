# Build and Deploy — Step-by-Step Walkthrough

This guide walks you through running the app on your computer and then putting it online so you can view it in **any browser on any device**.

---

## Part 1: Prerequisites

### Node.js (required)

The app is built with **Node.js**. You need it installed.

1. **Check if you have it**
   - Open a **terminal** (or **Command Prompt** on Windows, **Terminal** on Mac).
   - Type:
     ```bash
     node -v
     ```
   - If you see a version number (e.g. `v20.10.0`), you’re good. Skip to **Part 2**.

2. **Install Node.js if you don’t**
   - Go to [https://nodejs.org](https://nodejs.org).
   - Download the **LTS** version (recommended).
   - Run the installer and follow the steps.
   - Close and reopen your terminal, then run `node -v` again to confirm.

**npm** (used to install dependencies) comes with Node.js. Check it with:

```bash
npm -v
```

---

## Part 2: Run the app on your computer

### Step 1: Open the project folder in a terminal

- **Windows (File Explorer):**
  - Go to the folder that contains the `web` folder (e.g. `IFB-neynar`).
  - In the address bar, type `cmd` and press Enter. A terminal opens in that folder.
  - Then run: `cd web`
- **Mac/Linux:**
  - Open Terminal.
  - Run: `cd` and then the path to your project, e.g. `cd ~/Code/IFB-neynar/web`.

You should now be “inside” the `web` folder (your terminal prompt will usually show something like `...\web` or `.../web`).

### Step 2: Install dependencies

In the same terminal, run:

```bash
npm install
```

Wait until it finishes (it may take a minute). You should see something like “added XXX packages” with no red errors.

### Step 3: Start the development server

Run:

```bash
npm run dev
```

You should see something like:

```
  VITE v5.x.x  ready in XXX ms
  ➜  Local:   http://localhost:5173/
  ➜  press h + enter to show help
```

### Step 4: Open the app in your browser

1. Open your browser (Chrome, Safari, Edge, Firefox, etc.).
2. In the address bar, type: **http://localhost:5173**
3. Press Enter.

You should see the app: in **demo mode** you’ll be “logged in” and can use Playlist, Podcast, and Premium. Use **Sign out** (on the Premium tab) to see the login screen.

To stop the server later: in the terminal press **Ctrl+C**.

---

## Part 3: Build for production

A “build” creates static files that any web server can host.

### Step 1: Create the build

In the same terminal (and still in the `web` folder), run:

```bash
npm run build
```

When it finishes, you should see something like “built in XXXms” and a `dist` folder will appear inside `web`.

### Step 2: Preview the build locally (optional)

To test the built app on your machine:

```bash
npm run preview
```

Then open **http://localhost:4173** (or the URL shown) in your browser. It should look and behave like the dev server.

---

## Part 4: Deploy so anyone can view it in any browser

Deploying means uploading the built app to a host so you get a public URL (e.g. `https://myapp.vercel.app`). Below are two free, simple options.

---

### Option A: Deploy with Vercel (recommended)

Vercel is free for personal projects and works well with this app.

#### 1. Create a Vercel account

- Go to [https://vercel.com](https://vercel.com).
- Click **Sign Up** and sign up with **GitHub**, **GitLab**, or **Email**.

#### 2. Install Vercel CLI (optional but useful)

In your terminal (you can be in any folder):

```bash
npm install -g vercel
```

If you prefer not to use the CLI, you can use the Vercel website only (see “Deploy from the Vercel website” below).

#### 3. Deploy from the terminal

1. Go to your project root (the folder that **contains** `web`), e.g.:
   ```bash
   cd c:\Users\sathe\Code\IFB-neynar
   ```
   (Use your actual path.)

2. Run:
   ```bash
   vercel
   ```
3. When prompted:
   - **Set up and deploy?** → Yes.
   - **Which scope?** → Your account.
   - **Link to existing project?** → No (first time).
   - **Project name?** → Press Enter to use the default, or type a name (e.g. `myapp-playlist`).
   - **In which directory is your code?** → Type: **./web**
   - **Override settings?** → No (or Yes and set Build Command: `npm run build`, Output Directory: `dist`).

4. Wait for the build to finish. Vercel will print a URL like:
   ```text
   https://your-project-xxx.vercel.app
   ```
5. Open that URL in any browser (including on your phone). That’s your deployed app.

#### 4. Deploy from the Vercel website (no CLI)

1. Push your code to **GitHub** (create a repo and push your `IFB-neynar` project).
2. Go to [https://vercel.com](https://vercel.com) → **Add New** → **Project**.
3. **Import** your GitHub repository.
4. **Configure:**
   - **Root Directory:** click **Edit**, set to **`web`**, then **Continue**.
   - **Build Command:** `npm run build`
   - **Output Directory:** `dist`
5. Click **Deploy**. When it’s done, use the generated URL (e.g. `https://your-project.vercel.app`) to view the app in any browser.

#### 5. Publishing changes later

- **If you connected GitHub (step 4):** You **don’t** run Vercel again. Push your changes to the connected branch (e.g. `main`). Vercel will build and deploy automatically. Your workflow: edit → commit → push.
- **If you only used the CLI (step 3) and didn’t link Git:** You **do** run `vercel` (or `vercel --prod`) again each time you want to update the live site. To get automatic deploys on push, connect the same project to GitHub in the Vercel dashboard (Project → Settings → Git).

#### 6. “Not a git repository” — first-time Git setup

If you see **fatal: not a git repository**, your project folder isn’t a Git repo yet. Do this once:

1. **Open a terminal** and go to the project root (the folder that **contains** `web` and `MyApp`), e.g.:
   ```bash
   cd C:\Users\sathe\Code\IFB-neynar
   ```

2. **Initialize Git and make the first commit:**
   ```bash
   git init
   git add .
   git commit -m "Initial commit"
   ```

3. **Create a repo on GitHub** (if you don’t already have one):
   - Go to [github.com](https://github.com) → **+** → **New repository**.
   - Name it (e.g. `IFB-neynar`), leave “Add a README” **unchecked**, click **Create repository**.

4. **Connect your folder to GitHub and push** (replace `YOUR_USERNAME` and `YOUR_REPO` with your GitHub username and repo name):
   ```bash
   git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
   git branch -M main
   git push -u origin main
   ```

5. **Connect Vercel to this repo** (if you haven’t): Vercel dashboard → **Add New** → **Project** → **Import** your GitHub repo. Set **Root Directory** to **`web`**, **Build Command** to **`npm run build`**, **Output Directory** to **`dist`**, then **Deploy**. After that, every `git push origin main` will trigger a new deploy.

---

### Option B: Deploy with Netlify

Netlify also offers a free tier and is straightforward.

#### 1. Create a Netlify account

- Go to [https://www.netlify.com](https://www.netlify.com).
- Sign up (e.g. with GitHub or email).

#### 2. Deploy by dragging the build folder (no Git required)

1. On your computer, **build** the app (Part 3):
   ```bash
   cd path\to\IFB-neynar\web
   npm run build
   ```
2. Open [https://app.netlify.com/drop](https://app.netlify.com/drop) in your browser.
3. Drag the **`dist`** folder (inside `web`) onto the Netlify Drop zone.
4. Netlify will upload it and give you a URL like `https://random-name-123.netlify.app`.
5. Open that URL in any browser to view your app.

#### 3. Deploy from Git (optional)

1. Push your project to **GitHub**.
2. In Netlify: **Add new site** → **Import an existing project** → choose **GitHub** and your repo.
3. **Build settings:**
   - **Base directory:** `web`
   - **Build command:** `npm run build`
   - **Publish directory:** `web/dist` (or `dist` if base is already `web`)
4. Click **Deploy**. Use the generated site URL to open the app in any browser.

---

## Summary

| Goal | What to do |
|------|------------|
| Run on your computer | `cd web` → `npm install` → `npm run dev` → open http://localhost:5173 |
| Build only | `cd web` → `npm run build` (creates `dist/`) |
| Preview build | `npm run preview` → open http://localhost:4173 |
| Deploy (Vercel) | Use `vercel` with root `./web`, or connect GitHub and set root to `web`, build `npm run build`, output `dist` |
| Deploy (Netlify) | Drag `web/dist` to [Netlify Drop](https://app.netlify.com/drop), or connect Git with base `web`, build `npm run build`, publish `dist` |

After deploy, share the URL (e.g. `https://your-app.vercel.app`) and anyone can view the app in **any browser on any device** (phone, tablet, desktop).
