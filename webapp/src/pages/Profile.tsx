import { useRef, useState } from 'react';
import clsx from 'clsx';
import { Download, Flame, Monitor, Moon, Pencil, Sun, Trash2, Upload, Volume2 } from 'lucide-react';
import { CATEGORIES, DATA_VERSION, WORDS } from '@/lib/data';
import { speak } from '@/lib/speech';
import { levelInfo, mastery, useAppStore, type ThemeMode } from '@/store/useAppStore';
import { CategoryIcon, ProgressBar, Ring, SectionHeader, useJapaneseVoice, usePageTitle } from '@/components/ui';

export default function Profile() {
  usePageTitle('Profile');
  const s = useAppStore();
  const lvl = levelInfo(s.xp);
  const hasVoice = useJapaneseVoice();
  const [editing, setEditing] = useState(false);
  const [name, setName] = useState(s.displayName);
  const [msg, setMsg] = useState('');
  const [armReset, setArmReset] = useState(false);
  const fileRef = useRef<HTMLInputElement>(null);

  const attempted = Object.values(s.progress).filter((p) => p.attempts > 0);
  const avgMastery = attempted.length ? Math.round(attempted.reduce((a, p) => a + mastery(p), 0) / attempted.length) : 0;

  const exportData = () => {
    const blob = new Blob([localStorage.getItem('onomatopoeia-web') ?? '{}'], { type: 'application/json' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `onomatopoeia-progress-${new Date().toISOString().slice(0, 10)}.json`;
    a.click();
    URL.revokeObjectURL(a.href);
  };

  const importData = async (f: File) => {
    const ok = s.importData(await f.text());
    setMsg(ok ? 'Progress imported.' : 'That file doesn’t look like a progress backup.');
  };

  return (
    <div className="mx-auto max-w-4xl space-y-10">
      {/* Header */}
      <section className="card flex flex-col items-center gap-6 p-6 sm:flex-row sm:p-8">
        <Ring value={lvl.pct} size={112} stroke={10}>
          <span className="text-center leading-none">
            <span className="block text-xs font-bold text-muted">LEVEL</span>
            <span className="block text-4xl font-extrabold text-brand-600 dark:text-brand-300">{lvl.level}</span>
          </span>
        </Ring>
        <div className="flex-1 text-center sm:text-left">
          {editing ? (
            <form
              className="flex gap-2"
              onSubmit={(e) => {
                e.preventDefault();
                s.setDisplayName(name.trim());
                setEditing(false);
              }}
            >
              <input autoFocus className="input py-2" value={name} maxLength={30} onChange={(e) => setName(e.target.value)} placeholder="Your name" />
              <button className="btn-primary">Save</button>
            </form>
          ) : (
            <h1 className="flex items-center justify-center gap-2 text-2xl font-extrabold sm:justify-start">
              {s.displayName || 'Learner'}
              <button className="btn-ghost size-8 rounded-full p-0" aria-label="Edit name" onClick={() => setEditing(true)}><Pencil className="size-4" /></button>
            </h1>
          )}
          <p className="mt-1 text-muted">{s.xp} XP total · {lvl.needed - lvl.current} XP to level {lvl.level + 1}</p>
          <ProgressBar value={lvl.pct} className="mt-3 h-3" />
        </div>
        <div className="flex gap-3">
          <Big label="Streak" value={s.streak} icon={<Flame className="size-4 fill-orange-500 text-orange-500" />} />
          <Big label="Learned" value={s.learned.length} />
          <Big label="Mastery" value={`${avgMastery}%`} />
        </div>
      </section>

      {/* Category progress */}
      <section>
        <SectionHeader title="Progress by category" subtitle={`${s.learned.length} of ${WORDS.length} words learned`} />
        <div className="card grid gap-x-8 gap-y-4 p-6 sm:grid-cols-2">
          {CATEGORIES.map((c) => {
            const total = c.count;
            const done = WORDS.filter((w) => w.category === c.name && s.learned.includes(w.id)).length;
            return (
              <div key={c.name} className="flex items-center gap-3">
                <span className="grid size-9 shrink-0 place-items-center rounded-xl" style={{ background: `${c.color}1A`, color: c.color }}>
                  <CategoryIcon name={c.name} className="size-[18px]" />
                </span>
                <div className="flex-1">
                  <div className="flex justify-between text-sm font-bold">
                    <span>{c.name}</span>
                    <span className="text-muted">{done}/{total}</span>
                  </div>
                  <ProgressBar value={done / total} color={c.color} className="mt-1.5" />
                </div>
              </div>
            );
          })}
        </div>
      </section>

      {/* Settings */}
      <section>
        <SectionHeader title="Settings" />
        <div className="card divide-y divide-slate-100 dark:divide-slate-800">
          <Row title="Appearance" desc="Follow your device or pick a theme.">
            <div className="flex rounded-2xl bg-slate-100 p-1 dark:bg-slate-800">
              {([['light', Sun], ['dark', Moon], ['system', Monitor]] as [ThemeMode, typeof Sun][]).map(([m, Icon]) => (
                <button
                  key={m}
                  aria-pressed={s.settings.theme === m}
                  onClick={() => s.updateSettings({ theme: m })}
                  className={clsx('flex items-center gap-1.5 rounded-xl px-3 py-1.5 text-sm font-bold capitalize transition', s.settings.theme === m ? 'bg-white shadow dark:bg-slate-950' : 'text-slate-500')}
                >
                  <Icon className="size-4" /> {m}
                </button>
              ))}
            </div>
          </Row>
          <Row title="Speech speed" desc={hasVoice ? 'How fast the Japanese voice speaks.' : 'No Japanese voice detected — install one in your OS/browser for best audio.'}>
            <div className="flex items-center gap-3">
              <input
                type="range" min={0.5} max={1.2} step={0.1} value={s.settings.speechRate}
                onChange={(e) => s.updateSettings({ speechRate: Number(e.target.value) })}
                className="w-32 accent-brand-600" aria-label="Speech speed"
              />
              <span className="w-10 text-sm font-bold">{s.settings.speechRate.toFixed(1)}×</span>
              <button className="btn-soft size-9 rounded-full p-0" aria-label="Test voice" onClick={() => speak('ドキドキ', { rate: s.settings.speechRate })}>
                <Volume2 className="size-4" />
              </button>
            </div>
          </Row>
          <Row title="Show romaji" desc="Display romanised readings under Japanese.">
            <Toggle checked={s.settings.showRomaji} onChange={(v) => s.updateSettings({ showRomaji: v })} label="Show romaji" />
          </Row>
          <Row title="Auto-play audio" desc="Speak each word when you open it.">
            <Toggle checked={s.settings.autoPlay} onChange={(v) => s.updateSettings({ autoPlay: v })} label="Auto-play audio" />
          </Row>
          <Row title="Backup" desc="Progress lives in this browser. Export it to move devices.">
            <div className="flex gap-2">
              <button className="btn-soft" onClick={exportData}><Download className="size-4" /> Export</button>
              <button className="btn-soft" onClick={() => fileRef.current?.click()}><Upload className="size-4" /> Import</button>
              <input ref={fileRef} type="file" accept="application/json" hidden onChange={(e) => e.target.files?.[0] && importData(e.target.files[0])} />
            </div>
          </Row>
          <Row title="Reset progress" desc="Clears XP, streak, favorites and history. Settings are kept.">
            <button
              className={clsx('btn', armReset ? 'bg-rose-600 text-white hover:bg-rose-700' : 'bg-rose-50 text-rose-600 hover:bg-rose-100 dark:bg-rose-500/10')}
              onClick={() => {
                if (!armReset) {
                  setArmReset(true);
                  setTimeout(() => setArmReset(false), 4000);
                  return;
                }
                s.resetProgress();
                setArmReset(false);
                setMsg('Progress reset.');
              }}
            >
              <Trash2 className="size-4" /> {armReset ? 'Tap again to confirm' : 'Reset'}
            </button>
          </Row>
        </div>
        {msg && <p className="mt-3 text-sm font-bold text-brand-600" role="status">{msg}</p>}
        <p className="mt-6 text-center text-xs text-muted">Word list v{DATA_VERSION} · {WORDS.length} words</p>
      </section>
    </div>
  );
}

function Big({ label, value, icon }: { label: string; value: number | string; icon?: React.ReactNode }) {
  return (
    <div className="min-w-20 rounded-2xl bg-slate-50 px-4 py-3 text-center dark:bg-slate-800/60">
      <p className="flex items-center justify-center gap-1 text-xl font-extrabold">{icon}{value}</p>
      <p className="text-xs font-semibold text-muted">{label}</p>
    </div>
  );
}

function Row({ title, desc, children }: { title: string; desc: string; children: React.ReactNode }) {
  return (
    <div className="flex flex-col gap-3 px-5 py-4 sm:flex-row sm:items-center sm:justify-between">
      <div>
        <p className="font-extrabold">{title}</p>
        <p className="text-sm text-muted">{desc}</p>
      </div>
      {children}
    </div>
  );
}

function Toggle({ checked, onChange, label }: { checked: boolean; onChange: (v: boolean) => void; label: string }) {
  return (
    <button
      role="switch"
      aria-checked={checked}
      aria-label={label}
      onClick={() => onChange(!checked)}
      className={clsx('relative h-7 w-12 shrink-0 rounded-full transition', checked ? 'bg-brand-600' : 'bg-slate-300 dark:bg-slate-700')}
    >
      <span className={clsx('absolute top-1 size-5 rounded-full bg-white shadow transition-all', checked ? 'left-6' : 'left-1')} />
    </button>
  );
}
