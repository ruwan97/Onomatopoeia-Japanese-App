// Japanese text-to-speech via the browser's Web Speech API
// (the web equivalent of flutter_tts with language 'ja-JP').

let cachedVoice: SpeechSynthesisVoice | null | undefined;

export const speechSupported = () =>
  typeof window !== 'undefined' && 'speechSynthesis' in window && 'SpeechSynthesisUtterance' in window;

function pickVoice(): SpeechSynthesisVoice | null {
  if (cachedVoice !== undefined) return cachedVoice;
  const voices = window.speechSynthesis.getVoices();
  if (!voices.length) return null; // not loaded yet — don't cache
  const ja = voices.filter((v) => v.lang.toLowerCase().startsWith('ja'));
  // Prefer higher-quality network/neural voices when the browser offers them.
  cachedVoice =
    ja.find((v) => /google|natural|neural|online/i.test(v.name)) ?? ja.find((v) => v.localService) ?? ja[0] ?? null;
  return cachedVoice;
}

if (speechSupported()) {
  window.speechSynthesis.addEventListener('voiceschanged', () => {
    cachedVoice = undefined;
    pickVoice();
  });
}

export function hasJapaneseVoice(): boolean {
  return speechSupported() && pickVoice() !== null;
}

export function speak(text: string, opts: { rate?: number; onEnd?: () => void } = {}): void {
  if (!speechSupported() || !text) {
    opts.onEnd?.();
    return;
  }
  const synth = window.speechSynthesis;
  synth.cancel();
  const u = new SpeechSynthesisUtterance(text);
  u.lang = 'ja-JP';
  const voice = pickVoice();
  if (voice) u.voice = voice;
  u.rate = opts.rate ?? 0.8;
  u.pitch = 1;
  u.onend = () => opts.onEnd?.();
  u.onerror = () => opts.onEnd?.();
  synth.speak(u);
}

export function stopSpeaking(): void {
  if (speechSupported()) window.speechSynthesis.cancel();
}
