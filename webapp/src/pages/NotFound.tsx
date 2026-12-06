import { Link } from 'react-router-dom';
import { Home } from 'lucide-react';
import { usePageTitle } from '@/components/ui';
import Mascot from '@/components/Mascot';

export default function NotFound() {
  usePageTitle('Not found');
  return (
    <div className="flex flex-col items-center py-16 text-center">
      <Mascot mood="sad" size={140} />
      <p className="jp mt-4 text-6xl font-extrabold text-brand-600 dark:text-brand-300">シーン…</p>
      <p className="mt-2 text-sm text-muted">
        <span className="jp">シーン</span> (shiin) — the “sound” of total silence.
      </p>
      <h1 className="mt-6 text-2xl font-extrabold">This page doesn’t exist.</h1>
      <Link to="/" className="btn-primary mt-6"><Home className="size-4" /> Back home</Link>
    </div>
  );
}
