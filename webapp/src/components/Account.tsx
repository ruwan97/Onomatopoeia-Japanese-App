import { useState } from 'react';
import { Link } from 'react-router-dom';
import clsx from 'clsx';
import { CloudOff, Loader2, LogOut, RefreshCw, ShieldCheck, Trash2, UserRound } from 'lucide-react';
import { accountsEnabled, deleteMyData, preload, signIn, signOut } from '@/lib/account';
import { useAuth } from '@/store/useAuth';

export function GoogleLogo({ className }: { className?: string }) {
  return (
    <svg viewBox="0 0 48 48" className={className} aria-hidden>
      <path fill="#FFC107" d="M43.6 20.5H42V20H24v8h11.3C33.7 32.7 29.2 36 24 36c-6.6 0-12-5.4-12-12s5.4-12 12-12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 12.9 4 4 12.9 4 24s8.9 20 20 20 20-8.9 20-20c0-1.3-.1-2.4-.4-3.5z" />
      <path fill="#FF3D00" d="m6.3 14.7 6.6 4.8C14.7 15.1 19 12 24 12c3.1 0 5.8 1.2 7.9 3.1l5.7-5.7C34 6.1 29.3 4 24 4 16.3 4 9.7 8.3 6.3 14.7z" />
      <path fill="#4CAF50" d="M24 44c5.2 0 9.9-2 13.4-5.2l-6.2-5.2C29.2 35.1 26.7 36 24 36c-5.2 0-9.6-3.3-11.3-8l-6.5 5C9.5 39.6 16.2 44 24 44z" />
      <path fill="#1976D2" d="M43.6 20.5H42V20H24v8h11.3c-.8 2.2-2.2 4.2-4.1 5.6l6.2 5.2C37 39.2 44 34 44 24c0-1.3-.1-2.4-.4-3.5z" />
    </svg>
  );
}

export function GoogleSignInButton({ className, compact = false }: { className?: string; compact?: boolean }) {
  const status = useAuth((s) => s.status);
  if (!accountsEnabled) return null;
  const busy = status === 'signingIn' || status === 'unknown';
  return (
    <button
      type="button"
      onClick={() => void signIn()}
      onPointerEnter={preload}
      onFocus={preload}
      onTouchStart={preload}
      disabled={busy}
      className={clsx(
        'inline-flex shrink-0 items-center justify-center gap-2.5 whitespace-nowrap rounded-full border border-slate-300 bg-white font-bold text-slate-700 shadow-sm transition hover:bg-slate-50 active:scale-[0.97] disabled:opacity-60 dark:border-slate-600 dark:bg-slate-900 dark:text-slate-100 dark:hover:bg-slate-800',
        compact ? 'h-10 px-3.5 text-sm' : 'h-12 px-5 text-[15px]',
        className,
      )}
    >
      {busy ? <Loader2 className="size-5 animate-spin" /> : <GoogleLogo className="size-5" />}
      {compact ? 'Sign in' : 'Sign in with Google'}
    </button>
  );
}

export function Avatar({ size = 32 }: { size?: number }) {
  const user = useAuth((s) => s.user);
  if (user?.photo) {
    return <img src={user.photo} alt="" referrerPolicy="no-referrer" className="rounded-full object-cover" style={{ width: size, height: size }} />;
  }
  return (
    <span className="grid place-items-center rounded-full bg-gradient-to-br from-brand-400 to-brand-700 font-extrabold text-white" style={{ width: size, height: size }}>
      {user ? user.name.charAt(0).toUpperCase() : <UserRound className="size-4" />}
    </span>
  );
}

const SYNC_TEXT = {
  idle: { icon: ShieldCheck, text: 'Signed in', cls: 'text-muted' },
  syncing: { icon: RefreshCw, text: 'Saving…', cls: 'text-brand-600 dark:text-brand-300' },
  synced: { icon: ShieldCheck, text: 'Progress saved to your account', cls: 'text-emerald-600' },
  offline: { icon: CloudOff, text: 'Offline — will save when you’re back online', cls: 'text-amber-600' },
  error: { icon: CloudOff, text: 'Couldn’t save right now — we’ll keep trying', cls: 'text-rose-600' },
} as const;

/** Account card for the Profile page. */
export function AccountCard() {
  const { status, user, sync, error } = useAuth();
  const [armDelete, setArmDelete] = useState(false);
  const [deleting, setDeleting] = useState(false);
  if (!accountsEnabled) return null;

  if (status === 'signedIn' && user) {
    const s = SYNC_TEXT[sync];
    return (
      <section className="card flex flex-col gap-4 p-5 sm:flex-row sm:items-center">
        <Avatar size={56} />
        <div className="min-w-0 flex-1">
          <p className="truncate text-lg font-extrabold">{user.name}</p>
          <p className="truncate text-sm text-muted">{user.email}</p>
          <p className={clsx('mt-1 flex items-center gap-1.5 text-sm font-bold', s.cls)}>
            <s.icon className={clsx('size-4', sync === 'syncing' && 'animate-spin')} /> {s.text}
          </p>
        </div>
        <div className="flex flex-wrap gap-2 sm:flex-col sm:items-end">
          <button className="btn-ghost" onClick={() => void signOut()}>
            <LogOut className="size-4" /> Sign out
          </button>
          <button
            className={clsx('btn px-3 py-1.5 text-xs', armDelete ? 'bg-rose-600 text-white hover:bg-rose-700' : 'text-rose-600 hover:bg-rose-50 dark:hover:bg-rose-500/10')}
            disabled={deleting}
            onClick={async () => {
              if (!armDelete) {
                setArmDelete(true);
                setTimeout(() => setArmDelete(false), 5000);
                return;
              }
              setDeleting(true);
              try {
                await deleteMyData();
              } finally {
                setDeleting(false);
                setArmDelete(false);
              }
            }}
          >
            {deleting ? <Loader2 className="size-3.5 animate-spin" /> : <Trash2 className="size-3.5" />}
            {armDelete ? 'Tap again to delete everything' : 'Delete my saved data'}
          </button>
        </div>
      </section>
    );
  }

  return (
    <section className="card flex flex-col items-center gap-4 p-6 text-center sm:flex-row sm:text-left">
      <div className="flex-1">
        <p className="text-lg font-extrabold">Save your progress</p>
        <p className="text-sm text-muted">Sign in with your Google account to keep your XP, streak and favorites — and continue on any phone or computer.</p>
        <p className="mt-1 text-xs text-muted">
          We only use your name, email and photo. <Link to="/privacy" className="font-bold underline">Privacy policy</Link>
        </p>
        {error && <p className="mt-2 text-sm font-bold text-rose-600" role="alert">{error}</p>}
      </div>
      <GoogleSignInButton />
    </section>
  );
}

/** Header control: sign-in button for guests, avatar + level for signed-in students. */
export function HeaderAccount({ level }: { level: number }) {
  const { status } = useAuth();
  if (accountsEnabled && (status === 'signedOut' || status === 'signingIn')) {
    return (
      <div className="flex items-center gap-1.5">
        <Link to="/profile" className="hidden rounded-full px-2.5 py-1.5 text-sm font-bold whitespace-nowrap min-[400px]:inline text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800">
          Lv {level}
        </Link>
        <GoogleSignInButton compact />
      </div>
    );
  }
  return null;
}
