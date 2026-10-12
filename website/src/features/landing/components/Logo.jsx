export function Logo({ variant = 'light', className = '' }) {
  const isDark = variant === 'dark';

  return (
    <div className={`flex items-center gap-2.5 sm:gap-3 select-none ${className}`}>
      {/* Authentic Circular Gold Crescent-and-Star Medallion */}
      <div className="relative w-9 h-9 sm:w-10 sm:h-10 flex-shrink-0">
        <svg
          viewBox="0 0 100 100"
          className="w-full h-full drop-shadow-[0_2px_8px_rgba(229,169,60,0.35)]"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <defs>
            <linearGradient id="goldGradient" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor="#FFF0B3" />
              <stop offset="45%" stopColor="#E5A93C" />
              <stop offset="100%" stopColor="#AD7115" />
            </linearGradient>
            <radialGradient id="starGlow" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stopColor="#FFF9E0" />
              <stop offset="70%" stopColor="#E5A93C" />
              <stop offset="100%" stopColor="#B8771A" />
            </radialGradient>
          </defs>

          {/* 4 Outer Compass Points (North, South, East, West) */}
          <polygon points="50,2 52.5,8 47.5,8" fill="url(#goldGradient)" />
          <polygon points="50,98 52.5,92 47.5,92" fill="url(#goldGradient)" />
          <polygon points="2,50 8,47.5 8,52.5" fill="url(#goldGradient)" />
          <polygon points="98,50 92,47.5 92,52.5" fill="url(#goldGradient)" />

          {/* 4 Diagonal Accent Dots on Rim */}
          <circle cx="18" cy="18" r="1.3" fill="url(#goldGradient)" />
          <circle cx="82" cy="18" r="1.3" fill="url(#goldGradient)" />
          <circle cx="18" cy="82" r="1.3" fill="url(#goldGradient)" />
          <circle cx="82" cy="82" r="1.3" fill="url(#goldGradient)" />

          {/* Outer Gold Ring */}
          <circle
            cx="50"
            cy="50"
            r="42"
            stroke="url(#goldGradient)"
            strokeWidth="3.2"
            fill="none"
          />

          {/* Fine Concentric Inner Ring */}
          <circle
            cx="50"
            cy="50"
            r="38"
            stroke="url(#goldGradient)"
            strokeWidth="0.8"
            strokeOpacity="0.5"
            fill="none"
          />

          {/* Crescent Moon (Left curving right) */}
          <path
            d="M51 22 C33 22, 21 35, 21 50 C21 65, 33 78, 51 78 C41 72, 35 62, 35 50 C35 38, 41 28, 51 22 Z"
            fill="url(#goldGradient)"
          />

          {/* Radiant 8-Pointed Star nestled inside the Crescent */}
          {/* Main 4 points */}
          <polygon
            points="60,35 63,47 75,50 63,53 60,65 57,53 45,50 57,47"
            fill="url(#starGlow)"
          />
          {/* 4 diagonal secondary points */}
          <polygon
            points="54,44 60,48 66,44 62,50 66,56 60,52 54,56 58,50"
            fill="url(#starGlow)"
          />

          {/* Sparkle Dots */}
          <circle cx="68" cy="38" r="1" fill="#FFEAA8" />
          <circle cx="66" cy="62" r="0.9" fill="#FFEAA8" />
        </svg>
      </div>

      {/* Wordmark: amaal TRACKER */}
      <div className="flex flex-col justify-center leading-none">
        <span
          className={`font-serif-title text-[22px] sm:text-[24px] font-bold tracking-tight leading-none ${
            isDark ? 'text-[#062D1D]' : 'text-white'
          }`}
        >
          amaal
        </span>
        <span className="text-[9px] sm:text-[9.5px] font-bold tracking-[0.38em] text-[#E5A93C] uppercase mt-1 pl-0.5">
          TRACKER
        </span>
      </div>
    </div>
  );
}

export default Logo;
