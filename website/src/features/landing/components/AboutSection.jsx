import React from 'react';
import { Target, Eye, Users } from 'lucide-react';
import quranIllustration from '../../../assets/background/quran-mosque-illustration.webp';
import { VALUE_PROPOSITIONS } from '../data/landingData';

export function AboutSection() {
  const getIcon = (name) => {
    switch (name) {
      case 'Target':
        return <Target className="w-5 h-5 text-[#106A46]" />;
      case 'Eye':
        return <Eye className="w-5 h-5 text-[#106A46]" />;
      case 'Users':
        return <Users className="w-5 h-5 text-[#106A46]" />;
      default:
        return <Target className="w-5 h-5 text-[#106A46]" />;
    }
  };

  return (
    <section id="project" className="relative py-20 sm:py-24 bg-[#FAF9F5] overflow-hidden">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 lg:gap-14 items-center">
          {/* Left Column: Quran Mosque Illustration */}
          <div className="lg:col-span-5 flex justify-center">
            <div className="relative w-full max-w-md sm:max-w-lg lg:max-w-none">
              <div className="relative rounded-3xl overflow-hidden drop-shadow-[0_15px_35px_rgba(16,106,70,0.12)] transition-transform duration-300 hover:scale-[1.01]">
                <img
                  src={quranIllustration}
                  alt="Holy Quran on wooden rehal with mosque illustration"
                  loading="lazy"
                  decoding="async"
                  className="w-full h-auto object-contain select-none"
                />
              </div>
            </div>
          </div>

          {/* Right Column: Title, Copy & Value Proposition Cards */}
          <div className="lg:col-span-7 text-left">
            <h2 className="font-serif-title text-3xl sm:text-4xl lg:text-[42px] font-bold text-[#103020] tracking-tight leading-tight">
              What is Amaal Tracker?
            </h2>

            <p className="mt-5 text-base sm:text-lg text-[#354F3F] leading-relaxed font-normal">
              Amaal Tracker helps Muslims organize their spiritual life in a simple, beautiful, and motivating way. It brings together daily worship tracking, Qur'an, duas, dhikr, habits, and personal reflection — all in one place.
            </p>

            {/* 3 Value Cards */}
            <div className="mt-8 grid grid-cols-1 sm:grid-cols-3 gap-4">
              {VALUE_PROPOSITIONS.map((item) => (
                <div
                  key={item.id}
                  className="bg-white rounded-2xl p-5 border border-[#E4ECE7] shadow-[0_4px_16px_rgba(0,0,0,0.03)] hover:shadow-[0_8px_24px_rgba(16,106,70,0.08)] hover:border-[#106A46]/30 transition-all duration-200 group"
                >
                  {/* Icon circle */}
                  <div className="w-10 h-10 rounded-xl bg-[#EBF5EF] group-hover:bg-[#DFF0E5] flex items-center justify-center mb-3.5 transition-colors">
                    {getIcon(item.iconName)}
                  </div>

                  <h3 className="font-serif-title text-base font-bold text-[#123522] tracking-tight mb-1.5">
                    {item.title}
                  </h3>

                  <p className="text-xs sm:text-[13px] leading-relaxed text-[#556E5F]">
                    {item.description}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

export default AboutSection;
