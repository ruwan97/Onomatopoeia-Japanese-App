import clsx from 'clsx';

export type MascotMood = 'happy' | 'wow' | 'thinking' | 'sad' | 'neutral';

/**
 * "Oto" — the app's original mascot: a little speech-bubble robot whose screen face
 * shows its mood and whose antenna is a sound meter.
 */
export default function Mascot({
  mood = 'happy',
  size = 120,
  className,
  animate = true,
  title = 'Oto, the app mascot',
}: {
  mood?: MascotMood;
  size?: number;
  className?: string;
  animate?: boolean;
  title?: string;
}) {
  const eye = '#7DE3FF';
  return (
    <svg
      viewBox="0 0 200 200"
      width={size}
      height={size}
      role="img"
      aria-label={title}
      className={clsx(animate && 'motion-safe:animate-[oto-bob_3s_ease-in-out_infinite]', className)}
    >
      <defs>
        <linearGradient id="oto-screen" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#1E88E5" />
          <stop offset="1" stopColor="#0D47A1" />
        </linearGradient>
        <linearGradient id="oto-body" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0" stopColor="#FFFFFF" />
          <stop offset="1" stopColor="#E3F0FF" />
        </linearGradient>
      </defs>

      {/* ground shadow */}
      <ellipse cx="100" cy="188" rx="46" ry="6" fill="#0D47A1" opacity="0.12" />

      {/* antenna = sound meter */}
      <g className={clsx(animate && 'motion-safe:[&>rect]:animate-[oto-eq_1.2s_ease-in-out_infinite]')}>
        <rect x="84" y="20" width="8" height="18" rx="4" fill="#4FA8F5" style={{ transformOrigin: '88px 38px', animationDelay: '0.2s' }} />
        <rect x="96" y="10" width="8" height="28" rx="4" fill="#F44336" style={{ transformOrigin: '100px 38px' }} />
        <rect x="108" y="20" width="8" height="18" rx="4" fill="#4FA8F5" style={{ transformOrigin: '112px 38px', animationDelay: '0.4s' }} />
      </g>

      {/* side "ear" speakers */}
      <rect x="18" y="78" width="16" height="40" rx="8" fill="#1E88E5" />
      <rect x="166" y="78" width="16" height="40" rx="8" fill="#1E88E5" />

      {/* speech-bubble body */}
      <path
        d="M70 38h60a40 40 0 0 1 40 40v50a40 40 0 0 1-40 40H92l-30 18 6-20a40 40 0 0 1-38-40V78a40 40 0 0 1 40-40z"
        fill="url(#oto-body)"
        stroke="#1565C0"
        strokeWidth="6"
        strokeLinejoin="round"
      />

      {/* screen face */}
      <rect x="48" y="58" width="104" height="80" rx="24" fill="url(#oto-screen)" />
      <rect x="56" y="64" width="40" height="8" rx="4" fill="#fff" opacity="0.18" />

      {/* cheeks */}
      <ellipse cx="66" cy="114" rx="8" ry="5" fill="#FF8FB1" opacity="0.75" />
      <ellipse cx="134" cy="114" rx="8" ry="5" fill="#FF8FB1" opacity="0.75" />

      <Face mood={mood} color={eye} />
    </svg>
  );
}

function Face({ mood, color }: { mood: MascotMood; color: string }) {
  const s = { stroke: color, strokeWidth: 7, strokeLinecap: 'round' as const, fill: 'none' };
  switch (mood) {
    case 'happy':
      return (
        <g>
          <path d="M70 98q10-14 20 0" {...s} />
          <path d="M110 98q10-14 20 0" {...s} />
          {/* mouth = little sound wave */}
          <path d="M86 118q4-6 8 0t8 0t8 0" {...s} strokeWidth={5} />
        </g>
      );
    case 'wow':
      return (
        <g>
          <circle cx="80" cy="94" r="9" fill={color} />
          <circle cx="120" cy="94" r="9" fill={color} />
          <circle cx="83" cy="91" r="3" fill="#fff" />
          <circle cx="123" cy="91" r="3" fill="#fff" />
          <ellipse cx="100" cy="120" rx="7" ry="8" fill={color} />
        </g>
      );
    case 'thinking':
      return (
        <g>
          <rect x="73" y="86" width="12" height="16" rx="6" fill={color} />
          <path d="M112 96h16" {...s} />
          <path d="M90 120h20" {...s} strokeWidth={5} />
        </g>
      );
    case 'sad':
      return (
        <g>
          <path d="M70 92q10 10 20 0" {...s} />
          <path d="M110 92q10 10 20 0" {...s} />
          <path d="M88 124q12-10 24 0" {...s} strokeWidth={5} />
        </g>
      );
    default:
      return (
        <g>
          <rect x="73" y="84" width="13" height="20" rx="6.5" fill={color} />
          <rect x="114" y="84" width="13" height="20" rx="6.5" fill={color} />
          <path d="M90 118q10 8 20 0" {...s} strokeWidth={5} />
        </g>
      );
  }
}
