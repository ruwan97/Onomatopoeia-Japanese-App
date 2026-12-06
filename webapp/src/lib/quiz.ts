import { CATEGORIES, DIFFICULTIES, WORDS, categoryFromSlug, difficultyMeta, shuffle, type Word } from './data';
import type { QuizMode, WordProgress } from '@/store/useAppStore';

export type QuestionType = 'meaningToWord' | 'wordToMeaning' | 'listening';

export interface Question {
  word: Word;
  type: QuestionType;
  options: string[];
  answer: number;
}

export interface QuizConfig {
  mode: QuizMode;
  label: string;
  pool: Word[];
  count: number;
  types: QuestionType[];
}

export const MODES: Record<QuizMode, { title: string; jp: string; blurb: string; color: string }> = {
  blitz: { title: 'Quick Blitz', jp: 'クイック', blurb: '10 random questions across every category.', color: '#F59E0B' },
  category: { title: 'Category Master', jp: 'カテゴリー', blurb: 'Focus on one theme until it sticks.', color: '#3B82F6' },
  level: { title: 'Level Up', jp: 'レベル', blurb: 'Pick a difficulty and climb.', color: '#10B981' },
  mixed: { title: 'Mixed Chaos', jp: 'ミックス', blurb: '20 questions, every format, no mercy.', color: '#EF4444' },
  listening: { title: 'Listening', jp: 'リスニング', blurb: 'Hear it, then pick the right word.', color: '#8B5CF6' },
  review: { title: 'Smart Review', jp: 'ふくしゅう', blurb: 'Your weakest and favourite words first.', color: '#EC4899' },
};

export function buildConfig(
  params: URLSearchParams,
  ctx: { progress: Record<string, WordProgress>; favorites: string[]; canListen: boolean },
): QuizConfig | { error: string } {
  const mode = (params.get('mode') ?? 'blitz') as QuizMode;
  const reading: QuestionType[] = ['meaningToWord', 'wordToMeaning'];
  const all: QuestionType[] = ctx.canListen ? [...reading, 'listening'] : reading;

  switch (mode) {
    case 'category': {
      const cat = categoryFromSlug(params.get('category') ?? '') ?? CATEGORIES[0];
      return { mode, label: cat.name, pool: WORDS.filter((w) => w.category === cat.name), count: 10, types: all };
    }
    case 'level': {
      const lvl = Number(params.get('level') ?? 1);
      // Levels 4–5 only have a few words, so treat "Advanced+" as ≥ the chosen level.
      const pool = WORDS.filter((w) => (lvl >= 3 ? w.difficulty >= lvl : w.difficulty === lvl));
      return { mode, label: difficultyMeta(lvl).name, pool: pool.length >= 4 ? pool : WORDS.filter((w) => w.difficulty >= 3), count: 10, types: all };
    }
    case 'mixed':
      return { mode, label: 'All words', pool: WORDS, count: 20, types: all };
    case 'listening':
      if (!ctx.canListen) return { error: 'Your browser has no Japanese voice installed, so listening questions are unavailable.' };
      return { mode, label: 'All words', pool: WORDS, count: 10, types: ['listening'] };
    case 'review': {
      const scored = WORDS.map((w) => {
        const p = ctx.progress[w.id];
        const acc = p && p.attempts ? p.correct / p.attempts : null;
        // Lower = more urgent. Missed words first, then favorites, then unseen.
        const urgency = acc !== null ? acc : ctx.favorites.includes(w.id) ? 1.1 : 1.5;
        return { w, urgency };
      }).sort((a, b) => a.urgency - b.urgency + (Math.random() - 0.5) * 0.05);
      return { mode, label: 'Weak spots', pool: scored.slice(0, 20).map((x) => x.w), count: 10, types: all };
    }
    case 'blitz':
    default:
      return { mode: 'blitz', label: 'All words', pool: WORDS, count: 10, types: reading };
  }
}

export function buildQuestions(cfg: QuizConfig): Question[] {
  const picked = shuffle(cfg.pool).slice(0, Math.min(cfg.count, cfg.pool.length));
  return picked.map((word) => {
    const type = cfg.types[Math.floor(Math.random() * cfg.types.length)];
    const field = type === 'wordToMeaning' ? 'meaning' : 'japanese';
    const correct = word[field];
    // Distractors: prefer same sound type (harder), always unique option text.
    const candidates = shuffle(WORDS.filter((w) => w.id !== word.id && w[field] !== correct));
    const sameType = candidates.filter((w) => w.soundType === word.soundType);
    const seen = new Set([correct]);
    const distractors: string[] = [];
    for (const w of [...sameType, ...candidates]) {
      if (distractors.length === 3) break;
      if (!seen.has(w[field])) {
        seen.add(w[field]);
        distractors.push(w[field]);
      }
    }
    const options = shuffle([correct, ...distractors]);
    return { word, type, options, answer: options.indexOf(correct) };
  });
}

export const LEVEL_CHOICES = DIFFICULTIES.filter((d) => d.level <= 3).map((d) => ({
  ...d,
  name: d.level === 3 ? `${d.name}+` : d.name,
  count: WORDS.filter((w) => (d.level >= 3 ? w.difficulty >= d.level : w.difficulty === d.level)).length,
}));
