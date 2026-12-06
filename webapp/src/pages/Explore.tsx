import { useMemo } from 'react';
import { useSearchParams } from 'react-router-dom';
import clsx from 'clsx';
import { SearchX, Search, X } from 'lucide-react';
import { CATEGORIES, DIFFICULTIES, SOUND_TYPES, WORDS, normalize, searchWords, type SoundType } from '@/lib/data';
import { EmptyState, WordGrid, usePageTitle } from '@/components/ui';

type Sort = 'relevance' | 'az' | 'easy' | 'hard';

export default function Explore() {
  usePageTitle('Explore');
  const [params, setParams] = useSearchParams();
  const q = params.get('q') ?? '';
  const category = params.get('category') ?? '';
  const level = Number(params.get('level') ?? 0);
  const type = (params.get('type') ?? '') as SoundType | '';
  const sort = (params.get('sort') ?? 'relevance') as Sort;

  const set = (key: string, value: string | number | null) => {
    const next = new URLSearchParams(params);
    if (value === null || value === '' || value === 0) next.delete(key);
    else next.set(key, String(value));
    setParams(next, { replace: true });
  };

  const results = useMemo(() => {
    let list = WORDS.filter(
      (w) => (!category || w.category === category) && (!level || w.difficulty === level) && (!type || w.soundType === type),
    );
    list = searchWords(q, list);
    if (sort === 'az') list = [...list].sort((a, b) => normalize(a.romaji).localeCompare(normalize(b.romaji)));
    if (sort === 'easy') list = [...list].sort((a, b) => a.difficulty - b.difficulty);
    if (sort === 'hard') list = [...list].sort((a, b) => b.difficulty - a.difficulty);
    return list;
  }, [q, category, level, type, sort]);

  const activeFilters = [category, level, type].filter(Boolean).length;

  return (
    <div>
      <h1 className="page-title">Explore</h1>
      <p className="mt-1 text-muted">Search in English, romaji, hiragana or katakana.</p>

      <div className="sticky top-16 z-20 -mx-4 mt-5 bg-canvas/85 px-4 py-3 backdrop-blur-xl sm:-mx-6 sm:px-6 dark:bg-slate-950/85">
        <label className="relative block">
          <span className="sr-only">Search onomatopoeia</span>
          <Search className="absolute left-4 top-1/2 size-5 -translate-y-1/2 text-slate-400" />
          <input
            autoFocus={!q}
            value={q}
            onChange={(e) => set('q', e.target.value)}
            placeholder="rain, kira, ふわふわ…"
            className="input pl-11 pr-11"
            type="search"
          />
          {q && (
            <button aria-label="Clear search" onClick={() => set('q', null)} className="absolute right-3 top-1/2 grid size-7 -translate-y-1/2 place-items-center rounded-full text-slate-400 hover:bg-slate-100 dark:hover:bg-slate-800">
              <X className="size-4" />
            </button>
          )}
        </label>

        <div className="mt-3 flex flex-wrap items-center gap-2">
          <Select label="Category" value={category} onChange={(v) => set('category', v)} options={[['', 'All categories'], ...CATEGORIES.map((c) => [c.name, `${c.name} (${c.count})`] as [string, string])]} />
          <Select label="Difficulty" value={String(level || '')} onChange={(v) => set('level', v)} options={[['', 'Any level'], ...DIFFICULTIES.map((d) => [String(d.level), d.name] as [string, string])]} />
          <div className="flex rounded-2xl bg-white p-1 shadow-sm ring-1 ring-slate-200 dark:bg-slate-900 dark:ring-slate-700" role="group" aria-label="Sound type">
            {([['', 'All'], ['giongo', SOUND_TYPES.giongo.label], ['gitaigo', SOUND_TYPES.gitaigo.label]] as const).map(([v, l]) => (
              <button
                key={v}
                onClick={() => set('type', v)}
                aria-pressed={type === v}
                className={clsx('rounded-xl px-3 py-1.5 text-sm font-bold transition', type === v ? 'bg-brand-600 text-white' : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800')}
              >
                {l}
              </button>
            ))}
          </div>
          <Select label="Sort" value={sort} onChange={(v) => set('sort', v === 'relevance' ? null : v)} options={[['relevance', 'Relevance'], ['az', 'A → Z (romaji)'], ['easy', 'Easiest first'], ['hard', 'Hardest first']]} />
          {activeFilters > 0 && (
            <button className="btn-ghost px-3 py-1.5" onClick={() => setParams(q ? { q } : {}, { replace: true })}>
              <X className="size-4" /> Clear filters
            </button>
          )}
        </div>
      </div>

      <p className="mb-4 mt-3 text-sm font-semibold text-muted" aria-live="polite">
        {results.length} {results.length === 1 ? 'word' : 'words'}
      </p>

      {results.length ? (
        <WordGrid words={results} />
      ) : (
        <EmptyState
          icon={SearchX}
          title="No matches"
          body="Try a different spelling, an English meaning, or clear the filters."
          action={<button className="btn-soft" onClick={() => setParams({}, { replace: true })}>Reset search</button>}
        />
      )}
    </div>
  );
}

function Select({ label, value, onChange, options }: { label: string; value: string; onChange: (v: string) => void; options: [string, string][] }) {
  return (
    <label className="relative">
      <span className="sr-only">{label}</span>
      <select
        value={value}
        onChange={(e) => onChange(e.target.value)}
        className={clsx(
          'appearance-none rounded-2xl bg-white py-2 pl-3.5 pr-9 text-sm font-bold shadow-sm ring-1 ring-slate-200 outline-none focus:ring-2 focus:ring-brand-400 dark:bg-slate-900 dark:ring-slate-700',
          value && value !== 'relevance' && 'text-brand-700 ring-brand-300 dark:text-brand-300',
        )}
      >
        {options.map(([v, l]) => (
          <option key={v} value={v}>{l}</option>
        ))}
      </select>
      <svg className="pointer-events-none absolute right-3 top-1/2 size-4 -translate-y-1/2 text-slate-400" viewBox="0 0 20 20" fill="currentColor" aria-hidden>
        <path d="M5.3 7.3a1 1 0 0 1 1.4 0L10 10.6l3.3-3.3a1 1 0 1 1 1.4 1.4l-4 4a1 1 0 0 1-1.4 0l-4-4a1 1 0 0 1 0-1.4z" />
      </svg>
    </label>
  );
}
