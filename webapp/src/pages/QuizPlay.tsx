import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import clsx from 'clsx';
import { ArrowRight, Check, Ear, Flame, RotateCcw, Volume2, X } from 'lucide-react';
import { buildConfig, buildQuestions, MODES, type Question } from '@/lib/quiz';
import { speak, stopSpeaking } from '@/lib/speech';
import { levelInfo, useAppStore, type QuizRecord } from '@/store/useAppStore';
import Mascot from '@/components/Mascot';
import { CategoryBadge, EmptyState, ProgressBar, Ring, SpeakButton, useJapaneseVoice, usePageTitle } from '@/components/ui';

export default function QuizPlay() {
  const [params] = useSearchParams();
  const navigate = useNavigate();
  const { progress, favorites, settings, recordQuiz, xp } = useAppStore();
  const canListen = useJapaneseVoice();

  const cfg = useMemo(
    () => buildConfig(params, { progress, favorites, canListen }),
    // Build once per URL (and once voices become available) — not on every progress update.
    // eslint-disable-next-line react-hooks/exhaustive-deps
    [params.toString(), (params.get('mode') ?? 'blitz') === 'blitz' ? '' : canListen],
  );
  const [round, setRound] = useState(0);
  const questions = useMemo(() => ('error' in cfg ? [] : buildQuestions(cfg)), [cfg, round]);
  usePageTitle('error' in cfg ? 'Quiz' : `${MODES[cfg.mode].title} quiz`);

  const [i, setI] = useState(0);
  const [picked, setPicked] = useState<number | null>(null);
  const [answers, setAnswers] = useState<{ id: string; correct: boolean }[]>([]);
  const [combo, setCombo] = useState(0);
  const [result, setResult] = useState<QuizRecord | null>(null);
  const xpBefore = useRef(xp);
  const nextBtn = useRef<HTMLButtonElement>(null);

  useEffect(() => {
    setI(0);
    setPicked(null);
    setAnswers([]);
    setCombo(0);
    setResult(null);
  }, [questions]);

  const q: Question | undefined = questions[i];

  // Auto-play the prompt for listening questions.
  useEffect(() => {
    if (q?.type === 'listening') {
      const t = setTimeout(() => speak(q.word.japanese, { rate: settings.speechRate }), 250);
      return () => clearTimeout(t);
    }
  }, [q, settings.speechRate]);
  useEffect(() => () => stopSpeaking(), []);

  const choose = useCallback(
    (idx: number) => {
      if (!q || picked !== null) return;
      const ok = idx === q.answer;
      setPicked(idx);
      setAnswers((a) => [...a, { id: q.word.id, correct: ok }]);
      setCombo((c) => (ok ? c + 1 : 0));
      if (q.type !== 'listening') speak(q.word.japanese, { rate: settings.speechRate });
      setTimeout(() => nextBtn.current?.focus(), 50);
    },
    [q, picked, settings.speechRate],
  );

  const next = useCallback(() => {
    if (picked === null) return;
    if (i + 1 >= questions.length) {
      if (!('error' in cfg)) {
        xpBefore.current = useAppStore.getState().xp;
        setResult(recordQuiz(answers, cfg.mode, cfg.label));
      }
    } else {
      setI(i + 1);
      setPicked(null);
    }
  }, [picked, i, questions.length, cfg, answers, recordQuiz]);

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      if (result) return;
      const n = Number(e.key);
      if (n >= 1 && n <= 4) choose(n - 1);
      else if (e.key === 'Enter' && picked !== null) {
        e.preventDefault();
        next();
      } else if (e.key.toLowerCase() === 'r' && q) speak(q.word.japanese, { rate: settings.speechRate });
    };
    window.addEventListener('keydown', onKey);
    return () => window.removeEventListener('keydown', onKey);
  }, [choose, next, picked, result, q, settings.speechRate]);

  if ('error' in cfg) {
    return <EmptyState icon={Ear} title="Not available here" body={cfg.error} action={<Link to="/quiz" className="btn-primary">Back to practice</Link>} />;
  }
  if (!questions.length) {
    return <EmptyState icon={Ear} title="No questions" body="This set is empty." action={<Link to="/quiz" className="btn-primary">Back</Link>} />;
  }

  const meta = MODES[cfg.mode];

  if (result) {
    const pct = Math.round((result.score / result.total) * 100);
    const before = levelInfo(xpBefore.current).level;
    const after = levelInfo(xpBefore.current + result.xp).level;
    const missed = questions.filter((_, k) => !answers[k]?.correct);
    return (
      <div className="mx-auto max-w-2xl">
        <div className="card animate-pop p-8 text-center">
          <Mascot mood={pct === 100 ? 'wow' : pct >= 70 ? 'happy' : pct >= 40 ? 'neutral' : 'sad'} size={110} className="mx-auto" />
          <p className="jp mt-2 text-4xl font-extrabold" style={{ color: meta.color }}>
            {pct === 100 ? 'パーフェクト!' : pct >= 70 ? 'すごい!' : pct >= 40 ? 'いいね!' : 'がんばって!'}
          </p>
          <div className="mt-6 flex justify-center">
            <Ring value={pct / 100} size={140} stroke={12} color={meta.color}>
              <span className="text-center">
                <span className="block text-4xl font-extrabold">{pct}%</span>
                <span className="text-sm font-bold text-muted">{result.score}/{result.total}</span>
              </span>
            </Ring>
          </div>
          <p className="mt-6 text-lg font-extrabold text-brand-600 dark:text-brand-300">+{result.xp} XP</p>
          {after > before && <p className="mt-2 inline-block animate-pop rounded-full bg-amber-100 px-4 py-1 text-sm font-extrabold text-amber-800 dark:bg-amber-500/20 dark:text-amber-200">Level up! You’re now level {after} 🎉</p>}
          <p className="mt-2 text-sm text-muted">{meta.title} · {cfg.label}</p>
          <div className="mt-8 flex flex-wrap justify-center gap-3">
            <button className="btn-primary" onClick={() => setRound((r) => r + 1)}><RotateCcw className="size-4" /> Play again</button>
            <button className="btn-soft" onClick={() => navigate('/quiz')}>Other modes</button>
          </div>
        </div>
        {missed.length > 0 && (
          <section className="mt-8">
            <h2 className="mb-3 text-lg font-extrabold">Review your misses</h2>
            <div className="grid gap-3">
              {missed.map((m) => (
                <Link key={m.word.id} to={`/word/${m.word.id}`} className="card flex items-center gap-4 p-4 transition hover:shadow-lg">
                  <SpeakButton text={m.word.japanese} size="sm" />
                  <div className="min-w-0 flex-1">
                    <p className="jp text-xl font-extrabold">{m.word.japanese} <span className="font-sans text-sm font-semibold text-muted">{m.word.romaji}</span></p>
                    <p className="truncate text-sm text-muted">{m.word.meaning}</p>
                  </div>
                  <ArrowRight className="size-4 text-slate-400" />
                </Link>
              ))}
            </div>
          </section>
        )}
      </div>
    );
  }

  const q2 = q!;
  const score = answers.filter((a) => a.correct).length;
  const prompt =
    q2.type === 'meaningToWord' ? 'Which onomatopoeia means…' : q2.type === 'wordToMeaning' ? 'What does this mean?' : 'Listen and choose the word you hear';

  return (
    <div className="mx-auto max-w-2xl">
      <div className="mb-5 flex items-center gap-3">
        <button className="btn-ghost size-10 rounded-full p-0" aria-label="Quit quiz" onClick={() => navigate('/quiz')}>
          <X className="size-5" />
        </button>
        <ProgressBar value={(i + (picked !== null ? 1 : 0)) / questions.length} color={meta.color} className="h-3" />
        <span className="shrink-0 text-sm font-extrabold">{i + 1}/{questions.length}</span>
      </div>

      <div className="mb-3 flex items-center justify-between text-sm font-bold">
        <span className="text-muted">{meta.title} · {cfg.label}</span>
        <span className="flex items-center gap-3">
          {combo >= 2 && <span className="chip animate-pop bg-orange-100 text-orange-600 dark:bg-orange-500/20"><Flame className="size-3.5 fill-current" /> {combo} combo</span>}
          <span className="text-emerald-600">{score} correct</span>
        </span>
      </div>

      <div key={i} className="card animate-fade-up p-6 sm:p-8">
        <div className="flex items-center justify-between">
          <p className="text-sm font-extrabold uppercase tracking-wider text-muted">{prompt}</p>
          <CategoryBadge name={q2.word.category} />
        </div>

        <div className="my-8 text-center">
          {q2.type === 'meaningToWord' && <p className="text-2xl font-extrabold sm:text-3xl">“{q2.word.meaning}”</p>}
          {q2.type === 'wordToMeaning' && (
            <div className="flex items-center justify-center gap-4">
              <p className="jp text-5xl font-extrabold tracking-wider sm:text-6xl">{q2.word.japanese}</p>
              <SpeakButton text={q2.word.japanese} size="sm" />
            </div>
          )}
          {q2.type === 'wordToMeaning' && settings.showRomaji && <p className="mt-2 font-bold text-muted">{q2.word.romaji}</p>}
          {q2.type === 'listening' && (
            <button
              onClick={() => speak(q2.word.japanese, { rate: settings.speechRate })}
              className="mx-auto grid size-28 place-items-center rounded-full text-white shadow-2xl transition active:scale-95"
              style={{ background: meta.color, boxShadow: `0 20px 40px -12px ${meta.color}` }}
              aria-label="Play the sound again"
            >
              <Volume2 className="size-12" />
            </button>
          )}
          {q2.type === 'listening' && <p className="mt-3 text-xs font-bold text-muted">Tap to replay · R</p>}
        </div>

        <div className="grid gap-3 sm:grid-cols-2" role="group" aria-label="Answers">
          {q2.options.map((opt, k) => {
            const isAnswer = k === q2.answer;
            const isPicked = k === picked;
            const state = picked === null ? 'idle' : isAnswer ? 'right' : isPicked ? 'wrong' : 'dim';
            const isJp = q2.type !== 'wordToMeaning';
            return (
              <button
                key={k}
                onClick={() => choose(k)}
                disabled={picked !== null}
                className={clsx(
                  'flex min-h-16 items-center gap-3 rounded-2xl border-2 px-4 py-3 text-left font-bold transition',
                  state === 'idle' && 'border-slate-200 bg-white hover:-translate-y-0.5 hover:border-brand-300 hover:shadow-md dark:border-slate-700 dark:bg-slate-900',
                  state === 'right' && 'border-emerald-500 bg-emerald-50 text-emerald-800 dark:bg-emerald-500/15 dark:text-emerald-200',
                  state === 'wrong' && 'animate-shake border-rose-500 bg-rose-50 text-rose-800 dark:bg-rose-500/15 dark:text-rose-200',
                  state === 'dim' && 'border-slate-100 bg-white opacity-50 dark:border-slate-800 dark:bg-slate-900',
                )}
              >
                <span className={clsx('grid size-7 shrink-0 place-items-center rounded-lg text-xs font-extrabold', state === 'right' ? 'bg-emerald-500 text-white' : state === 'wrong' ? 'bg-rose-500 text-white' : 'bg-slate-100 text-slate-500 dark:bg-slate-800')}>
                  {state === 'right' ? <Check className="size-4" /> : state === 'wrong' ? <X className="size-4" /> : k + 1}
                </span>
                <span className={clsx(isJp ? 'jp text-2xl' : 'text-[15px]')}>{opt}</span>
              </button>
            );
          })}
        </div>

        {picked !== null && (
          <div className="mt-6 animate-fade-up rounded-2xl bg-slate-50 p-4 dark:bg-slate-800/60">
            <p className="font-extrabold">
              <span className="jp text-lg">{q2.word.japanese}</span> <span className="text-sm text-muted">({q2.word.romaji})</span> — {q2.word.meaning}
            </p>
            <p className="jp mt-1">{q2.word.exampleSentence}</p>
            <p className="text-sm text-muted">{q2.word.exampleTranslation}</p>
          </div>
        )}
      </div>

      <div className="mt-5 flex justify-end">
        <button ref={nextBtn} className="btn-primary h-12 px-6" disabled={picked === null} onClick={next}>
          {i + 1 >= questions.length ? 'See results' : 'Next'} <ArrowRight className="size-4" />
        </button>
      </div>
      <p className="mt-3 hidden text-center text-xs text-muted sm:block">Keys: 1–4 answer · Enter next · R replay</p>
    </div>
  );
}
