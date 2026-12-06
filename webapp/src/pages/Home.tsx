import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, BookOpenCheck, Brain, Flame, Layers, Search, Sparkles, Star, Zap } from 'lucide-react';
import { CATEGORIES, SOUND_TYPES, WORDS, WORD_BY_ID, slug, wordOfTheDay } from '@/lib/data';
import { levelInfo, useAppStore } from '@/store/useAppStore';
import Mascot from '@/components/Mascot';
import {
  CategoryBadge, CategoryIcon, DifficultyBadge, FavoriteButton, ProgressBar, SectionHeader, SoundTypeBadge,
  SpeakButton, WordCard, usePageTitle,
} from '@/components/ui';

// [text, top %, left %, size rem, rotation°] — decorative background words
const HERO_SAMPLES: [string, number, number, number, number][] = [
  ['ワンワン', 8, 56, 2.2, -6],
  ['キラキラ', 6, 78, 3, 8],
  ['ドキドキ', 40, 54, 2.6, -4],
];

export default function Home() {
  usePageTitle('');
  const navigate = useNavigate();
  const [q, setQ] = useState('');
  const wotd = wordOfTheDay();
  const { xp, streak, learned, favorites, recent, displayName, settings } = useAppStore();
  const lvl = levelInfo(xp);
  const recentWords = recent.map((id) => WORD_BY_ID.get(id)).filter(Boolean).slice(0, 4) as typeof WORDS;
  const beginner = WORDS.filter((w) => w.difficulty === 1).slice(0, 4);

  return (
    <div className="space-y-12">
      {/* Hero */}
      <section className="relative overflow-hidden rounded-[2rem] bg-gradient-to-br from-brand-500 via-brand-600 to-brand-800 px-6 py-10 text-white shadow-2xl shadow-brand-700/30 sm:px-10 sm:py-14">
        <div aria-hidden className="pointer-events-none absolute inset-0 hidden select-none lg:block">
          {HERO_SAMPLES.map(([s, top, left, size, rot]) => (
            <span
              key={s}
              className="jp absolute whitespace-nowrap font-extrabold text-white/10"
              style={{ top: `${top}%`, left: `${left}%`, fontSize: `${size}rem`, transform: `rotate(${rot}deg)` }}
            >
              {s}
            </span>
          ))}
        </div>
        <div aria-hidden className="pointer-events-none absolute bottom-6 right-10 hidden lg:block">
          <div className="relative">
            <span className="jp absolute -left-24 top-2 rotate-[-6deg] rounded-2xl bg-white px-3 py-1.5 text-lg font-extrabold text-brand-700 shadow-lg">
              {wotd.japanese}!
            </span>
            <Mascot mood="happy" size={210} className="drop-shadow-2xl" />
          </div>
        </div>
        <div className="relative max-w-xl">
          <p className="chip bg-white/15 py-1 text-white backdrop-blur">
            <Sparkles className="size-3.5" /> {WORDS.length} words · free · works offline
          </p>
          <h1 className="mt-4 text-3xl font-extrabold leading-tight tracking-tight sm:text-5xl">
            {displayName ? `おかえり, ${displayName}!` : 'Hear Japanese the way Japanese hear it.'}
          </h1>
          <p className="mt-3 text-base text-white/85 sm:text-lg">
            Learn <span className="jp font-bold">擬音語</span> (sounds) and <span className="jp font-bold">擬態語</span> (feelings &amp; states) — with audio,
            example sentences, flashcards and quizzes.
          </p>
          <form
            className="mt-6 flex gap-2"
            onSubmit={(e) => {
              e.preventDefault();
              navigate(`/explore${q.trim() ? `?q=${encodeURIComponent(q.trim())}` : ''}`);
            }}
          >
            <label className="relative flex-1">
              <span className="sr-only">Search</span>
              <Search className="absolute left-4 top-1/2 size-5 -translate-y-1/2 text-slate-400" />
              <input
                value={q}
                onChange={(e) => setQ(e.target.value)}
                placeholder="dog, doki, ドキドキ…"
                className="input border-transparent pl-11 text-ink shadow-lg focus:ring-white/30"
              />
            </label>
            <button className="btn rounded-2xl bg-white px-5 text-brand-700 shadow-lg hover:bg-brand-50">Search</button>
          </form>
        </div>
      </section>

      {/* Progress strip */}
      <section className="grid grid-cols-2 gap-3 sm:grid-cols-4">
        <Stat icon={Star} label={`Level ${lvl.level}`} value={`${xp} XP`} tone="#1E7EE0">
          <ProgressBar value={lvl.pct} className="mt-2" />
        </Stat>
        <Stat icon={Flame} label="Day streak" value={String(streak)} tone="#F97316" />
        <Stat icon={BookOpenCheck} label="Learned" value={`${learned.length}/${WORDS.length}`} tone="#10B981" />
        <Stat icon={Star} label="Favorites" value={String(favorites.length)} tone="#F43F5E" />
      </section>

      {/* Word of the day + quick actions */}
      <section className="grid gap-5 lg:grid-cols-5">
        <article className="card relative overflow-hidden p-6 sm:p-8 lg:col-span-3">
          <div className="flex items-center justify-between">
            <p className="text-xs font-extrabold uppercase tracking-widest text-brand-600 dark:text-brand-300">Word of the day</p>
            <FavoriteButton id={wotd.id} />
          </div>
          <div className="mt-4 flex items-center gap-5">
            <SpeakButton text={wotd.japanese} size="lg" />
            <div className="min-w-0">
              <h2 className="jp text-4xl font-extrabold tracking-wide sm:text-5xl">{wotd.japanese}</h2>
              {settings.showRomaji && <p className="mt-1 font-semibold text-muted">{wotd.romaji}</p>}
            </div>
          </div>
          <p className="mt-5 text-lg font-bold">{wotd.meaning}</p>
          <div className="mt-4 rounded-2xl bg-slate-50 p-4 dark:bg-slate-800/60">
            <div className="flex items-start gap-3">
              <SpeakButton text={wotd.exampleSentence} size="sm" label="Play example sentence" />
              <div>
                <p className="jp text-lg font-bold">{wotd.exampleSentence}</p>
                <p className="text-sm text-muted">{wotd.exampleTranslation}</p>
              </div>
            </div>
          </div>
          <div className="mt-5 flex flex-wrap items-center gap-2">
            <CategoryBadge name={wotd.category} link />
            <SoundTypeBadge type={wotd.soundType} />
            <DifficultyBadge level={wotd.difficulty} />
            <Link to={`/word/${wotd.id}`} className="ml-auto inline-flex items-center gap-1 text-sm font-extrabold text-brand-600 hover:gap-2 transition-all dark:text-brand-300">
              Details <ArrowRight className="size-4" />
            </Link>
          </div>
        </article>

        <div className="grid gap-4 lg:col-span-2">
          <QuickAction to="/quiz/play?mode=blitz" icon={Zap} title="Quick Blitz" body="10 random questions — the fastest way to warm up." color="#F59E0B" />
          <QuickAction to="/flashcards" icon={Layers} title="Flashcards" body="Flip, listen and sort what you know." color="#8B5CF6" />
          <QuickAction to="/quiz/play?mode=listening" icon={Brain} title="Listening challenge" body="Hear the sound, pick the word." color="#10B981" />
        </div>
      </section>

      {/* Sound types explainer */}
      <section className="grid gap-4 sm:grid-cols-2">
        {(Object.keys(SOUND_TYPES) as Array<keyof typeof SOUND_TYPES>).map((k) => {
          const t = SOUND_TYPES[k];
          const n = WORDS.filter((w) => w.soundType === k).length;
          return (
            <Link key={k} to={`/explore?type=${k}`} className="card group flex items-center gap-5 p-6 transition hover:-translate-y-0.5 hover:shadow-xl">
              <span className="jp grid size-16 shrink-0 place-items-center rounded-2xl text-2xl font-extrabold" style={{ background: `${t.color}14`, color: t.color }}>
                {t.jp.slice(0, 2)}
              </span>
              <div className="flex-1">
                <h3 className="font-extrabold">
                  {t.label} <span className="jp text-muted">{t.jp}</span>
                </h3>
                <p className="text-sm text-muted">{t.description} · {n} words</p>
              </div>
              <ArrowRight className="size-5 text-slate-400 transition group-hover:translate-x-1" />
            </Link>
          );
        })}
      </section>

      {/* Categories */}
      <section>
        <SectionHeader title="Browse by category" subtitle={`${CATEGORIES.length} themes`} action={<Link to="/categories" className="btn-ghost">All <ArrowRight className="size-4" /></Link>} />
        <div className="-mx-4 flex snap-x gap-3 overflow-x-auto px-4 pb-2 sm:mx-0 sm:grid sm:grid-cols-4 sm:overflow-visible sm:px-0 lg:grid-cols-7">
          {CATEGORIES.slice(0, 7).map((c) => (
            <Link
              key={c.name}
              to={`/categories/${slug(c.name)}`}
              className="card flex min-w-28 snap-start flex-col items-center gap-2 p-4 text-center transition hover:-translate-y-0.5 hover:shadow-xl"
            >
              <span className="grid size-12 place-items-center rounded-2xl" style={{ background: `${c.color}1A`, color: c.color }}>
                <CategoryIcon name={c.name} className="size-6" />
              </span>
              <span className="text-sm font-extrabold">{c.name}</span>
              <span className="text-xs text-muted">{c.count} words</span>
            </Link>
          ))}
        </div>
      </section>

      {/* Continue / start */}
      <section>
        {recentWords.length > 0 ? (
          <>
            <SectionHeader title="Pick up where you left off" action={<Link to="/library?tab=recent" className="btn-ghost">History <ArrowRight className="size-4" /></Link>} />
            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {recentWords.map((w, i) => <WordCard key={w.id} word={w} index={i} />)}
            </div>
          </>
        ) : (
          <>
            <SectionHeader title="Start here" subtitle="Beginner-friendly words everyone in Japan knows" action={<Link to="/explore?level=1" className="btn-ghost">More <ArrowRight className="size-4" /></Link>} />
            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
              {beginner.map((w, i) => <WordCard key={w.id} word={w} index={i} />)}
            </div>
          </>
        )}
      </section>
    </div>
  );
}

function Stat({ icon: Icon, label, value, tone, children }: { icon: typeof Star; label: string; value: string; tone: string; children?: React.ReactNode }) {
  return (
    <div className="card p-4">
      <div className="flex items-center gap-3">
        <span className="grid size-10 place-items-center rounded-2xl" style={{ background: `${tone}1A`, color: tone }}>
          <Icon className="size-5" />
        </span>
        <div className="min-w-0">
          <p className="truncate text-lg font-extrabold leading-tight">{value}</p>
          <p className="truncate text-xs font-semibold text-muted">{label}</p>
        </div>
      </div>
      {children}
    </div>
  );
}

function QuickAction({ to, icon: Icon, title, body, color }: { to: string; icon: typeof Star; title: string; body: string; color: string }) {
  return (
    <Link to={to} className="card group flex items-center gap-4 p-5 transition hover:-translate-y-0.5 hover:shadow-xl">
      <span className="grid size-12 shrink-0 place-items-center rounded-2xl text-white shadow-lg" style={{ background: color, boxShadow: `0 10px 20px -8px ${color}` }}>
        <Icon className="size-6" />
      </span>
      <div className="flex-1">
        <h3 className="font-extrabold">{title}</h3>
        <p className="text-sm text-muted">{body}</p>
      </div>
      <ArrowRight className="size-5 text-slate-400 transition group-hover:translate-x-1" />
    </Link>
  );
}
