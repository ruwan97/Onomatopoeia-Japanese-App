import { useEffect, useState, type ReactNode } from 'react';
import { Link } from 'react-router-dom';
import clsx from 'clsx';
import {
  Briefcase, Box, Car, CloudSun, Cpu, Heart, Music, PawPrint, Smile, Sparkles, Trees, Trophy,
  User, Utensils, Volume2, Loader2, type LucideIcon,
} from 'lucide-react';
import { CATEGORY_BY_NAME, SOUND_TYPES, difficultyMeta, slug, type SoundType, type Word } from '@/lib/data';
import { hasJapaneseVoice, speak, speechSupported } from '@/lib/speech';
import { mastery, useAppStore } from '@/store/useAppStore';

export const CATEGORY_ICONS: Record<string, LucideIcon> = {
  Animal: PawPrint,
  Nature: Trees,
  Weather: CloudSun,
  Human: User,
  Emotions: Smile,
  Object: Box,
  Food: Utensils,
  Vehicle: Car,
  Music: Music,
  Technology: Cpu,
  Sports: Trophy,
  Work: Briefcase,
  Magic: Sparkles,
};

export const categoryColor = (name: string) => CATEGORY_BY_NAME.get(name)?.color ?? '#2196F3';

export function CategoryIcon({ name, className }: { name: string; className?: string }) {
  const Icon = CATEGORY_ICONS[name] ?? Box;
  return <Icon className={className} aria-hidden />;
}

export function CategoryBadge({ name, link = false }: { name: string; link?: boolean }) {
  const color = categoryColor(name);
  const inner = (
    <span className="chip" style={{ background: `${color}1A`, color }}>
      <CategoryIcon name={name} className="size-3.5" />
      {name}
    </span>
  );
  return link ? <Link to={`/categories/${slug(name)}`}>{inner}</Link> : inner;
}

export function DifficultyBadge({ level, compact = false }: { level: number; compact?: boolean }) {
  const d = difficultyMeta(level);
  return (
    <span className="chip bg-slate-100 text-slate-700 dark:bg-slate-800 dark:text-slate-300" title={`Difficulty: ${d.name}`}>
      <span className="flex gap-0.5" aria-hidden>
        {[1, 2, 3, 4, 5].map((i) => (
          <span key={i} className="h-2 w-1 rounded-full" style={{ background: i <= level ? d.color : 'rgb(148 163 184 / 0.35)' }} />
        ))}
      </span>
      {!compact && d.name}
    </span>
  );
}

export function SoundTypeBadge({ type }: { type: SoundType }) {
  const t = SOUND_TYPES[type];
  return (
    <span className="chip" style={{ background: `${t.color}14`, color: t.color }} title={t.description}>
      <span className="jp">{t.jp}</span> · {t.label}
    </span>
  );
}

export function SpeakButton({
  text, size = 'md', label = 'Play pronunciation', className,
}: { text: string; size?: 'sm' | 'md' | 'lg'; label?: string; className?: string }) {
  const rate = useAppStore((s) => s.settings.speechRate);
  const [playing, setPlaying] = useState(false);
  if (!speechSupported()) return null;
  const dims = { sm: 'size-9', md: 'size-11', lg: 'size-16' }[size];
  const icon = { sm: 'size-4', md: 'size-5', lg: 'size-7' }[size];
  return (
    <button
      type="button"
      aria-label={label}
      title={label}
      onClick={(e) => {
        e.preventDefault();
        e.stopPropagation();
        setPlaying(true);
        speak(text, { rate, onEnd: () => setPlaying(false) });
      }}
      className={clsx(
        'grid shrink-0 place-items-center rounded-full bg-brand-600 text-white shadow-lg shadow-brand-600/30 transition hover:bg-brand-700 active:scale-90',
        playing && 'ring-4 ring-brand-300/60',
        dims, className,
      )}
    >
      {playing ? <Loader2 className={clsx(icon, 'animate-spin')} /> : <Volume2 className={icon} />}
    </button>
  );
}

export function FavoriteButton({ id, className }: { id: string; className?: string }) {
  const isFav = useAppStore((s) => s.favorites.includes(id));
  const toggle = useAppStore((s) => s.toggleFavorite);
  return (
    <button
      type="button"
      aria-pressed={isFav}
      aria-label={isFav ? 'Remove from favorites' : 'Add to favorites'}
      onClick={(e) => {
        e.preventDefault();
        e.stopPropagation();
        toggle(id);
      }}
      className={clsx(
        'grid size-9 shrink-0 place-items-center rounded-full transition active:scale-90',
        isFav ? 'bg-rose-50 text-rose-500 dark:bg-rose-500/15' : 'text-slate-400 hover:bg-slate-100 hover:text-rose-500 dark:hover:bg-slate-800',
        className,
      )}
    >
      <Heart className={clsx('size-[18px]', isFav && 'fill-current animate-pop')} />
    </button>
  );
}

export function WordCard({ word, index = 0 }: { word: Word; index?: number }) {
  const showRomaji = useAppStore((s) => s.settings.showRomaji);
  const learned = useAppStore((s) => s.learned.includes(word.id));
  const m = useAppStore((s) => mastery(s.progress[word.id]));
  const color = categoryColor(word.category);
  return (
    <Link
      to={`/word/${word.id}`}
      className="card group relative flex flex-col overflow-hidden p-5 transition hover:-translate-y-0.5 hover:shadow-xl animate-fade-up"
      style={{ animationDelay: `${Math.min(index, 12) * 30}ms` }}
    >
      <span className="absolute inset-x-0 top-0 h-1" style={{ background: color }} />
      <div className="flex items-start justify-between gap-2">
        <CategoryBadge name={word.category} />
        <div className="-mr-2 -mt-1 flex items-center">
          <FavoriteButton id={word.id} />
        </div>
      </div>
      <div className="mt-3 flex items-end justify-between gap-3">
        <div className="min-w-0">
          <p className={clsx('jp truncate font-extrabold tracking-wide text-ink dark:text-white', word.japanese.length > 5 ? 'text-2xl' : 'text-3xl')}>{word.japanese}</p>
          {showRomaji && <p className="mt-0.5 text-sm font-semibold text-muted">{word.romaji}</p>}
        </div>
        <SpeakButton text={word.japanese} size="sm" className="opacity-90 group-hover:opacity-100" />
      </div>
      <p className="mt-3 line-clamp-2 text-[15px] font-semibold text-slate-700 dark:text-slate-300">{word.meaning}</p>
      <div className="mt-auto flex items-center justify-between gap-2 pt-4">
        <DifficultyBadge level={word.difficulty} compact />
        <div className="flex items-center gap-2 text-xs font-bold text-muted">
          {m > 0 && <span>{m}% mastery</span>}
          {learned && <span className="chip bg-emerald-50 text-emerald-600 dark:bg-emerald-500/15">Learned</span>}
        </div>
      </div>
    </Link>
  );
}

export function WordGrid({ words }: { words: Word[] }) {
  const [limit, setLimit] = useState(36);
  useEffect(() => {
    setLimit(36);
  }, [words]);
  return (
    <>
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3 xl:grid-cols-4">
        {words.slice(0, limit).map((w, i) => (
          <WordCard key={w.id} word={w} index={i} />
        ))}
      </div>
      {words.length > limit && (
        <div className="mt-8 flex justify-center">
          <button className="btn-soft" onClick={() => setLimit((l) => l + 36)}>
            Show more ({words.length - limit} left)
          </button>
        </div>
      )}
    </>
  );
}

export function EmptyState({ icon: Icon, title, body, action }: { icon: LucideIcon; title: string; body?: string; action?: ReactNode }) {
  return (
    <div className="card flex flex-col items-center px-6 py-14 text-center">
      <div className="grid size-16 place-items-center rounded-3xl bg-brand-50 text-brand-600 dark:bg-brand-500/10 dark:text-brand-300">
        <Icon className="size-8" />
      </div>
      <h3 className="mt-4 text-lg font-extrabold">{title}</h3>
      {body && <p className="mt-1 max-w-sm text-sm text-muted">{body}</p>}
      {action && <div className="mt-5">{action}</div>}
    </div>
  );
}

export function ProgressBar({ value, color = '#1E7EE0', className }: { value: number; color?: string; className?: string }) {
  return (
    <div className={clsx('h-2 w-full overflow-hidden rounded-full bg-slate-100 dark:bg-slate-800', className)}>
      <div className="h-full rounded-full transition-[width] duration-700" style={{ width: `${Math.max(0, Math.min(100, value * 100))}%`, background: color }} />
    </div>
  );
}

export function Ring({ value, size = 64, stroke = 7, color = '#1E7EE0', children }: { value: number; size?: number; stroke?: number; color?: string; children?: ReactNode }) {
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  return (
    <div className="relative grid place-items-center" style={{ width: size, height: size }}>
      <svg width={size} height={size} className="-rotate-90">
        <circle cx={size / 2} cy={size / 2} r={r} fill="none" strokeWidth={stroke} className="stroke-slate-100 dark:stroke-slate-800" />
        <circle
          cx={size / 2} cy={size / 2} r={r} fill="none" strokeWidth={stroke} stroke={color} strokeLinecap="round"
          strokeDasharray={c} strokeDashoffset={c * (1 - Math.max(0, Math.min(1, value)))}
          style={{ transition: 'stroke-dashoffset 0.8s ease' }}
        />
      </svg>
      <div className="absolute inset-0 grid place-items-center">{children}</div>
    </div>
  );
}

export function SectionHeader({ title, subtitle, action }: { title: string; subtitle?: string; action?: ReactNode }) {
  return (
    <div className="mb-4 flex items-end justify-between gap-4">
      <div>
        <h2 className="text-xl font-extrabold tracking-tight">{title}</h2>
        {subtitle && <p className="text-sm text-muted">{subtitle}</p>}
      </div>
      {action}
    </div>
  );
}

export function usePageTitle(title: string) {
  useEffect(() => {
    document.title = title ? `${title} · Japanese Onomatopoeia` : 'Japanese Onomatopoeia — Learn giongo & gitaigo';
  }, [title]);
}

/** True once the browser exposes a Japanese TTS voice (voices load asynchronously). */
export function useJapaneseVoice() {
  const [ok, setOk] = useState(() => hasJapaneseVoice());
  useEffect(() => {
    if (ok || !speechSupported()) return;
    const check = () => setOk(hasJapaneseVoice());
    window.speechSynthesis.addEventListener('voiceschanged', check);
    const t = setTimeout(check, 800);
    return () => {
      window.speechSynthesis.removeEventListener('voiceschanged', check);
      clearTimeout(t);
    };
  }, [ok]);
  return ok;
}
