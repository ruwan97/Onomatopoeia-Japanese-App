import { useCallback, useEffect, useMemo, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import clsx from 'clsx';
import { ArrowLeft, Check, Layers, RotateCcw, Shuffle, X } from 'lucide-react';
import { CATEGORIES, WORDS, categoryFromSlug, shuffle, slug } from '@/lib/data';
import { speak } from '@/lib/speech';
import { useAppStore } from '@/store/useAppStore';
import Mascot from '@/components/Mascot';
import { CategoryBadge, EmptyState, ProgressBar, SpeakButton, categoryColor, usePageTitle } from '@/components/ui';

const SESSION = 15;

export default function Flashcards() {
  usePageTitle('Flashcards');
  const [params, setParams] = useSearchParams();
  const catSlug = params.get('category') ?? '';
  const set = params.get('set') ?? '';
  const cat = categoryFromSlug(catSlug);
  const { favorites, learned, settings, recordFlashcards } = useAppStore();

  const pool = useMemo(() => {
    if (set === 'favorites') return WORDS.filter((w) => favorites.includes(w.id));
    const base = cat ? WORDS.filter((w) => w.category === cat.name) : WORDS;
    // Prioritise words not learned yet.
    const fresh = base.filter((w) => !learned.includes(w.id));
    return fresh.length >= 5 ? fresh : base;
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [cat, set]);

  const [seed, setSeed] = useState(0);
  const deck = useMemo(() => shuffle(pool).slice(0, SESSION), [pool, seed]);
  const [i, setI] = useState(0);
  const [flipped, setFlipped] = useState(false);
  const [known, setKnown] = useState<string[]>([]);
  const [again, setAgain] = useState<string[]>([]);
  const [xpEarned, setXpEarned] = useState<number | null>(null);

  const done = i >= deck.length;
  const card = deck[i];

  const restart = () => {
    setSeed((s) => s + 1);
    setI(0);
    setFlipped(false);
    setKnown([]);
    setAgain([]);
    setXpEarned(null);
  };

  const answer = useCallback(
    (ok: boolean) => {
      if (!card) return;
      if (ok) setKnown((k) => [...k, card.id]);
      else setAgain((a) => [...a, card.id]);
      setFlipped(false);
      setTimeout(() => setI((x) => x + 1), 120);
    },
    [card],
  );

  useEffect(() => {
    if (done && xpEarned === null && deck.length) setXpEarned(recordFlashcards(known));
  }, [done, xpEarned, deck.length, known, recordFlashcards]);

  useEffect(() => {
    if (card && settings.autoPlay && !flipped) speak(card.japanese, { rate: settings.speechRate });
  }, [card, settings.autoPlay, settings.speechRate, flipped]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (done) return;
      if (e.key === ' ' || e.key === 'Enter') {
        e.preventDefault();
        setFlipped((f) => !f);
      } else if (e.key === 'ArrowRight' && flipped) answer(true);
      else if (e.key === 'ArrowLeft' && flipped) answer(false);
      else if (e.key.toLowerCase() === 'p' && card) speak(card.japanese, { rate: settings.speechRate });
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [answer, done, flipped, card, settings.speechRate]);

  const title = set === 'favorites' ? 'Favorites' : cat?.name ?? 'All words';

  return (
    <div className="mx-auto max-w-2xl">
      <div className="mb-5 flex flex-wrap items-center gap-3">
        <Link to={cat ? `/categories/${slug(cat.name)}` : '/quiz'} className="btn-ghost -ml-3 px-3"><ArrowLeft className="size-4" /> Back</Link>
        <h1 className="text-xl font-extrabold">Flashcards · {title}</h1>
        <label className="ml-auto">
          <span className="sr-only">Deck</span>
          <select
            className="rounded-2xl bg-white py-2 pl-3 pr-8 text-sm font-bold ring-1 ring-slate-200 dark:bg-slate-900 dark:ring-slate-700"
            value={set === 'favorites' ? '__fav' : catSlug}
            onChange={(e) => {
              const v = e.target.value;
              setParams(v === '__fav' ? { set: 'favorites' } : v ? { category: v } : {});
              restart();
            }}
          >
            <option value="">All words</option>
            <option value="__fav">My favorites ({favorites.length})</option>
            {CATEGORIES.map((c) => <option key={c.name} value={slug(c.name)}>{c.name}</option>)}
          </select>
        </label>
      </div>

      {!deck.length ? (
        <EmptyState icon={Layers} title="No cards in this deck" body="Add some favorites first, or pick another deck." action={<Link to="/explore" className="btn-primary">Explore words</Link>} />
      ) : done ? (
        <div className="card animate-pop p-8 text-center">
          <Mascot mood={known.length === deck.length ? 'wow' : 'happy'} size={110} className="mx-auto" />
          <p className="jp mt-2 text-5xl font-extrabold text-brand-600 dark:text-brand-300">{known.length === deck.length ? 'バッチリ!' : 'おつかれさま!'}</p>
          <h2 className="mt-3 text-2xl font-extrabold">Session complete</h2>
          <p className="mt-1 text-muted">+{xpEarned ?? 0} XP · words you knew are marked as learned</p>
          <div className="mx-auto mt-6 grid max-w-sm grid-cols-2 gap-3">
            <div className="rounded-2xl bg-emerald-50 p-4 dark:bg-emerald-500/10">
              <p className="text-3xl font-extrabold text-emerald-600">{known.length}</p>
              <p className="text-sm font-bold text-emerald-700 dark:text-emerald-300">Knew it</p>
            </div>
            <div className="rounded-2xl bg-amber-50 p-4 dark:bg-amber-500/10">
              <p className="text-3xl font-extrabold text-amber-600">{again.length}</p>
              <p className="text-sm font-bold text-amber-700 dark:text-amber-300">Still learning</p>
            </div>
          </div>
          {again.length > 0 && (
            <div className="mt-6 flex flex-wrap justify-center gap-2">
              {again.map((id) => {
                const w = WORDS.find((x) => x.id === id)!;
                return <Link key={id} to={`/word/${id}`} className="jp rounded-xl bg-slate-100 px-3 py-1.5 font-bold hover:bg-slate-200 dark:bg-slate-800">{w.japanese}</Link>;
              })}
            </div>
          )}
          <div className="mt-8 flex flex-wrap justify-center gap-3">
            <button className="btn-primary" onClick={restart}><Shuffle className="size-4" /> New deck</button>
            <Link to="/quiz" className="btn-soft">Take a quiz</Link>
          </div>
        </div>
      ) : (
        <>
          <div className="mb-4 flex items-center gap-3">
            <ProgressBar value={i / deck.length} />
            <span className="shrink-0 text-sm font-bold text-muted">{i + 1}/{deck.length}</span>
          </div>

          <div className="flip h-[24rem] sm:h-[26rem]">
            <div
              role="button"
              tabIndex={0}
              aria-label={flipped ? 'Show front' : 'Reveal meaning'}
              onClick={() => setFlipped((f) => !f)}
              className={clsx('flip-inner relative h-full w-full cursor-pointer', flipped && 'flipped')}
            >
              {/* Front */}
              <div className="flip-face card absolute inset-0 flex flex-col items-center justify-center p-8 text-center">
                <span className="absolute inset-x-0 top-0 h-1.5 rounded-t-3xl" style={{ background: categoryColor(card.category) }} />
                <CategoryBadge name={card.category} />
                <p className="jp mt-8 text-6xl font-extrabold tracking-wider sm:text-7xl">{card.japanese}</p>
                {settings.showRomaji && <p className="mt-3 text-lg font-bold text-muted">{card.romaji}</p>}
                <div className="mt-8"><SpeakButton text={card.japanese} size="md" /></div>
                <p className="absolute bottom-5 text-xs font-bold text-muted">Tap or press Space to flip</p>
              </div>
              {/* Back */}
              <div className="flip-face flip-back card absolute inset-0 flex flex-col items-center justify-center p-8 text-center">
                <p className="jp text-3xl font-extrabold" style={{ color: categoryColor(card.category) }}>{card.japanese}</p>
                <p className="mt-4 text-2xl font-extrabold">{card.meaning}</p>
                <div className="mt-6 w-full rounded-2xl bg-slate-50 p-4 dark:bg-slate-800/60">
                  <p className="jp text-lg font-bold">{card.exampleSentence}</p>
                  <p className="text-sm text-muted">{card.exampleTranslation}</p>
                </div>
                {card.usageContext && <p className="mt-4 line-clamp-2 text-sm text-muted">{card.usageContext}</p>}
              </div>
            </div>
          </div>

          <div className={clsx('mt-6 grid grid-cols-2 gap-3 transition', !flipped && 'pointer-events-none opacity-40')}>
            <button className="btn h-14 bg-amber-100 text-amber-800 hover:bg-amber-200 dark:bg-amber-500/15 dark:text-amber-300" onClick={() => answer(false)} disabled={!flipped}>
              <RotateCcw className="size-5" /> Still learning
            </button>
            <button className="btn h-14 bg-emerald-500 text-white shadow-lg shadow-emerald-500/30 hover:bg-emerald-600" onClick={() => answer(true)} disabled={!flipped}>
              <Check className="size-5" /> I knew it
            </button>
          </div>
          <p className="mt-3 hidden text-center text-xs text-muted sm:block">
            Space flip · ← still learning · → knew it · P play
          </p>
          <div className="mt-4 flex justify-center">
            <button className="btn-ghost text-xs" onClick={() => setI(deck.length)}><X className="size-3.5" /> End session</button>
          </div>
        </>
      )}
    </div>
  );
}
