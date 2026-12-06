# Japanese Onomatopoeia — Web App

The web companion to the Flutter app. Same word list, built for the browser:
fast, installable (PWA), works offline, and deploys free on Firebase Hosting.

**Stack:** React 19 · TypeScript · Vite · Tailwind CSS v4 · React Router · Zustand · vite-plugin-pwa

## Features

| Area | What it does |
| --- | --- |
| Home | Word of the day (same for everyone each day), XP / streak / learned stats, quick actions |
| Explore | Instant search across English, romaji (accents optional) and hiragana/katakana; filter by category, difficulty, giongo/gitaigo; sort |
| Categories | 13 themes with sub-category filters and per-category progress |
| Word detail | Japanese TTS, highlighted example sentence, usage notes, linked similar words, mastery ring, ← → / Space shortcuts |
| Flashcards | 3D flip cards, "knew it / still learning", favorites deck, keyboard shortcuts |
| Quizzes | Quick Blitz, Category Master, Level Up, Mixed Chaos, Listening, Smart Review (weakest words first); combos, XP, level-ups, review of misses |
| Library | Favorites, learned words, history |
| Profile | Level & XP, progress per category, theme (light/dark/system), speech speed, romaji toggle, auto-play, export/import backup, reset |

XP rules match the Flutter `UserProvider`: +20 per correct answer, +5 for each miss (you still tried), +100 for a perfect quiz.
Progress is stored in `localStorage` — no account or backend needed.

## Project layout

```
webapp/
├─ src/
│  ├─ lib/data.ts         # loads ../assets/data/onomatopoeia.json (shared with Flutter)
│  ├─ lib/speech.ts       # Web Speech API, ja-JP voice selection
│  ├─ lib/quiz.ts         # quiz modes + question generation
│  ├─ store/useAppStore.ts# progress, XP, streak, settings (persisted)
│  ├─ components/         # Layout + shared UI
│  └─ pages/              # one file per route (lazy-loaded)
├─ public/                # favicon + PWA icons
├─ firebase.json          # Hosting config (SPA rewrites, caching, security headers)
└─ .firebaserc            # ← put your Firebase project ID here
```

The word list is **not copied** — the web app imports `assets/data/onomatopoeia.json` from the Flutter
project, so adding a word there updates both apps.

## Run locally

```bash
cd webapp
npm install
npm run dev        # http://localhost:5173
npm run build      # type-check + production build → dist/
npm run preview    # serve the production build
```

Requires Node 20+.

## Deploy free on Firebase Hosting

### One-time setup

1. Create a project at <https://console.firebase.google.com> (Spark / no-cost plan, no card needed).
2. Install the CLI and log in:
   ```bash
   npm install -g firebase-tools
   firebase login
   ```
3. Put your project ID in `webapp/.firebaserc` (replace `YOUR_FIREBASE_PROJECT_ID`).

### Manual deploy

```bash
cd webapp
npm run deploy     # build + firebase deploy --only hosting
```

Your site is live at `https://<project-id>.web.app`.

### Automatic deploys (GitHub Actions)

`.github/workflows/webapp-deploy.yml` builds on every change to `webapp/` or the word list:

- **push to `main`/`master`** → deploys live
- **pull request** → deploys a 7-day preview URL and comments it on the PR

To enable it:

1. Create a service-account key: Google Cloud console → IAM & Admin → Service accounts → create one with
   the role *Firebase Hosting Admin* → Keys → Add key → JSON. Add the whole JSON as repository secret
   `FIREBASE_SERVICE_ACCOUNT`.
   (Shortcut: `firebase init hosting:github` does this for you, but names the secret
   `FIREBASE_SERVICE_ACCOUNT_<PROJECT_ID>` — either rename it or update the workflow.)
2. Add a repository **variable** `FIREBASE_PROJECT_ID` (Settings → Secrets and variables → Actions → Variables).

If `firebase init` asks to overwrite `firebase.json`, answer **No** — the one here is already tuned.

### Custom domain

Firebase console → Hosting → *Add custom domain*. SSL is provisioned automatically.

## Notes

- **Audio** uses the browser's built-in Japanese voice (like `flutter_tts` in the app). Chrome, Edge,
  Safari and Android include one; on some Linux/Firefox setups a Japanese voice must be installed,
  otherwise listening quizzes are hidden automatically.
- Alternatives that are also free for static sites: Cloudflare Pages, Netlify, Vercel. Set the build
  command to `npm run build`, output dir `dist`, root `webapp`, and add an SPA fallback to `index.html`.
