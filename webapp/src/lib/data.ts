import raw from '@data/onomatopoeia.json';

export type SoundType = 'giongo' | 'gitaigo';

export interface Word {
  id: string;
  japanese: string;
  romaji: string;
  meaning: string;
  category: string;
  subCategory: string;
  exampleSentence: string;
  exampleTranslation: string;
  soundType: SoundType;
  usageContext: string;
  similarWords: string[];
  difficulty: number;
  tags: string[];
  addedDate: string;
}

export interface CategoryMeta {
  name: string;
  description: string;
  color: string;
  subCategories: string[];
  count: number;
}

export interface DifficultyMeta {
  level: number;
  name: string;
  color: string;
}

interface RawFile {
  version: string;
  lastUpdated: string;
  onomatopoeia: Array<Record<string, unknown>>;
  metadata: {
    categories: Record<string, { color: string; description: string; subCategories: string[] }>;
    difficultyLevels: DifficultyMeta[];
  };
}

const file = raw as unknown as RawFile;

// Keep only the content fields — per-user state (favorites, mastery…) lives in the store.
export const WORDS: Word[] = file.onomatopoeia.map((w) => ({
  id: String(w.id),
  japanese: String(w.japanese),
  romaji: String(w.romaji),
  meaning: String(w.meaning),
  category: String(w.category),
  subCategory: String(w.subCategory ?? ''),
  exampleSentence: String(w.exampleSentence ?? ''),
  exampleTranslation: String(w.exampleTranslation ?? ''),
  soundType: (w.soundType === 'gitaigo' ? 'gitaigo' : 'giongo') as SoundType,
  usageContext: String(w.usageContext ?? ''),
  similarWords: (w.similarWords as string[]) ?? [],
  difficulty: Number(w.difficulty ?? 1),
  tags: (w.tags as string[]) ?? [],
  addedDate: String(w.addedDate ?? ''),
}));

export const WORD_BY_ID = new Map(WORDS.map((w) => [w.id, w]));
export const WORD_BY_JAPANESE = new Map(WORDS.map((w) => [w.japanese, w]));

// Deeper, higher-contrast category colours (mirrors AppColors in the Flutter app).
const CATEGORY_COLORS: Record<string, string> = {
  Animal: '#E67E22',
  Nature: '#27AE60',
  Weather: '#2980B9',
  Human: '#8E44AD',
  Emotions: '#E91E63',
  Object: '#16A085',
  Food: '#F39C12',
  Vehicle: '#64748B',
  Music: '#3F51B5',
  Technology: '#0097A7',
  Sports: '#689F38',
  Work: '#795548',
  Magic: '#D97706',
};

export const CATEGORIES: CategoryMeta[] = Object.entries(file.metadata.categories)
  .map(([name, c]) => ({
    name,
    description: c.description,
    color: CATEGORY_COLORS[name] ?? c.color,
    subCategories: c.subCategories,
    count: WORDS.filter((w) => w.category === name).length,
  }))
  .filter((c) => c.count > 0)
  .sort((a, b) => b.count - a.count);

export const CATEGORY_BY_NAME = new Map(CATEGORIES.map((c) => [c.name, c]));

export const DIFFICULTIES: DifficultyMeta[] = file.metadata.difficultyLevels;

export const difficultyMeta = (level: number): DifficultyMeta =>
  DIFFICULTIES.find((d) => d.level === level) ?? DIFFICULTIES[0];

export const SOUND_TYPES: Record<SoundType, { label: string; jp: string; description: string; color: string }> = {
  giongo: { label: 'Giongo', jp: '擬音語', description: 'Imitates actual sounds', color: '#1E88E5' },
  gitaigo: { label: 'Gitaigo', jp: '擬態語', description: 'Describes states, feelings & motion', color: '#8E24AA' },
};

export const DATA_VERSION = file.version;

export const slug = (s: string) => s.toLowerCase().replace(/[^a-z0-9]+/g, '-');
export const categoryFromSlug = (s: string) => CATEGORIES.find((c) => slug(c.name) === s);

/** Deterministic "word of the day" so every visitor sees the same word on a given date. */
export function wordOfTheDay(date = new Date()): Word {
  const key = date.getFullYear() * 10000 + (date.getMonth() + 1) * 100 + date.getDate();
  let h = key;
  h = ((h >>> 16) ^ h) * 0x45d9f3b;
  h = ((h >>> 16) ^ h) * 0x45d9f3b;
  h = (h >>> 16) ^ h;
  return WORDS[Math.abs(h) % WORDS.length];
}

/** Normalise romaji so "nyanya" matches "nyānyā". */
export const normalize = (s: string) =>
  s.normalize('NFD').replace(/[̀-ͯ]/g, '').toLowerCase();

/** Katakana ⇄ hiragana so a search for "わんわん" finds "ワンワン". */
export const toKatakana = (s: string) =>
  s.replace(/[ぁ-ゖ]/g, (ch) => String.fromCharCode(ch.charCodeAt(0) + 0x60));

export function searchWords(query: string, list: Word[] = WORDS): Word[] {
  const q = normalize(query.trim());
  if (!q) return list;
  const qk = toKatakana(query.trim());
  return list
    .map((w) => {
      let score = 0;
      if (w.japanese === qk || normalize(w.romaji) === q) score = 100;
      else if (w.japanese.includes(qk) || toKatakana(w.japanese).includes(qk)) score = 60;
      else if (normalize(w.romaji).startsWith(q)) score = 50;
      else if (normalize(w.romaji).includes(q)) score = 40;
      else if (normalize(w.meaning).includes(q)) score = 30;
      else if (w.tags.some((t) => normalize(t).includes(q))) score = 20;
      else if (normalize(w.subCategory).includes(q) || normalize(w.usageContext).includes(q)) score = 10;
      return { w, score };
    })
    .filter((x) => x.score > 0)
    .sort((a, b) => b.score - a.score)
    .map((x) => x.w);
}

export function shuffle<T>(arr: T[]): T[] {
  const a = [...arr];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(Math.random() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}
