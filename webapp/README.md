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

The app is a second Hosting site inside the existing Firebase project **`ruwan-chamikara`**
(the one that also hosts the portfolio). Site ID: **`japanese-onomatopoeia`** →
`https://japanese-onomatopoeia.web.app`. One project can hold several sites on the free plan;
the free storage and daily transfer quota is shared between them.

### One-time setup

1. Firebase console → project `ruwan-chamikara` → **Hosting** → **Add another site** → site ID
   `japanese-onomatopoeia`. (If that ID is taken, pick another and change `"site"` in `webapp/firebase.json`.)
2. Project settings → **Service accounts** → **Generate new private key**. Add the whole JSON as repository
   secret `FIREBASE_SERVICE_ACCOUNT` in this repo (Settings → Secrets and variables → Actions).
   Delete the downloaded file afterwards.

### Automatic deploys (GitHub Actions)

`.github/workflows/webapp-deploy.yml` builds on every change to `webapp/` or the word list:

- **push to `main`/`master`** → deploys live
- **pull request** → deploys a 7-day preview URL and comments it on the PR

### Manual deploy

```bash
npm install -g firebase-tools
firebase login
cd webapp
npm run deploy     # build + firebase deploy --only hosting
```

### Custom domain

Firebase console → Hosting → *Add custom domain*. SSL is provisioned automatically.

## Notes

- **Audio** uses the browser's built-in Japanese voice (like `flutter_tts` in the app). Chrome, Edge,
  Safari and Android include one; on some Linux/Firefox setups a Japanese voice must be installed,
  otherwise listening quizzes are hidden automatically.
- Alternatives that are also free for static sites: Cloudflare Pages, Netlify, Vercel. Set the build
  command to `npm run build`, output dir `dist`, root `webapp`, and add an SPA fallback to `index.html`.
