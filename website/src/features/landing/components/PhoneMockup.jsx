import React from 'react';
import { Wifi, Battery, Signal, Flame, Check, Plus, Home, BookOpen, Clock, BarChart2, User } from 'lucide-react';

export function PhoneMockup({
  screenType = 'image',
  imageSrc,
  alt = 'Amaal Tracker App Screen',
  className = '',
  priority = false,
  scale = 1,
}) {
  return (
    <div
      className={`relative rounded-[2.5rem] sm:rounded-[3rem] p-2 sm:p-2.5 bg-gradient-to-b from-[#253A2F] via-[#12231B] to-[#0A1711] shadow-[0_20px_50px_-15px_rgba(0,0,0,0.7),0_0_0_1px_rgba(255,255,255,0.12)] select-none transition-transform duration-300 ${className}`}
      style={{
        transform: scale !== 1 ? `scale(${scale})` : undefined,
      }}
    >
      {/* Outer Phone Bezel Border Highlight */}
      <div className="relative rounded-[2rem] sm:rounded-[2.4rem] bg-[#031A12] overflow-hidden border border-emerald-950/80 aspect-[9/19] w-full flex flex-col">
        {/* Dynamic Island / Speaker notch */}
        <div className="absolute top-1.5 sm:top-2 left-1/2 -translate-x-1/2 z-30 h-3.5 sm:h-4 w-20 sm:w-24 bg-black rounded-full flex items-center justify-end px-1.5 sm:px-2">
          <div className="w-2 h-2 sm:w-2.5 sm:h-2.5 rounded-full bg-[#11241C]/80 mr-0.5 border border-white/5" />
        </div>

        {/* Status Bar */}
        <div className="relative z-20 flex items-center justify-between px-6 pt-3 text-[11px] text-white/90 font-medium tracking-tight">
          <span>9:41</span>
          <div className="flex items-center gap-1.5 opacity-90">
            <Signal className="w-3 h-3" />
            <Wifi className="w-3 h-3" />
            <Battery className="w-3.5 h-3.5" />
          </div>
        </div>

        {/* Content Area */}
        <div className="relative flex-1 w-full h-full overflow-hidden flex flex-col">
          {screenType === 'image' && imageSrc ? (
            <img
              src={imageSrc}
              alt={alt}
              loading={priority ? 'eager' : 'lazy'}
              decoding="async"
              className="w-full h-full object-cover object-top select-none"
            />
          ) : (
            /* Live Simulated "My Habits" Screen */
            <div className="w-full h-full bg-gradient-to-b from-[#042A1D] via-[#053222] to-[#021A12] text-white flex flex-col justify-between overflow-hidden">
              {/* Top Banner with Mosque Atmosphere & Brand Header */}
              <div className="px-5 pt-3 pb-2">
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

                <div className="mt-2">
                  <h3 className="font-serif-title text-base font-bold text-white tracking-tight">
                    My Habits
                  </h3>
                  <p className="text-[10px] text-emerald-200/80">
                    Small consistent steps lead to a better you.
                  </p>
                </div>
              </div>

              {/* Today's Progress Card */}
              <div className="mx-4 p-3 rounded-2xl bg-white text-[#132A1F] shadow-md">
                <div className="flex items-center justify-between mb-2">
                  <span className="text-[11px] font-bold text-emerald-950">Today's Progress</span>
                </div>
                <div className="flex items-center justify-between">
                  {/* Circular Gauge 67% */}
                  <div className="relative w-12 h-12 flex items-center justify-center">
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
                    <span className="absolute text-[10px] font-bold text-emerald-950">67%</span>
                  </div>

                  {/* Completed / Streak Stats */}
                  <div className="text-center px-2">
                    <span className="text-[8px] text-emerald-800/70 block">Completed</span>
                    <span className="text-xs font-bold text-emerald-950">4 / 6</span>
                  </div>
                  <div className="text-center">
                    <span className="text-[8px] text-emerald-800/70 block">Streak</span>
                    <div className="flex items-center gap-0.5 justify-center">
                      <Flame className="w-3 h-3 text-[#E5A93C] fill-[#E5A93C]" />
                      <span className="text-xs font-bold text-emerald-950">12 Days</span>
                    </div>
                  </div>
                </div>

                {/* Quote Card */}
                <div className="mt-2.5 pt-2 border-t border-emerald-100/70 flex items-center justify-between text-[9px] text-emerald-900/90">
                  <span className="italic truncate">"Consistency in small things leads to big changes."</span>
                  <span className="text-emerald-600 font-bold ml-1">›</span>
                </div>
              </div>

              {/* Filter Pills */}
              <div className="flex items-center gap-1.5 px-4 mt-2">
                <span className="px-2.5 py-0.5 rounded-full text-[9px] font-bold bg-[#1B5E41] text-white">
                  All
                </span>
                <span className="px-2 py-0.5 rounded-full text-[9px] text-emerald-200/80 bg-white/5">
                  Daily
                </span>
                <span className="px-2 py-0.5 rounded-full text-[9px] text-emerald-200/80 bg-white/5">
                  Weekly
                </span>
                <span className="px-2 py-0.5 rounded-full text-[9px] text-emerald-200/80 bg-white/5">
                  Personal
                </span>
              </div>

              {/* Habit Rows */}
              <div className="px-4 space-y-1.5 mt-2 mb-2 flex-1 overflow-hidden">
                <div className="flex items-center justify-between p-2 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <BookOpen className="w-3 h-3" />
                    </div>
                    <div>
                      <h4 className="text-[10px] font-bold leading-tight">Read Quran</h4>
                      <p className="text-[8px] text-emerald-800/70">Daily · After Fajr</p>
                    </div>
                  </div>
                  <div className="w-4 h-4 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                    <Check className="w-2.5 h-2.5" />
                  </div>
                </div>

                <div className="flex items-center justify-between p-2 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <Clock className="w-3 h-3" />
                    </div>
                    <div>
                      <h4 className="text-[10px] font-bold leading-tight">5 Daily Salah</h4>
                      <p className="text-[8px] text-emerald-800/70">Daily · All prayers</p>
                    </div>
                  </div>
                  <div className="w-4 h-4 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                    <Check className="w-2.5 h-2.5" />
                  </div>
                </div>

                <div className="flex items-center justify-between p-2 rounded-xl bg-white/95 text-[#132A1F]">
                  <div className="flex items-center gap-2">
                    <div className="w-6 h-6 rounded-lg bg-emerald-100/80 flex items-center justify-center text-emerald-800">
                      <span className="text-[10px]">📿</span>
                    </div>
                    <div>
                      <h4 className="text-[10px] font-bold leading-tight">Dhikr</h4>
                      <p className="text-[8px] text-emerald-800/70">Daily · 100 times</p>
                    </div>
                  </div>
                  <div className="w-4 h-4 rounded-full border border-emerald-300 flex items-center justify-center" />
                </div>
              </div>

              {/* Bottom Navigation */}
              <div className="relative bg-[#021A12] px-4 py-2 flex items-center justify-between text-white/70 border-t border-emerald-900/60">
                <div className="flex flex-col items-center">
                  <Home className="w-3.5 h-3.5" />
                  <span className="text-[7px] mt-0.5">Home</span>
                </div>
                <div className="flex flex-col items-center">
                  <BookOpen className="w-3.5 h-3.5" />
                  <span className="text-[7px] mt-0.5">Ibadah</span>
                </div>
                {/* Center Floating Plus Button */}
                <div className="-mt-4 w-7 h-7 rounded-full bg-[#106A46] text-white flex items-center justify-center shadow-lg border-2 border-[#021A12]">
                  <Plus className="w-4 h-4" />
                </div>
                <div className="flex flex-col items-center">
                  <BarChart2 className="w-3.5 h-3.5 text-emerald-400" />
                  <span className="text-[7px] mt-0.5 text-emerald-400 font-bold">Progress</span>
                </div>
                <div className="flex flex-col items-center">
                  <User className="w-3.5 h-3.5" />
                  <span className="text-[7px] mt-0.5">Profile</span>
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
