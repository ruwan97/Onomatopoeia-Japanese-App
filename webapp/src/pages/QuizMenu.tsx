import { useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import clsx from 'clsx';
import { ArrowRight, Brain, Ear, Gauge, Layers, LayoutGrid, Shuffle, Target, Trophy, Zap, type LucideIcon } from 'lucide-react';
import { CATEGORIES, slug } from '@/lib/data';
import { LEVEL_CHOICES, MODES } from '@/lib/quiz';
import type { QuizMode } from '@/store/useAppStore';
import { useAppStore } from '@/store/useAppStore';
import { CategoryIcon, SectionHeader, useJapaneseVoice, usePageTitle } from '@/components/ui';

const ICONS: Record<QuizMode, LucideIcon> = { blitz: Zap, category: LayoutGrid, level: Gauge, mixed: Shuffle, listening: Ear, review: Target };

export default function QuizMenu() {
  usePageTitle('Practice');
  const navigate = useNavigate();
  const history = useAppStore((s) => s.quizHistory);
  const [picker, setPicker] = useState<'category' | 'level' | null>(null);
  const canListen = useJapaneseVoice();

  const best = history.length ? Math.max(...history.map((h) => Math.round((h.score / h.total) * 100))) : 0;
  const totalCorrect = history.reduce((a, h) => a + h.score, 0);

  const start = (mode: QuizMode) => {
    if (mode === 'category' || mode === 'level') setPicker(picker === mode ? null : mode);
    else navigate(`/quiz/play?mode=${mode}`);
  };

  return (
    <div>
      <h1 className="page-title">Practice</h1>
      <p className="mt-1 text-muted">Quizzes earn XP: +20 per correct answer, +100 for a perfect run.</p>

      <div className="mt-6 grid grid-cols-3 gap-3">
        <MiniStat icon={Trophy} label="Quizzes" value={history.length} />
        <MiniStat icon={Target} label="Best score" value={`${best}%`} />
        <MiniStat icon={Brain} label="Correct answers" value={totalCorrect} />
      </div>

      <Link to="/flashcards" className="card group mt-6 flex items-center gap-4 overflow-hidden bg-gradient-to-r from-violet-500 to-fuchsia-500 p-6 text-white transition hover:-translate-y-0.5 hover:shadow-xl">
        <span className="grid size-14 place-items-center rounded-2xl bg-white/20"><Layers className="size-7" /></span>
        <div className="flex-1">
          <h2 className="text-lg font-extrabold">Flashcards</h2>
          <p className="text-sm text-white/85">No pressure — flip cards, listen and sort what you know.</p>
        </div>
        <ArrowRight className="size-6 transition group-hover:translate-x-1" />
      </Link>

      <div className="mt-10"><SectionHeader title="Quiz modes" subtitle="Pick your challenge" /></div>
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {(Object.keys(MODES) as QuizMode[]).map((m) => {
          const meta = MODES[m];
          const Icon = ICONS[m];
          const disabled = m === 'listening' && !canListen;
          return (
            <div key={m} className={clsx('flex flex-col', (m === picker) && 'sm:col-span-2 lg:col-span-3')}>
              <button
                onClick={() => start(m)}
                disabled={disabled}
                aria-expanded={m === 'category' || m === 'level' ? picker === m : undefined}
                className={clsx('card group flex items-center gap-4 p-5 text-left transition hover:-translate-y-0.5 hover:shadow-xl disabled:opacity-50', picker === m && 'ring-2 ring-brand-400')}
              >
                <span className="grid size-12 shrink-0 place-items-center rounded-2xl text-white" style={{ background: meta.color, boxShadow: `0 10px 20px -8px ${meta.color}` }}>
                  <Icon className="size-6" />
                </span>
                <div className="flex-1">
                  <h3 className="font-extrabold">{meta.title} <span className="jp ml-1 text-xs text-muted">{meta.jp}</span></h3>
                  <p className="text-sm text-muted">{disabled ? 'Needs a Japanese voice in your browser.' : meta.blurb}</p>
                </div>
                <ArrowRight className={clsx('size-5 text-slate-400 transition group-hover:translate-x-1', picker === m && 'rotate-90')} />
              </button>

              {picker === 'category' && m === 'category' && (
                <div className="mt-3 grid animate-fade-up grid-cols-2 gap-2 sm:grid-cols-4 lg:grid-cols-7">
                  {CATEGORIES.map((c) => (
                    <Link key={c.name} to={`/quiz/play?mode=category&category=${slug(c.name)}`} className="card flex flex-col items-center gap-1.5 p-3 text-center text-sm font-bold transition hover:shadow-lg">
                      <span className="grid size-9 place-items-center rounded-xl" style={{ background: `${c.color}1A`, color: c.color }}><CategoryIcon name={c.name} className="size-5" /></span>
                      {c.name}
                    </Link>
                  ))}
                </div>
              )}
              {picker === 'level' && m === 'level' && (
                <div className="mt-3 grid animate-fade-up gap-2 sm:grid-cols-3">
                  {LEVEL_CHOICES.map((d) => (
                    <Link key={d.level} to={`/quiz/play?mode=level&level=${d.level}`} className="card flex items-center gap-3 p-4 font-bold transition hover:shadow-lg">
                      <span className="grid size-10 place-items-center rounded-xl text-lg font-extrabold text-white" style={{ background: d.color }}>{d.level}</span>
                      <span className="flex-1">{d.name}<span className="block text-xs font-semibold text-muted">{d.count} words</span></span>
                      <ArrowRight className="size-4 text-slate-400" />
                    </Link>
                  ))}
                </div>
              )}
            </div>
          );
        })}
      </div>

      {history.length > 0 && (
        <section className="mt-10">
          <SectionHeader title="Recent results" />
          <div className="card divide-y divide-slate-100 dark:divide-slate-800">
            {history.slice(0, 6).map((h) => {
              const pct = Math.round((h.score / h.total) * 100);
              return (
                <div key={h.at} className="flex items-center gap-4 px-5 py-3.5">
                  <span className="grid size-10 place-items-center rounded-xl text-xs font-extrabold text-white" style={{ background: MODES[h.mode].color }}>{pct}%</span>
                  <div className="flex-1">
                    <p className="text-sm font-extrabold">{MODES[h.mode].title} · {h.label}</p>
                    <p className="text-xs text-muted">{new Date(h.at).toLocaleString()} · {h.score}/{h.total}</p>
                  </div>
                  <span className="text-sm font-extrabold text-brand-600 dark:text-brand-300">+{h.xp} XP</span>
                </div>
              );
            })}
          </div>
        </section>
      )}
    </div>
  );
}

function MiniStat({ icon: Icon, label, value }: { icon: LucideIcon; label: string; value: string | number }) {
  return (
    <div className="card p-4 text-center">
      <Icon className="mx-auto size-5 text-brand-600 dark:text-brand-300" />
      <p className="mt-1 text-xl font-extrabold">{value}</p>
      <p className="text-xs font-semibold text-muted">{label}</p>
    </div>
  );
}
