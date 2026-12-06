import { useSearchParams, Link } from 'react-router-dom';
import clsx from 'clsx';
import { BookOpenCheck, Clock, Heart, Layers } from 'lucide-react';
import { WORD_BY_ID, type Word } from '@/lib/data';
import { useAppStore } from '@/store/useAppStore';
import { EmptyState, WordGrid, usePageTitle } from '@/components/ui';

const TABS = [
  { key: 'favorites', label: 'Favorites', icon: Heart },
  { key: 'learned', label: 'Learned', icon: BookOpenCheck },
  { key: 'recent', label: 'History', icon: Clock },
] as const;

type Tab = (typeof TABS)[number]['key'];

export default function Library() {
  usePageTitle('Library');
  const [params, setParams] = useSearchParams();
  const tab = (TABS.some((t) => t.key === params.get('tab')) ? params.get('tab') : 'favorites') as Tab;
  const { favorites, learned, recent } = useAppStore();
  const ids = { favorites, learned, recent }[tab];
  const words = ids.map((id) => WORD_BY_ID.get(id)).filter(Boolean) as Word[];

  return (
    <div>
      <div className="flex flex-wrap items-end justify-between gap-4">
        <div>
          <h1 className="page-title">My library</h1>
          <p className="mt-1 text-muted">Everything you’ve saved, learned and looked at.</p>
        </div>
        {tab === 'favorites' && favorites.length > 0 && (
          <Link to="/flashcards?set=favorites" className="btn-primary"><Layers className="size-4" /> Study favorites</Link>
        )}
      </div>

      <div className="mt-6 inline-flex rounded-2xl bg-white p-1 shadow-sm ring-1 ring-slate-200 dark:bg-slate-900 dark:ring-slate-700" role="tablist">
        {TABS.map(({ key, label, icon: Icon }) => {
          const count = { favorites, learned, recent }[key].length;
          return (
            <button
              key={key}
              role="tab"
              aria-selected={tab === key}
              onClick={() => setParams({ tab: key }, { replace: true })}
              className={clsx('flex items-center gap-2 rounded-xl px-4 py-2 text-sm font-bold transition', tab === key ? 'bg-brand-600 text-white shadow' : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800')}
            >
              <Icon className="size-4" /> {label}
              <span className={clsx('rounded-full px-1.5 text-xs', tab === key ? 'bg-white/20' : 'bg-slate-100 dark:bg-slate-800')}>{count}</span>
            </button>
          );
        })}
      </div>

      <div className="mt-6">
        {words.length ? (
          <WordGrid words={words} />
        ) : (
          <EmptyState
            icon={TABS.find((t) => t.key === tab)!.icon}
            title={{ favorites: 'No favorites yet', learned: 'Nothing learned yet', recent: 'No history yet' }[tab]}
            body={{
              favorites: 'Tap the heart on any word to save it here.',
              learned: 'Mark words as learned, or ace them in flashcards.',
              recent: 'Words you open will show up here.',
            }[tab]}
            action={<Link to="/explore" className="btn-primary">Explore words</Link>}
          />
        )}
      </div>
    </div>
  );
}
