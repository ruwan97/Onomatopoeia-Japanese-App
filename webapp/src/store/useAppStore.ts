import { create } from 'zustand';
import { persist, createJSONStorage } from 'zustand/middleware';

export type ThemeMode = 'system' | 'light' | 'dark';
export type QuizMode = 'blitz' | 'category' | 'level' | 'mixed' | 'listening' | 'review';

export interface WordProgress {
  views: number;
  attempts: number;
  correct: number;
  lastSeen: number;
}

export interface QuizRecord {
  at: number;
  mode: QuizMode;
  label: string;
  score: number;
  total: number;
  xp: number;
}

interface Settings {
  theme: ThemeMode;
  speechRate: number;
  showRomaji: boolean;
  autoPlay: boolean;
}

interface State {
  displayName: string;
  favorites: string[];
  learned: string[];
  progress: Record<string, WordProgress>;
  recent: string[];
  xp: number;
  streak: number;
  lastStudyDay: string | null;
  quizHistory: QuizRecord[];
  settings: Settings;

  setDisplayName: (n: string) => void;
  toggleFavorite: (id: string) => void;
  toggleLearned: (id: string) => void;
  markViewed: (id: string) => void;
  recordQuiz: (answers: { id: string; correct: boolean }[], mode: QuizMode, label: string) => QuizRecord;
  recordFlashcards: (known: string[]) => number;
  updateSettings: (s: Partial<Settings>) => void;
  resetProgress: () => void;
  importData: (json: string) => boolean;
  applySynced: (data: Partial<SyncedData>) => void;
  clearForSignOut: () => void;
}

/** The part of the state that is saved to the student's account when signed in. */
export const SYNC_KEYS = ['displayName', 'favorites', 'learned', 'progress', 'xp', 'streak', 'lastStudyDay', 'quizHistory', 'settings'] as const;
export type SyncedData = Pick<State, (typeof SYNC_KEYS)[number]>;

export function pickSynced(s: SyncedData): SyncedData {
  return {
    displayName: s.displayName,
    favorites: s.favorites,
    learned: s.learned,
    progress: s.progress,
    xp: s.xp,
    streak: s.streak,
    lastStudyDay: s.lastStudyDay,
    quizHistory: s.quizHistory,
    settings: s.settings,
  };
}

// XP rules mirror the Flutter UserProvider: +20 per correct, +5 per attempt, +100 perfect bonus.
export const XP_CORRECT = 20;
export const XP_WRONG = 5;
export const XP_PERFECT = 100;

/** Level n → n+1 costs 100·n XP (100, 200, 300 …). */
export function levelInfo(xp: number) {
  let level = 1;
  let remaining = xp;
  while (remaining >= level * 100) {
    remaining -= level * 100;
    level++;
  }
  const needed = level * 100;
  return { level, current: remaining, needed, pct: remaining / needed };
}

const today = () => new Date().toLocaleDateString('en-CA'); // YYYY-MM-DD in local time

function touchStreak(s: Pick<State, 'streak' | 'lastStudyDay'>) {
  const t = today();
  if (s.lastStudyDay === t) return {};
  const y = new Date();
  y.setDate(y.getDate() - 1);
  const yesterday = y.toLocaleDateString('en-CA');
  return { streak: s.lastStudyDay === yesterday ? s.streak + 1 : 1, lastStudyDay: t };
}

const initial = {
  displayName: '',
  favorites: [] as string[],
  learned: [] as string[],
  progress: {} as Record<string, WordProgress>,
  recent: [] as string[],
  xp: 0,
  streak: 0,
  lastStudyDay: null as string | null,
  quizHistory: [] as QuizRecord[],
  settings: { theme: 'system', speechRate: 0.8, showRomaji: true, autoPlay: false } as Settings,
};

export const useAppStore = create<State>()(
  persist(
    (set, get) => ({
      ...initial,

      setDisplayName: (displayName) => set({ displayName: displayName.slice(0, 30) }),

      toggleFavorite: (id) =>
        set((s) => ({
          favorites: s.favorites.includes(id) ? s.favorites.filter((f) => f !== id) : [id, ...s.favorites],
        })),

      toggleLearned: (id) =>
        set((s) => ({
          learned: s.learned.includes(id) ? s.learned.filter((f) => f !== id) : [id, ...s.learned],
          ...touchStreak(s),
        })),

      markViewed: (id) =>
        set((s) => {
          const p = s.progress[id] ?? { views: 0, attempts: 0, correct: 0, lastSeen: 0 };
          return {
            progress: { ...s.progress, [id]: { ...p, views: p.views + 1, lastSeen: Date.now() } },
            recent: [id, ...s.recent.filter((r) => r !== id)].slice(0, 24),
            ...touchStreak(s),
          };
        }),

      recordQuiz: (answers, mode, label) => {
        const s = get();
        const progress = { ...s.progress };
        let score = 0;
        for (const a of answers) {
          const p = progress[a.id] ?? { views: 0, attempts: 0, correct: 0, lastSeen: 0 };
          progress[a.id] = { ...p, attempts: p.attempts + 1, correct: p.correct + (a.correct ? 1 : 0), lastSeen: Date.now() };
          if (a.correct) score++;
        }
        const total = answers.length;
        const xp = score * XP_CORRECT + (total - score) * XP_WRONG + (total > 0 && score === total ? XP_PERFECT : 0);
        const record: QuizRecord = { at: Date.now(), mode, label, score, total, xp };
        set({
          progress,
          xp: s.xp + xp,
          quizHistory: [record, ...s.quizHistory].slice(0, 50),
          ...touchStreak(s),
        });
        return record;
      },

      recordFlashcards: (known) => {
        const s = get();
        const xp = known.length * 5;
        set({
          learned: Array.from(new Set([...known, ...s.learned])),
          xp: s.xp + xp,
          ...touchStreak(s),
        });
        return xp;
      },

      updateSettings: (patch) => set((s) => ({ settings: { ...s.settings, ...patch } })),

      resetProgress: () => set({ ...initial, settings: get().settings, displayName: get().displayName }),

      applySynced: (data) =>
        set((s) => ({ ...data, settings: { ...s.settings, ...(data.settings ?? {}) } })),

      clearForSignOut: () => set({ ...initial, settings: get().settings }),

      importData: (json) => {
        try {
          const parsed = JSON.parse(json);
          const data = parsed?.state ?? parsed;
          if (typeof data !== 'object' || !Array.isArray(data.favorites)) return false;
          set({ ...initial, ...data, settings: { ...initial.settings, ...(data.settings ?? {}) } });
          return true;
        } catch {
          return false;
        }
      },
    }),
    {
      name: 'onomatopoeia-web',
      version: 1,
      storage: createJSONStorage(() => localStorage),
    },
  ),
);

/** Mastery 0–100 for a word, based on quiz accuracy (same formula as the Flutter model). */
export const mastery = (p?: WordProgress) => (p && p.attempts > 0 ? Math.round((p.correct / p.attempts) * 100) : 0);
