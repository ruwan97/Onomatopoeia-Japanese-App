import { useEffect } from 'react';
import { Link, NavLink, Outlet, useLocation } from 'react-router-dom';
import clsx from 'clsx';
import { BookHeart, Compass, Flame, GraduationCap, Home, LayoutGrid, Moon, Sun } from 'lucide-react';
import { levelInfo, useAppStore } from '@/store/useAppStore';
import { useAuth } from '@/store/useAuth';
import { accountsEnabled } from '@/lib/account';
import { Avatar, HeaderAccount } from './Account';
import logoUrl from '@/assets/logo.svg';

const NAV = [
  { to: '/', label: 'Home', icon: Home, end: true },
  { to: '/explore', label: 'Explore', icon: Compass },
  { to: '/categories', label: 'Categories', icon: LayoutGrid },
  { to: '/quiz', label: 'Practice', icon: GraduationCap },
  { to: '/library', label: 'Library', icon: BookHeart },
];

function useThemeClass() {
  const theme = useAppStore((s) => s.settings.theme);
  useEffect(() => {
    const mq = window.matchMedia('(prefers-color-scheme: dark)');
    const apply = () => {
      const dark = theme === 'dark' || (theme === 'system' && mq.matches);
      document.documentElement.classList.toggle('dark', dark);
      document.querySelector('meta[name="theme-color"]')?.setAttribute('content', dark ? '#020617' : '#1E88E5');
    };
    apply();
    mq.addEventListener('change', apply);
    return () => mq.removeEventListener('change', apply);
  }, [theme]);
}

export function Logo({ className }: { className?: string }) {
  return <img src={logoUrl} alt="" className={clsx('size-9 rounded-xl', className)} />;
}

export default function Layout() {
  useThemeClass();
  const { pathname } = useLocation();
  const xp = useAppStore((s) => s.xp);
  const streak = useAppStore((s) => s.streak);
  const theme = useAppStore((s) => s.settings.theme);
  const updateSettings = useAppStore((s) => s.updateSettings);
  const { level } = levelInfo(xp);
  const authStatus = useAuth((st) => st.status);
  const showSignIn = accountsEnabled && (authStatus === 'signedOut' || authStatus === 'signingIn');
  const isDark = theme === 'dark' || (theme === 'system' && window.matchMedia('(prefers-color-scheme: dark)').matches);

  useEffect(() => {
    window.scrollTo({ top: 0 });
  }, [pathname]);
  const immersive = pathname.startsWith('/quiz/play') || pathname.startsWith('/flashcards');

  return (
    <div className="flex min-h-dvh flex-col">
      <a href="#main" className="sr-only focus:not-sr-only focus:fixed focus:left-4 focus:top-4 focus:z-50 btn-primary">
        Skip to content
      </a>
      <header className="sticky top-0 z-30 border-b border-slate-200/60 bg-white/75 backdrop-blur-xl dark:border-slate-800 dark:bg-slate-950/75">
        <div className="mx-auto flex h-16 max-w-6xl items-center gap-4 px-4 sm:px-6">
          <Link to="/" className="flex items-center gap-2.5 font-extrabold">
            <Logo />
            <span className="leading-tight sm:hidden lg:inline">
              <span className="block text-[15px]">Onomatopoeia</span>
              <span className="jp block text-[11px] font-bold text-brand-600 dark:text-brand-300">オノマトペ</span>
            </span>
          </Link>
          <nav className="ml-4 hidden items-center gap-0.5 sm:flex lg:ml-6 lg:gap-1" aria-label="Main">
            {NAV.map(({ to, label, end }) => (
              <NavLink
                key={to}
                to={to}
                end={end}
                className={({ isActive }) =>
                  clsx(
                    'rounded-xl px-2.5 py-2 text-sm font-bold transition lg:px-3.5',
                    isActive ? 'bg-brand-50 text-brand-700 dark:bg-brand-500/15 dark:text-brand-300' : 'text-slate-600 hover:bg-slate-100 dark:text-slate-300 dark:hover:bg-slate-800',
                  )
                }
              >
                {label}
              </NavLink>
            ))}
          </nav>
          <div className="ml-auto flex items-center gap-1.5">
            {streak > 0 && (
              <span className="chip bg-orange-50 py-1 text-orange-600 dark:bg-orange-500/15" title={`${streak}-day streak`}>
                <Flame className="size-3.5 fill-current" /> {streak}
              </span>
            )}
            <button
              className="btn-ghost size-10 rounded-full p-0"
              aria-label="Toggle dark mode"
              onClick={() => updateSettings({ theme: isDark ? 'light' : 'dark' })}
              data-theme={theme}
            >
              {isDark ? <Sun className="size-5" /> : <Moon className="size-5" />}
            </button>
            {showSignIn ? (
              <HeaderAccount level={level} />
            ) : (
            <NavLink
              to="/profile"
              className={({ isActive }) =>
                clsx('flex items-center gap-2 rounded-full py-1 pl-1 pr-3 text-sm font-bold transition', isActive ? 'bg-brand-50 dark:bg-brand-500/15' : 'hover:bg-slate-100 dark:hover:bg-slate-800')
              }
            >
              <Avatar size={32} />
              <span className="whitespace-nowrap">Lv {level}</span>
            </NavLink>
            )}
          </div>
        </div>
      </header>

      <main id="main" className={clsx('mx-auto w-full max-w-6xl flex-1 px-4 pt-6 sm:px-6 sm:pt-8', immersive ? 'pb-10' : 'pb-28 sm:pb-16')}>
        <Outlet />
      </main>

      <footer className="hidden border-t border-slate-200/60 py-8 text-center text-sm text-muted sm:block dark:border-slate-800">
        <p>
          Japanese Onomatopoeia · Learn <span className="jp">擬音語</span> &amp; <span className="jp">擬態語</span>
        </p>
        <nav aria-label="Footer" className="mt-3 flex justify-center gap-5 font-bold">
          <Link to="/explore" className="hover:text-brand-600 dark:hover:text-brand-300">Explore</Link>
          <Link to="/quiz" className="hover:text-brand-600 dark:hover:text-brand-300">Practice</Link>
          <Link to="/library" className="hover:text-brand-600 dark:hover:text-brand-300">My library</Link>
          <Link to="/profile" className="hover:text-brand-600 dark:hover:text-brand-300">Settings</Link>
          <Link to="/privacy" className="hover:text-brand-600 dark:hover:text-brand-300">Privacy</Link>
        </nav>
        <p className="mt-3 text-xs">
          {authStatus === 'signedIn' ? 'Your progress is saved to your Google account.' : 'Use it free without an account — sign in with Google to save your progress.'}
        </p>
        <p className="mt-1 text-xs">© {new Date().getFullYear()} Japanese Onomatopoeia</p>
      </footer>

      {!immersive && (
        <nav
          aria-label="Main"
          className="fixed inset-x-3 bottom-3 z-30 flex justify-around rounded-3xl border border-slate-200/70 bg-white/90 px-1 py-1.5 shadow-xl backdrop-blur-xl sm:hidden dark:border-slate-800 dark:bg-slate-900/90"
          style={{ marginBottom: 'env(safe-area-inset-bottom)' }}
        >
          {NAV.map(({ to, label, icon: Icon, end }) => (
            <NavLink
              key={to}
              to={to}
              end={end}
              className={({ isActive }) =>
                clsx(
                  'flex min-w-14 flex-col items-center gap-0.5 rounded-2xl px-2 py-1.5 text-[11px] font-bold transition',
                  isActive ? 'bg-brand-50 text-brand-700 dark:bg-brand-500/15 dark:text-brand-300' : 'text-slate-500',
                )
              }
            >
              <Icon className="size-5" />
              {label}
            </NavLink>
          ))}
        </nav>
      )}
    </div>
  );
}
