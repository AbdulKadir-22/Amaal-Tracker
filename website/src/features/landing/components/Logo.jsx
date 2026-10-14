export function Logo({ variant = 'light', className = '' }) {
  const isDark = variant === 'dark';

  return (
    <div className={`flex items-center gap-2.5 sm:gap-3 select-none ${className}`}>
      {/* App Icon from /public/app_icon.png */}
      <div className="relative w-9 h-9 sm:w-10 sm:h-10 flex-shrink-0 rounded-2xl overflow-hidden shadow-[0_2px_10px_rgba(229,169,60,0.3)] ring-1 ring-[#E5A93C]/40 group-hover:ring-[#E5A93C]/70 transition-all">
        <img
          src="/app_icon.png"
          alt="Amaal Tracker App Icon"
          className="w-full h-full object-cover"
        />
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
