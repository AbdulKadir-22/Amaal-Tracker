import { EXPLORE_FEATURES } from '../data/landingData';

export function FeaturesGrid() {
  const renderIcon = (type) => {
    switch (type) {
      case 'Mosque':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="currentColor">
            <path d="M12 2a1 1 0 0 1 1 1v1.1c2.8.5 5 3 5 6v1H6v-1c0-3 2.2-5.5 5-6V3a1 1 0 0 1 1-1z" />
            <path d="M4 11h16v10H4V11zm7 5a1 1 0 0 0-1 1v4h2v-4a1 1 0 0 0-1-1z" />
            <path d="M2 13h2v8H2v-8zm18 0h2v8h-2v-8z" />
          </svg>
        );
      case 'Quran':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1-2.5-2.5Z" />
            <path d="M6 6h10" />
            <path d="M6 10h10" />
          </svg>
        );
      case 'Duas':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M18 11V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v2" />
            <path d="M14 10V4a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v3" />
            <path d="M10 10.5V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v6" />
            <path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.8-6-2.5L3 16.5a1.5 1.5 0 0 1 2.2-2L8 16" />
          </svg>
        );
      case 'Dhikr':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
            <circle cx="12" cy="4" r="1.8" />
            <circle cx="16.5" cy="5.5" r="1.8" />
            <circle cx="19.5" cy="9.5" r="1.8" />
            <circle cx="19.5" cy="14.5" r="1.8" />
            <circle cx="16.5" cy="18.5" r="1.8" />
            <circle cx="12" cy="20" r="1.8" />
            <circle cx="7.5" cy="18.5" r="1.8" />
            <circle cx="4.5" cy="14.5" r="1.8" />
            <circle cx="4.5" cy="9.5" r="1.8" />
            <circle cx="7.5" cy="5.5" r="1.8" />
          </svg>
        );
      case 'Habits':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="currentColor">
            <rect x="5" y="14" width="3.5" height="7" rx="1.5" />
            <rect x="10.25" y="9" width="3.5" height="12" rx="1.5" />
            <rect x="15.5" y="4" width="3.5" height="17" rx="1.5" />
          </svg>
        );
      case 'Journal':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <rect x="5" y="3" width="15" height="18" rx="2" />
            <line x1="9" y1="8" x2="15" y2="8" />
            <line x1="9" y1="12" x2="15" y2="12" />
            <line x1="9" y1="16" x2="13" y2="16" />
            <line x1="2" y1="6" x2="5" y2="6" />
            <line x1="2" y1="11" x2="5" y2="11" />
            <line x1="2" y1="16" x2="5" y2="16" />
          </svg>
        );
      case 'Reminders':
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9" />
            <path d="M10.3 21a1.94 1.94 0 0 0 3.4 0" />
          </svg>
        );
      case 'Streaks':
      default:
        return (
          <svg className="w-6 h-6 text-[#106A46]" viewBox="0 0 24 24" fill="currentColor">
            <polygon points="12 2 15.09 8.26 22 9.27 17 14.14 18.18 21.02 12 17.77 5.82 21.02 7 14.14 2 9.27 8.91 8.26 12 2" />
          </svg>
        );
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
              <div className="flex-1 min-w-0 text-left">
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
