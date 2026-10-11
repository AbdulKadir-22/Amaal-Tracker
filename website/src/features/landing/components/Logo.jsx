import React from 'react';

export function Logo({ variant = 'light', className = '' }) {
  const isDark = variant === 'dark';

  return (
    <div className={`flex items-center gap-3 select-none ${className}`}>
      {/* Golden Emblem Icon */}
      <div className="relative w-9 h-9 sm:w-10 sm:h-10 flex-shrink-0">
        <svg
          viewBox="0 0 100 100"
          className="w-full h-full drop-shadow-[0_2px_8px_rgba(229,169,60,0.35)]"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <defs>
            <linearGradient id="goldGrad" x1="0%" y1="0%" x2="100%" y2="100%">
              <stop offset="0%" stopColor="#F9D783" />
              <stop offset="50%" stopColor="#E5A93C" />
              <stop offset="100%" stopColor="#C4841D" />
            </linearGradient>
            <linearGradient id="goldGlow" x1="0%" y1="0%" x2="100%" y2="0%">
              <stop offset="0%" stopColor="#FFFFFF" stopOpacity="0.8" />
              <stop offset="100%" stopColor="#E5A93C" stopOpacity="0.2" />
            </linearGradient>
          </defs>

          {/* Mihrab / Arch Outer Border */}
          <path
            d="M50 8 C62 18, 86 28, 86 52 L86 82 C86 87, 82 91, 77 91 L23 91 C18 91, 14 87, 14 82 L14 52 C14 28, 38 18, 50 8 Z"
            stroke="url(#goldGrad)"
            strokeWidth="5"
            strokeLinejoin="round"
            fill="none"
          />

          {/* Crescent Moon */}
          <path
            d="M45 32 C56 32, 64 40, 64 51 C64 63, 53 72, 40 72 C35 72, 30 70, 26 66 C32 68, 41 65, 45 58 C49 51, 46 41, 40 37 C41.6 33.7, 43.2 32, 45 32 Z"
            fill="url(#goldGrad)"
          />

          {/* Verification checkmark inside the crescent */}
          <path
            d="M41 53 L49 61 L70 37"
            stroke="url(#goldGrad)"
            strokeWidth="5.5"
            strokeLinecap="round"
            strokeLinejoin="round"
          />
        </svg>
      </div>

      {/* Brand Name Typography */}
      <div className="flex flex-col leading-none">
        <span
          className={`font-serif-title text-xl sm:text-2xl font-bold tracking-tight ${
            isDark ? 'text-[#062D1D]' : 'text-white'
          }`}
        >
          amaal
        </span>
        <span
          className="text-[9px] sm:text-[10px] font-bold tracking-[0.28em] text-[#E5A93C] uppercase mt-0.5"
        >
          TRACKER
        </span>
      </div>
    </div>
  );
}

export default Logo;
