import React from 'react';
import {
  BookOpen,
  BarChart3,
  FileText,
  Bell,
  Star,
} from 'lucide-react';
import { EXPLORE_FEATURES } from '../data/landingData';

export function FeaturesGrid() {
  const renderIcon = (type) => {
    switch (type) {
      case 'Mosque':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M12 3v3" />
            <path d="M12 6c-3 0-5 2.5-5 5.5V21h10V11.5C17 8.5 15 6 12 6z" />
            <path d="M4 21V13c0-1.5 1-2.5 2-2.5s2 1 2 2.5v8" />
            <path d="M16 21v-8c0-1.5 1-2.5 2-2.5s2 1 2 2.5v8" />
            <path d="M10 21v-4a2 2 0 0 1 4 0v4" />
          </svg>
        );
      case 'Quran':
        return <BookOpen className="w-5 h-5 text-[#106A46]" />;
      case 'Duas':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M18 11V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v0" />
            <path d="M14 10V4a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v2" />
            <path d="M10 10.5V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v8" />
            <path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.8-6-2.5L3 16.5a1.5 1.5 0 0 1 2.2-2L8 16" />
          </svg>
        );
      case 'Dhikr':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <circle cx="12" cy="5" r="2" />
            <circle cx="17" cy="7" r="2" />
            <circle cx="19" cy="12" r="2" />
            <circle cx="17" cy="17" r="2" />
            <circle cx="12" cy="19" r="2" />
            <circle cx="7" cy="17" r="2" />
            <circle cx="5" cy="12" r="2" />
            <circle cx="7" cy="7" r="2" />
          </svg>
        );
      case 'Habits':
        return <BarChart3 className="w-5 h-5 text-[#106A46]" />;
      case 'Journal':
        return <FileText className="w-5 h-5 text-[#106A46]" />;
      case 'Reminders':
        return <Bell className="w-5 h-5 text-[#106A46]" />;
      case 'Streaks':
        return <Star className="w-5 h-5 text-[#106A46]" />;
      default:
        return <Star className="w-5 h-5 text-[#106A46]" />;
    }
  };

  return (
    <section className="py-20 sm:py-24 bg-[#FAF9F5] overflow-hidden">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Section Header with Ornamental Dividers */}
        <div className="text-center max-w-3xl mx-auto mb-14">
          <div className="inline-flex items-center justify-center gap-3 mb-3">
            <span className="w-8 h-[1px] bg-gradient-to-r from-transparent to-[#E5A93C]" />
            <span className="text-[#E5A93C] text-sm">✦</span>
            <h2 className="font-serif-title text-3xl sm:text-4xl lg:text-[40px] font-bold text-[#103020] tracking-tight">
              Explore the App
            </h2>
            <span className="text-[#E5A93C] text-sm">✦</span>
            <span className="w-8 h-[1px] bg-gradient-to-l from-transparent to-[#E5A93C]" />
          </div>

          <p className="text-base sm:text-lg text-[#556E5F] font-normal">
            A complete set of tools to support your daily spiritual journey.
          </p>
        </div>

        {/* 8 Feature Cards Grid */}
        <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5 sm:gap-6">
          {EXPLORE_FEATURES.map((feat) => (
            <div
              key={feat.id}
              className="bg-white rounded-2xl p-5 sm:p-6 border border-[#E4ECE7] shadow-[0_4px_16px_rgba(0,0,0,0.02)] hover:shadow-[0_10px_26px_rgba(16,106,70,0.08)] hover:border-[#106A46]/35 transition-all duration-200 flex items-start gap-4 group cursor-pointer"
            >
              {/* Icon Container */}
              <div className="w-12 h-12 rounded-xl bg-[#EBF5EF] group-hover:bg-[#DEF0E5] flex items-center justify-center flex-shrink-0 transition-colors">
                {renderIcon(feat.iconName)}
              </div>

              {/* Title & Description */}
              <div className="flex-1 min-w-0">
                <h3 className="font-serif-title text-base sm:text-[17px] font-bold text-[#113322] tracking-tight mb-1">
                  {feat.title}
                </h3>
                <p className="text-xs sm:text-[13px] text-[#556E5F] leading-snug">
                  {feat.description}
                </p>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}

export default FeaturesGrid;
