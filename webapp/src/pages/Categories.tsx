import { useMemo, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import clsx from 'clsx';
import { ArrowLeft, ArrowRight, GraduationCap, Layers } from 'lucide-react';
import { CATEGORIES, WORDS, categoryFromSlug, slug } from '@/lib/data';
import { useAppStore } from '@/store/useAppStore';
import { CategoryIcon, ProgressBar, Ring, WordGrid, usePageTitle } from '@/components/ui';
import NotFound from './NotFound';

export function CategoriesPage() {
  usePageTitle('Categories');
  const learned = useAppStore((s) => s.learned);
  return (
    <div>
      <h1 className="page-title">Categories</h1>
      <p className="mt-1 text-muted">From barking dogs to pounding hearts — pick a theme.</p>
      <div className="mt-6 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {CATEGORIES.map((c, i) => {
          const done = WORDS.filter((w) => w.category === c.name && learned.includes(w.id)).length;
          return (
            <Link
              key={c.name}
              to={`/categories/${slug(c.name)}`}
              className="card group relative overflow-hidden p-6 transition hover:-translate-y-0.5 hover:shadow-xl animate-fade-up"
              style={{ animationDelay: `${i * 30}ms` }}
            >
              <div className="absolute -right-6 -top-6 size-28 rounded-full opacity-10" style={{ background: c.color }} />
              <div className="flex items-center gap-4">
                <span className="grid size-14 place-items-center rounded-2xl" style={{ background: `${c.color}1A`, color: c.color }}>
                  <CategoryIcon name={c.name} className="size-7" />
                </span>
                <div>
                  <h2 className="text-lg font-extrabold">{c.name}</h2>
                  <p className="text-sm font-semibold text-muted">{c.count} words</p>
                </div>
                <ArrowRight className="ml-auto size-5 text-slate-400 transition group-hover:translate-x-1" />
              </div>
              <p className="mt-4 line-clamp-2 text-sm text-slate-600 dark:text-slate-400">{c.description}</p>
              <div className="mt-4 flex items-center gap-3">
                <ProgressBar value={done / c.count} color={c.color} />
                <span className="shrink-0 text-xs font-bold text-muted">{done}/{c.count}</span>
              </div>
            </Link>
          );
        })}
      </div>
    </div>
  );
}

export function CategoryDetailPage() {
  const { slug: s = '' } = useParams();
  const cat = categoryFromSlug(s);
  usePageTitle(cat?.name ?? 'Not found');
  const learned = useAppStore((st) => st.learned);
  const [sub, setSub] = useState('');
  const words = useMemo(() => WORDS.filter((w) => w.category === cat?.name), [cat]);
  const subs = useMemo(() => Array.from(new Set(words.map((w) => w.subCategory).filter(Boolean))), [words]);
  const shown = useMemo(() => (sub ? words.filter((w) => w.subCategory === sub) : words), [words, sub]);
  if (!cat) return <NotFound />;
  const done = words.filter((w) => learned.includes(w.id)).length;

  return (
    <div>
      <Link to="/categories" className="btn-ghost -ml-3 mb-3 px-3"><ArrowLeft className="size-4" /> Categories</Link>
      <header className="card relative overflow-hidden p-6 sm:p-8">
        <div className="absolute inset-0 opacity-[0.07]" style={{ background: `linear-gradient(120deg, ${cat.color}, transparent 70%)` }} />
        <div className="relative flex flex-col gap-6 sm:flex-row sm:items-center">
          <span className="grid size-16 shrink-0 place-items-center rounded-3xl text-white shadow-lg" style={{ background: cat.color }}>
            <CategoryIcon name={cat.name} className="size-8" />
          </span>
          <div className="flex-1">
            <h1 className="page-title">{cat.name}</h1>
            <p className="mt-1 max-w-2xl text-muted">{cat.description}</p>
            <div className="mt-4 flex flex-wrap gap-2">
              <Link to={`/flashcards?category=${slug(cat.name)}`} className="btn-soft"><Layers className="size-4" /> Flashcards</Link>
              <Link to={`/quiz/play?mode=category&category=${slug(cat.name)}`} className="btn-primary"><GraduationCap className="size-4" /> Category quiz</Link>
            </div>
          </div>
          <div className="absolute right-0 top-0 sm:static">
          <Ring value={done / words.length} size={84} color={cat.color}>
            <span className="text-center leading-tight">
              <span className="block text-lg font-extrabold">{done}</span>
              <span className="block text-[10px] font-bold text-muted">of {words.length}</span>
            </span>
          </Ring>
          </div>
        </div>
      </header>

      {subs.length > 1 && (
        <div className="-mx-4 mt-6 flex gap-2 overflow-x-auto px-4 pb-1 sm:mx-0 sm:flex-wrap sm:px-0">
          {['', ...subs].map((x) => (
            <button
              key={x || 'all'}
              onClick={() => setSub(x)}
              aria-pressed={sub === x}
              className={clsx('shrink-0 rounded-full px-4 py-1.5 text-sm font-bold transition', sub === x ? 'text-white shadow' : 'bg-white text-slate-600 ring-1 ring-slate-200 hover:bg-slate-50 dark:bg-slate-900 dark:text-slate-300 dark:ring-slate-700')}
              style={sub === x ? { background: cat.color } : undefined}
            >
              {x || 'All'}
            </button>
          ))}
        </div>
      )}

      <div className="mt-6">
        <WordGrid words={shown} />
      </div>
    </div>
  );
}
