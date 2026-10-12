import {
  Wifi,
  Battery,
  Signal,
  Flame,
  Check,
  Plus,
  Home,
  BookOpen,
  Clock,
  BarChart2,
  User,
  Heart,
  ChevronLeft,
  RotateCcw,
} from 'lucide-react';

export function PhoneMockup({
  screenType = 'habits',
  imageSrc,
  alt = 'Amaal Tracker App Screen',
  className = '',
  priority = false,
  scale = 1,
}) {
  return (
    <div
      className={`relative rounded-[2.5rem] sm:rounded-[3rem] p-2 sm:p-2.5 bg-gradient-to-b from-[#253A2F] via-[#12231B] to-[#0A1711] shadow-[0_20px_50px_-15px_rgba(0,0,0,0.7),0_0_0_1px_rgba(255,255,255,0.14)] select-none transition-transform duration-300 ${className}`}
      style={{
        transform: scale !== 1 ? `scale(${scale})` : undefined,
      }}
    >
      {/* Outer Phone Bezel */}
      <div className="relative rounded-[2rem] sm:rounded-[2.4rem] bg-[#031A12] overflow-hidden border border-emerald-950/80 aspect-[9/19.5] w-full flex flex-col">
        {/* Dynamic Island & Status Bar (for simulated non-image screens) */}
        {screenType !== 'image' && (
          <>
            <div className="absolute top-1 sm:top-1.5 left-1/2 -translate-x-1/2 z-30 h-3 sm:h-3.5 w-14 sm:w-16 bg-black rounded-full flex items-center justify-end px-1 sm:px-1.5">
              <div className="w-1.5 h-1.5 sm:w-2 sm:h-2 rounded-full bg-[#11241C]/80 mr-0.5 border border-white/5" />
            </div>

            <div className="relative z-20 flex items-center justify-between px-3 sm:px-3.5 pt-1.5 text-[10px] text-white/90 font-medium tracking-tight">
              <span className="whitespace-nowrap tabular-nums font-semibold shrink-0">9:41</span>
              <div className="flex items-center gap-1 opacity-90 shrink-0">
                <Signal className="w-2.5 h-2.5" />
                <Wifi className="w-2.5 h-2.5" />
                <Battery className="w-3 h-3" />
              </div>
            </div>
          </>
        )}

        {/* Screen Content Router */}
        <div className="relative flex-1 w-full h-full overflow-hidden flex flex-col">
          {screenType === 'image' && imageSrc ? (
            <img
              src={imageSrc}
              alt={alt}
              loading={priority ? 'eager' : 'lazy'}
              decoding="async"
              className="w-full h-full object-cover object-top select-none"
            />
          ) : screenType === 'dua-details' ? (
            /* Dua Details Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5 flex items-center justify-between border-b border-white/10 pb-2">
                <ChevronLeft className="w-4 h-4 text-emerald-200" />
                <span className="font-serif-title text-xs font-bold">Dua Details</span>
                <Heart className="w-3.5 h-3.5 text-emerald-200" />
              </div>

              <div className="px-3.5 py-2 flex-1 overflow-hidden flex flex-col justify-between">
                <div>
                  <div className="flex items-center justify-between mb-1.5">
                    <span className="text-[11px] font-bold text-white">Dua in the Morning</span>
                    <span className="text-[8px] bg-emerald-800/80 px-2 py-0.5 rounded-full text-emerald-200">
                      Morning & Evening
                    </span>
                  </div>

                  {/* Arabic text card */}
                  <div className="bg-white/95 text-[#0C3322] p-3 rounded-2xl shadow-sm text-center my-1.5">
                    <p className="font-serif text-sm font-bold leading-relaxed text-right mb-2 text-[#0D4E33]">
                      اللَّهُمَّ بِكَ أَصْبَحْنَا وَبِكَ أَمْسَيْنَا
                    </p>
                    <p className="text-[8px] text-[#2C4A3A] italic leading-tight text-left">
                      "O Allah, by You we enter the morning and by You we enter the evening..."
                    </p>
                  </div>

                  {/* Streak & Info */}
                  <div className="flex items-center justify-between px-2 py-1 text-[8px] text-emerald-200/90 bg-emerald-950/40 rounded-xl my-1.5">
                    <div className="flex items-center gap-1">
                      <Flame className="w-2.5 h-2.5 text-[#E5A93C]" />
                      <span>Streak 12 Days</span>
                    </div>
                    <span>Recited: Today, 7:15 AM</span>
                  </div>
                </div>

                {/* Recital Counter */}
                <div className="flex items-center justify-center gap-3 py-1.5">
                  <button className="text-[9px] text-emerald-300">‹ Previous</button>
                  <div className="w-9 h-9 rounded-full bg-[#106A46] text-white font-bold flex items-center justify-center shadow-md text-sm border-2 border-emerald-400/40">
                    1
                  </div>
                  <button className="text-[9px] text-emerald-300">Next Dua ›</button>
                </div>
              </div>

              {/* Bottom bar */}
              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5" />
                <BookOpen className="w-3.5 h-3.5 text-emerald-400" />
                <BarChart2 className="w-3.5 h-3.5" />
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : screenType === 'dhikr' ? (
            /* Dhikr Counter Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5 flex items-center justify-between">
                <ChevronLeft className="w-4 h-4 text-emerald-200" />
                <span className="font-serif-title text-xs font-bold">Dhikr Counter</span>
                <RotateCcw className="w-3.5 h-3.5 text-emerald-200" />
              </div>

              <div className="flex-1 flex flex-col items-center justify-center px-4">
                <span className="text-[10px] text-emerald-300 tracking-wider uppercase mb-1">
                  SubhanAllah
                </span>

                {/* Counter Ring */}
                <div className="relative w-28 h-28 flex items-center justify-center my-2">
                  <svg className="w-full h-full -rotate-90" viewBox="0 0 36 36">
                    <circle
                      cx="18"
                      cy="18"
                      r="15"
                      fill="none"
                      stroke="#073B25"
                      strokeWidth="2.5"
                    />
                    <circle
                      cx="18"
                      cy="18"
                      r="15"
                      fill="none"
                      stroke="#E5A93C"
                      strokeWidth="2.5"
                      strokeDasharray="33, 100"
                      strokeLinecap="round"
                    />
                  </svg>
                  <div className="absolute flex flex-col items-center">
                    <span className="font-serif text-3xl font-bold text-white leading-none">
                      33
                    </span>
                    <span className="text-[8px] text-emerald-300/80 mt-1">Target: 100</span>
                  </div>
                </div>

                <div className="w-full max-w-[140px] py-2 rounded-2xl bg-[#106A46] text-center text-xs font-bold text-white shadow-lg active:scale-95 cursor-pointer mt-2 border border-emerald-400/30">
                  Tap to Count
                </div>
              </div>

              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5" />
                <BookOpen className="w-3.5 h-3.5" />
                <div className="w-3.5 h-3.5 rounded-full border border-emerald-400 flex items-center justify-center text-[7px] text-emerald-400">
                  📿
                </div>
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : screenType === 'home' ? (
            /* Home / Welcome Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5">
                <span className="font-serif-title text-xs font-bold block">Assalamu Alaikum</span>
                <span className="text-[8px] text-emerald-200/80">Friday, 2 May 2025 · 4 Dhul Qadah 1446</span>
              </div>

              <div className="px-3.5 space-y-2 flex-1 justify-center flex flex-col">
                {/* Next Prayer Card */}
                <div className="bg-white/95 text-[#0C3322] p-2.5 rounded-2xl shadow-sm">
                  <div className="flex items-center justify-between">
                    <div>
                      <span className="text-[8px] text-[#4A6B5B] block font-semibold">Next Prayer</span>
                      <span className="font-serif text-xs font-bold text-[#0D4E33]">Dhuhr · 12:30 PM</span>
                    </div>
                    <div className="w-6 h-6 rounded-lg bg-emerald-100 flex items-center justify-center text-xs">
                      🕌
                    </div>
                  </div>
                </div>

                {/* 4 Action Tiles */}
                <div className="grid grid-cols-4 gap-1 text-center">
                  <div className="bg-emerald-900/60 p-1.5 rounded-xl border border-emerald-800/40">
                    <span className="text-xs">📖</span>
                    <span className="text-[7px] block mt-0.5 text-emerald-200">Qur'an</span>
                  </div>
                  <div className="bg-emerald-900/60 p-1.5 rounded-xl border border-emerald-800/40">
                    <span className="text-xs">🤲</span>
                    <span className="text-[7px] block mt-0.5 text-emerald-200">Duas</span>
                  </div>
                  <div className="bg-emerald-900/60 p-1.5 rounded-xl border border-emerald-800/40">
                    <span className="text-xs">📿</span>
                    <span className="text-[7px] block mt-0.5 text-emerald-200">Dhikr</span>
                  </div>
                  <div className="bg-emerald-900/60 p-1.5 rounded-xl border border-emerald-800/40">
                    <span className="text-xs">📊</span>
                    <span className="text-[7px] block mt-0.5 text-emerald-200">Habits</span>
                  </div>
                </div>

                {/* Mini Today's Progress */}
                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl flex items-center justify-between">
                  <span className="text-[9px] font-bold">Today's Progress</span>
                  <span className="text-[9px] font-bold text-[#106A46]">67%</span>
                </div>
              </div>

              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5 text-emerald-400" />
                <BookOpen className="w-3.5 h-3.5" />
                <BarChart2 className="w-3.5 h-3.5" />
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : screenType === 'duas' ? (
            /* Duas Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5">
                <span className="font-serif-title text-xs font-bold block">My Duas</span>
                <span className="text-[8px] text-emerald-200/80">Saved, favorite and authentic duas</span>
              </div>

              <div className="px-3.5 space-y-1.5 flex-1 justify-center flex flex-col">
                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Dua in the Morning</h5>
                    <p className="text-[7px] text-[#4A6B5B]">Morning & Evening</p>
                  </div>
                  <Heart className="w-3 h-3 text-[#106A46] fill-[#106A46]" />
                </div>

                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Dua After Fard Salah</h5>
                    <p className="text-[7px] text-[#4A6B5B]">After Salah</p>
                  </div>
                  <Heart className="w-3 h-3 text-[#106A46]" />
                </div>

                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Dua for Protection</h5>
                    <p className="text-[7px] text-[#4A6B5B]">Daily Protection</p>
                  </div>
                  <Heart className="w-3 h-3 text-[#106A46] fill-[#106A46]" />
                </div>
              </div>

              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5" />
                <BookOpen className="w-3.5 h-3.5 text-emerald-400" />
                <BarChart2 className="w-3.5 h-3.5" />
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : screenType === 'journal' ? (
            /* Journal Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5">
                <span className="font-serif-title text-xs font-bold block">My Journal</span>
                <span className="text-[8px] text-emerald-200/80">Spiritual reflections & gratitude</span>
              </div>

              <div className="px-3.5 space-y-1.5 flex-1 justify-center flex flex-col">
                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl">
                  <div className="flex items-center justify-between">
                    <span className="text-[7px] font-bold text-[#E5A93C] uppercase">02 May</span>
                    <span className="text-[7px] text-gray-400">10:14 PM</span>
                  </div>
                  <h5 className="text-[9px] font-bold mt-0.5">Grateful for Today</h5>
                  <p className="text-[7px] text-[#4A6B5B] truncate">Today was a peaceful day. Alhamdulillah...</p>
                </div>

                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl">
                  <div className="flex items-center justify-between">
                    <span className="text-[7px] font-bold text-[#E5A93C] uppercase">30 Apr</span>
                    <span className="text-[7px] text-gray-400">08:15 PM</span>
                  </div>
                  <h5 className="text-[9px] font-bold mt-0.5">Lessons in Patience</h5>
                  <p className="text-[7px] text-[#4A6B5B] truncate">Sometimes things don't go as planned...</p>
                </div>

                <div className="bg-white/95 text-[#0C3322] p-2 rounded-xl">
                  <div className="flex items-center justify-between">
                    <span className="text-[7px] font-bold text-[#E5A93C] uppercase">29 Apr</span>
                    <span className="text-[7px] text-gray-400">Ramadan</span>
                  </div>
                  <h5 className="text-[9px] font-bold mt-0.5">Ramadan Memories</h5>
                  <p className="text-[7px] text-[#4A6B5B] truncate">Reflecting on the blessed nights...</p>
                </div>
              </div>

              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5" />
                <BookOpen className="w-3.5 h-3.5" />
                <BarChart2 className="w-3.5 h-3.5 text-emerald-400" />
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : screenType === 'quran' ? (
            /* Quran Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              <div className="px-4 pt-2.5">
                <span className="font-serif-title text-xs font-bold block">Read Quran</span>
                <span className="text-[8px] text-emerald-200/80">Juz & Surah Reader Tracker</span>
              </div>

              <div className="px-3.5 space-y-1 flex-1 justify-center flex flex-col">
                <div className="bg-white/95 text-[#0C3322] p-1.5 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Juz 1</h5>
                    <p className="text-[7px] text-[#4A6B5B]">Al-Fatihah - Al-Baqarah (P. 1-21)</p>
                  </div>
                  <span className="text-[8px] text-[#106A46] font-bold">✓</span>
                </div>
                <div className="bg-white/95 text-[#0C3322] p-1.5 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Juz 2</h5>
                    <p className="text-[7px] text-[#4A6B5B]">Al-Baqarah (P. 22-41)</p>
                  </div>
                  <span className="text-[8px] text-[#106A46] font-bold">✓</span>
                </div>
                <div className="bg-white/95 text-[#0C3322] p-1.5 rounded-xl flex items-center justify-between">
                  <div>
                    <h5 className="text-[9px] font-bold">Juz 3</h5>
                    <p className="text-[7px] text-[#4A6B5B]">Al-Baqarah - Ali 'Imran (P. 42-61)</p>
                  </div>
                  <span className="text-[8px] text-gray-400">○</span>
                </div>
              </div>

              <div className="bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <Home className="w-3.5 h-3.5" />
                <BookOpen className="w-3.5 h-3.5 text-emerald-400" />
                <BarChart2 className="w-3.5 h-3.5" />
                <User className="w-3.5 h-3.5" />
              </div>
            </div>
          ) : (
            /* Live Simulated "My Habits" Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              {/* Top Banner with Mosque Atmosphere & Brand Header */}
              <div className="px-5 pt-3 pb-1.5">
                <div className="flex items-center justify-between">
                  <div className="flex items-center gap-1.5">
                    <div className="w-4 h-4 rounded-full border border-[#E5A93C] flex items-center justify-center">
                      <span className="text-[8px] text-[#E5A93C]">☾</span>
                    </div>
                    <span className="font-serif-title text-xs font-bold tracking-tight text-white">
                      amaal
                    </span>
                    <span className="text-[6px] tracking-widest text-[#E5A93C] uppercase font-bold">
                      TRACKER
                    </span>
                  </div>
                </div>

                <div className="mt-1.5">
                  <h3 className="font-serif-title text-sm font-bold text-white tracking-tight">
                    My Habits
                  </h3>
                  <p className="text-[9px] text-emerald-200/80">
                    Small consistent steps lead to a better you.
                  </p>
                </div>
              </div>

              {/* Today's Progress Card */}
              <div className="mx-3.5 p-2.5 rounded-2xl bg-white text-[#132A1F] shadow-md">
                <div className="flex items-center justify-between mb-1.5">
                  <span className="text-[10px] font-bold text-emerald-950">Today's Progress</span>
                </div>
                <div className="flex items-center justify-between">
                  {/* Circular Gauge 67% */}
                  <div className="relative w-11 h-11 flex items-center justify-center">
                    <svg className="w-full h-full -rotate-90" viewBox="0 0 36 36">
                      <path
                        className="text-emerald-100"
                        stroke="currentColor"
                        strokeWidth="3.5"
                        fill="none"
                        d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831"
                      />
                      <path
                        className="text-[#0E6845]"
                        stroke="currentColor"
                        strokeDasharray="67, 100"
                        strokeWidth="3.5"
                        strokeLinecap="round"
                        fill="none"
                        d="M18 2.0845 a 15.9155 15.9155 0 0 1 0 31.831 a 15.9155 15.9155 0 0 1 0 -31.831"
                      />
                    </svg>
                    <span className="absolute text-[9px] font-bold text-emerald-950">67%</span>
                  </div>

                  {/* Completed / Streak Stats */}
                  <div className="text-center px-1">
                    <span className="text-[7px] text-emerald-800/70 block">Completed</span>
                    <span className="text-xs font-bold text-emerald-950">4 / 6</span>
                  </div>
                  <div className="text-center">
                    <span className="text-[7px] text-emerald-800/70 block">Streak</span>
                    <div className="flex items-center gap-0.5 justify-center">
                      <Flame className="w-3 h-3 text-[#E5A93C] fill-[#E5A93C]" />
                      <span className="text-xs font-bold text-emerald-950">12 Days</span>
                    </div>
                  </div>
                </div>

                {/* Quote Card */}
                <div className="mt-2 pt-1.5 border-t border-emerald-100/70 flex items-center justify-between text-[8px] text-emerald-900/90">
                  <span className="italic truncate">"Consistency in small things leads to big changes."</span>
                  <span className="text-emerald-600 font-bold ml-1">›</span>
                </div>
              </div>

              {/* Filter Pills */}
              <div className="flex items-center gap-1 px-3.5 mt-1.5">
                <span className="px-2 py-0.5 rounded-full text-[8px] font-bold bg-[#1B5E41] text-white">
                  All
                </span>
                <span className="px-1.5 py-0.5 rounded-full text-[8px] text-emerald-200/80 bg-white/5">
                  Daily
                </span>
                <span className="px-1.5 py-0.5 rounded-full text-[8px] text-emerald-200/80 bg-white/5">
                  Weekly
                </span>
                <span className="px-1.5 py-0.5 rounded-full text-[8px] text-emerald-200/80 bg-white/5">
                  Personal
                </span>
              </div>

              {/* Habit Rows */}
              <div className="px-3.5 space-y-1.5 mt-1.5 mb-1 flex-1 overflow-hidden">
                <div className="flex items-center justify-between p-1.5 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-1.5">
                    <div className="w-5 h-5 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <BookOpen className="w-2.5 h-2.5" />
                    </div>
                    <div>
                      <h4 className="text-[9px] font-bold leading-tight">Read Quran</h4>
                      <p className="text-[7px] text-emerald-800/70">Daily · After Fajr</p>
                    </div>
                  </div>
                  <div className="w-3.5 h-3.5 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                    <Check className="w-2 h-2" />
                  </div>
                </div>

                <div className="flex items-center justify-between p-1.5 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-1.5">
                    <div className="w-5 h-5 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <Clock className="w-2.5 h-2.5" />
                    </div>
                    <div>
                      <h4 className="text-[9px] font-bold leading-tight">5 Daily Salah</h4>
                      <p className="text-[7px] text-emerald-800/70">Daily · All prayers</p>
                    </div>
                  </div>
                  <div className="w-3.5 h-3.5 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                    <Check className="w-2 h-2" />
                  </div>
                </div>

                <div className="flex items-center justify-between p-1.5 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-1.5">
                    <div className="w-5 h-5 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <span className="text-[9px]">📿</span>
                    </div>
                    <div>
                      <h4 className="text-[9px] font-bold leading-tight">Dhikr</h4>
                      <p className="text-[7px] text-emerald-800/70">Daily · 100 times</p>
                    </div>
                  </div>
                  <div className="w-3.5 h-3.5 rounded-full border border-emerald-300 flex items-center justify-center" />
                </div>
              </div>

              {/* Bottom Navigation */}
              <div className="relative bg-[#021A12] px-3.5 py-1.5 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <div className="flex flex-col items-center">
                  <Home className="w-3 h-3" />
                  <span className="text-[6px] mt-0.5">Home</span>
                </div>
                <div className="flex flex-col items-center">
                  <BookOpen className="w-3 h-3" />
                  <span className="text-[6px] mt-0.5">Ibadah</span>
                </div>
                {/* Center Floating Plus Button */}
                <div className="-mt-3 w-6 h-6 rounded-full bg-[#106A46] text-white flex items-center justify-center shadow-lg border-2 border-[#021A12]">
                  <Plus className="w-3.5 h-3.5" />
                </div>
                <div className="flex flex-col items-center">
                  <BarChart2 className="w-3 h-3 text-emerald-400" />
                  <span className="text-[6px] mt-0.5 text-emerald-400 font-bold">Progress</span>
                </div>
                <div className="flex flex-col items-center">
                  <User className="w-3 h-3" />
                  <span className="text-[6px] mt-0.5">Profile</span>
                </div>
              </div>
            </div>
          )}
        </div>
      </div>
    </div>
  );
}

export default PhoneMockup;
