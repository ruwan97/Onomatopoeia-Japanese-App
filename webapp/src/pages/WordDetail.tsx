import { useEffect } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import clsx from 'clsx';
import { ArrowLeft, ArrowRight, Check, Copy, Lightbulb, Share2, Tag } from 'lucide-react';
import { SOUND_TYPES, WORDS, WORD_BY_ID, WORD_BY_JAPANESE } from '@/lib/data';
import { speak } from '@/lib/speech';
import { mastery, useAppStore } from '@/store/useAppStore';
import {
  CategoryBadge, DifficultyBadge, FavoriteButton, Ring, SectionHeader, SoundTypeBadge, SpeakButton, WordCard,
  categoryColor, usePageTitle,
} from '@/components/ui';
import NotFound from './NotFound';

export default function WordDetail() {
  const { id = '' } = useParams();
  const navigate = useNavigate();
  const word = WORD_BY_ID.get(id);
  usePageTitle(word ? `${word.japanese} (${word.romaji})` : 'Not found');
  const markViewed = useAppStore((s) => s.markViewed);
  const toggleLearned = useAppStore((s) => s.toggleLearned);
  const isLearned = useAppStore((s) => s.learned.includes(id));
  const progress = useAppStore((s) => s.progress[id]);
  const { showRomaji, autoPlay, speechRate } = useAppStore((s) => s.settings);

  useEffect(() => {
    if (!word) return;
    markViewed(word.id);
    if (autoPlay) speak(word.japanese, { rate: speechRate });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [word?.id]);

  // ← / → keyboard navigation within the same category
  const siblings = word ? WORDS.filter((w) => w.category === word.category) : [];
  const idx = siblings.findIndex((w) => w.id === id);
  const prev = siblings[idx - 1];
  const next = siblings[idx + 1];
  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if ((e.target as HTMLElement)?.tagName === 'INPUT') return;
      if (e.key === 'ArrowLeft' && prev) navigate(`/word/${prev.id}`);
      if (e.key === 'ArrowRight' && next) navigate(`/word/${next.id}`);
      if (e.key === ' ' && word) {
        e.preventDefault();
        speak(word.japanese, { rate: speechRate });
      }
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [prev, next, word, navigate, speechRate]);

  if (!word) return <NotFound />;

  const color = categoryColor(word.category);
  const m = mastery(progress);
  const related = WORDS.filter((w) => w.id !== word.id && w.subCategory === word.subCategory && w.category === word.category).slice(0, 4);
  const relatedFill = related.length < 4 ? WORDS.filter((w) => w.id !== word.id && w.category === word.category && !related.includes(w)).slice(0, 4 - related.length) : [];

  const share = async () => {
    const url = window.location.href;
    const text = `${word.japanese} (${word.romaji}) — ${word.meaning}`;
    if (navigator.share) await navigator.share({ title: word.japanese, text, url }).catch(() => {});
    else await navigator.clipboard?.writeText(`${text}\n${url}`);
  };

  return (
    <div className="mx-auto max-w-4xl">
      <button onClick={() => (history.length > 1 ? navigate(-1) : navigate('/explore'))} className="btn-ghost -ml-3 mb-3 px-3">
        <ArrowLeft className="size-4" /> Back
      </button>

      <article className="card overflow-hidden">
        <div className="relative px-6 pb-8 pt-10 text-center sm:px-10" style={{ background: `linear-gradient(180deg, ${color}14, transparent)` }}>
          <div className="absolute right-4 top-4 flex gap-1">
            <button onClick={share} className="grid size-9 place-items-center rounded-full text-slate-400 transition hover:bg-slate-100 hover:text-slate-700 dark:hover:bg-slate-800" aria-label="Share">
              <Share2 className="size-[18px]" />
            </button>
            <FavoriteButton id={word.id} />
          </div>
          <div className="flex flex-wrap justify-center gap-2">
            <CategoryBadge name={word.category} link />
            <SoundTypeBadge type={word.soundType} />
            <DifficultyBadge level={word.difficulty} />
          </div>
          <h1 className="jp mt-6 text-6xl font-extrabold tracking-wider sm:text-7xl" style={{ color }}>{word.japanese}</h1>
          {showRomaji && <p className="mt-2 text-xl font-bold text-muted">{word.romaji}</p>}
          <div className="mt-6 flex justify-center">
            <SpeakButton text={word.japanese} size="lg" />
          </div>
          <p className="mx-auto mt-6 max-w-xl text-2xl font-extrabold">{word.meaning}</p>
          {word.subCategory && <p className="mt-1 text-sm font-semibold text-muted">{word.subCategory}</p>}
        </div>

        <div className="grid gap-6 border-t border-slate-100 p-6 sm:p-8 md:grid-cols-5 dark:border-slate-800">
          <div className="space-y-6 md:col-span-3">
            <section>
              <h2 className="mb-2 text-xs font-extrabold uppercase tracking-widest text-muted">Example</h2>
              <div className="rounded-2xl bg-slate-50 p-5 dark:bg-slate-800/60">
                <div className="flex items-start gap-3">
                  <SpeakButton text={word.exampleSentence} size="sm" label="Play example sentence" />
                  <div>
                    <p className="jp text-xl font-bold leading-relaxed">
                      <Highlight text={word.exampleSentence} term={word.japanese} color={color} />
                    </p>
                    <p className="mt-1 text-muted">{word.exampleTranslation}</p>
                  </div>
                </div>
              </div>
            </section>

            {word.usageContext && (
              <section>
                <h2 className="mb-2 text-xs font-extrabold uppercase tracking-widest text-muted">How it’s used</h2>
                <p className="flex gap-3 rounded-2xl border border-amber-200/70 bg-amber-50/70 p-4 text-amber-900 dark:border-amber-500/20 dark:bg-amber-500/10 dark:text-amber-200">
                  <Lightbulb className="mt-0.5 size-5 shrink-0" />
                  <span>{word.usageContext}</span>
                </p>
                <p className="mt-3 text-sm text-muted">
                  <strong className="text-ink dark:text-slate-200">{SOUND_TYPES[word.soundType].label}</strong> ({SOUND_TYPES[word.soundType].jp}): {SOUND_TYPES[word.soundType].description.toLowerCase()}.
                </p>
              </section>
            )}

            {word.similarWords.length > 0 && (
              <section>
                <h2 className="mb-2 text-xs font-extrabold uppercase tracking-widest text-muted">Similar words</h2>
                <div className="flex flex-wrap gap-2">
                  {word.similarWords.map((s) => {
                    const match = WORD_BY_JAPANESE.get(s);
                    const cls = 'jp inline-flex items-center gap-2 rounded-2xl px-4 py-2 text-lg font-bold ring-1 transition';
                    return match ? (
                      <Link key={s} to={`/word/${match.id}`} className={clsx(cls, 'bg-brand-50 text-brand-700 ring-brand-200 hover:bg-brand-100 dark:bg-brand-500/10 dark:text-brand-300 dark:ring-brand-500/30')}>
                        {s} <ArrowRight className="size-4" />
                      </Link>
                    ) : (
                      <button key={s} onClick={() => speak(s, { rate: speechRate })} className={clsx(cls, 'bg-white ring-slate-200 hover:bg-slate-50 dark:bg-slate-900 dark:ring-slate-700')} title="Play">
                        {s}
                      </button>
                    );
                  })}
                </div>
              </section>
            )}

            {word.tags.length > 0 && (
              <section className="flex flex-wrap items-center gap-2">
                <Tag className="size-4 text-slate-400" />
                {word.tags.map((t) => (
                  <Link key={t} to={`/explore?q=${encodeURIComponent(t)}`} className="chip bg-slate-100 text-slate-600 hover:bg-slate-200 dark:bg-slate-800 dark:text-slate-300">
                    #{t}
                  </Link>
                ))}
              </section>
            )}
          </div>

          <aside className="space-y-4 md:col-span-2">
            <div className="rounded-3xl bg-slate-50 p-5 dark:bg-slate-800/60">
              <div className="flex items-center gap-4">
                <Ring value={m / 100} size={72} color={color}>
                  <span className="text-sm font-extrabold">{m}%</span>
                </Ring>
                <div className="text-sm">
                  <p className="font-extrabold">Mastery</p>
                  <p className="text-muted">
                    {progress?.attempts ? `${progress.correct}/${progress.attempts} correct in quizzes` : 'Not quizzed yet'}
                  </p>
                  <p className="text-muted">Viewed {progress?.views ?? 1}×</p>
                </div>
              </div>
              <button
                onClick={() => toggleLearned(word.id)}
                className={clsx('btn mt-4 w-full', isLearned ? 'bg-emerald-500 text-white hover:bg-emerald-600' : 'btn-soft')}
                aria-pressed={isLearned}
              >
                <Check className="size-4" /> {isLearned ? 'Learned' : 'Mark as learned'}
              </button>
              <button onClick={() => navigator.clipboard?.writeText(word.japanese)} className="btn-ghost mt-2 w-full">
                <Copy className="size-4" /> Copy {word.japanese}
              </button>
            </div>
            <div className="flex gap-2">
              {prev ? (
                <Link to={`/word/${prev.id}`} className="btn-soft flex-1" title="Previous (←)"><ArrowLeft className="size-4" /> <span className="jp truncate">{prev.japanese}</span></Link>
              ) : <span className="flex-1" />}
              {next && (
                <Link to={`/word/${next.id}`} className="btn-soft flex-1" title="Next (→)"><span className="jp truncate">{next.japanese}</span> <ArrowRight className="size-4" /></Link>
              )}
            </div>
            <p className="hidden text-center text-xs text-muted md:block">Tip: ← → to browse · Space to listen</p>
          </aside>
        </div>
      </article>

      {[...related, ...relatedFill].length > 0 && (
        <section className="mt-10">
          <SectionHeader title={`More from ${word.category}`} />
          <div className="grid gap-4 sm:grid-cols-2">
            {[...related, ...relatedFill].map((w, i) => <WordCard key={w.id} word={w} index={i} />)}
          </div>
        </section>
      )}
    </div>
  );
}

function Highlight({ text, term, color }: { text: string; term: string; color: string }) {
  const i = text.indexOf(term);
  if (i < 0) return <>{text}</>;
  return (
    <>
      {text.slice(0, i)}
      <mark className="rounded-md px-0.5" style={{ background: `${color}26`, color: 'inherit' }}>{term}</mark>
      {text.slice(i + term.length)}
    </>
  );
}
