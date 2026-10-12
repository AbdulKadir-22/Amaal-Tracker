import { Target, Eye, Users } from 'lucide-react';
import quranIllustration from '../../../assets/background/quran-mosque-illustration.webp';

export function AboutSection() {
  return (
    <section id="project" className="relative py-20 sm:py-24 bg-[#FAF9F5] overflow-hidden">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-12 items-center">
          {/* Left Column: Quran Mosque Illustration */}
          <div className="lg:col-span-5 flex justify-center">
            <div className="relative w-full max-w-md sm:max-w-lg lg:max-w-none">
              <div className="relative overflow-hidden transition-transform duration-300 hover:scale-[1.01]">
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

          {/* Right Column: Title, Copy & Original Horizontal Mission Blocks */}
          <div className="lg:col-span-7 text-left">
            <h2 className="font-serif-title text-3xl sm:text-4xl lg:text-[42px] font-bold text-[#103020] tracking-tight leading-tight">
              What is Amaal Tracker?
            </h2>

            <p className="mt-4 sm:mt-5 text-sm sm:text-base text-[#354F3F] leading-relaxed font-normal max-w-2xl">
              Amaal Tracker helps Muslims organize their spiritual life in a simple, beautiful, and motivating way. It brings together daily worship tracking, Qur'an, duas, dhikr, habits, and personal reflection — all in one place.
            </p>

            {/* Authoritative Horizontal Mission, Vision, and For Everyone Row with Vertical Dividers */}
            <div className="mt-8 sm:mt-10 pt-6 border-t border-[#E5EDE8] grid grid-cols-1 sm:grid-cols-3 gap-6 sm:gap-4 divide-y sm:divide-y-0 sm:divide-x divide-[#E2EBE5]">
              {/* 1. Our Mission */}
              <div className="flex items-start gap-3 sm:pr-4">
                <div className="w-10 h-10 rounded-full bg-[#E5F2EB] flex items-center justify-center flex-shrink-0 text-[#106A46]">
                  <Target className="w-5 h-5 text-[#106A46]" />
                </div>
                <div>
                  <h3 className="font-serif-title text-[15px] sm:text-base font-bold text-[#113322]">
                    Our Mission
                  </h3>
                  <p className="text-xs text-[#556E5F] leading-snug mt-1">
                    To make it easier for Muslims to build consistent habits of worship and get closer to Allah.
                  </p>
                </div>
              </div>

              {/* 2. Our Vision */}
              <div className="flex items-start gap-3 pt-5 sm:pt-0 sm:px-4">
                <div className="w-10 h-10 rounded-full bg-[#E5F2EB] flex items-center justify-center flex-shrink-0 text-[#106A46]">
                  <Eye className="w-5 h-5 text-[#106A46]" />
                </div>
                <div>
                  <h3 className="font-serif-title text-[15px] sm:text-base font-bold text-[#113322]">
                    Our Vision
                  </h3>
                  <p className="text-xs text-[#556E5F] leading-snug mt-1">
                    A globally accessible app that supports a stronger, more mindful Muslim Ummah.
                  </p>
                </div>
              </div>

              {/* 3. For Everyone */}
              <div className="flex items-start gap-3 pt-5 sm:pt-0 sm:pl-4">
                <div className="w-10 h-10 rounded-full bg-[#E5F2EB] flex items-center justify-center flex-shrink-0 text-[#106A46]">
                  <Users className="w-5 h-5 text-[#106A46]" />
                </div>
                <div>
                  <h3 className="font-serif-title text-[15px] sm:text-base font-bold text-[#113322]">
                    For Everyone
                  </h3>
                  <p className="text-xs text-[#556E5F] leading-snug mt-1">
                    Designed for Muslims of all ages who want to organize their Islamic life.
                  </p>
                </div>
              </div>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

export default AboutSection;
