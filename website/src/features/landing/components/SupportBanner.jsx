import React from 'react';
import { ArrowRight } from 'lucide-react';
import { FaHandshake } from 'react-icons/fa6';
import supportBannerBg from '../../../assets/background/support-banner-bg.webp';

export function SupportBanner({ onPartnerClick, onExploreClick }) {
  return (
    <section id="sponsorship" className="py-16 sm:py-20 bg-[#FAF9F5] overflow-hidden">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div
          className="relative rounded-[2.5rem] p-8 sm:p-12 md:p-16 overflow-hidden shadow-[0_15px_45px_rgba(16,106,70,0.08)] border border-[#E3EDE6] flex items-center justify-center text-center"
          style={{
            backgroundImage: `url(${supportBannerBg})`,
            backgroundSize: 'cover',
            backgroundPosition: 'center',
            backgroundRepeat: 'no-repeat',
          }}
        >
          {/* Subtle light center radial glow for text readability */}
          <div className="absolute inset-0 bg-[#FDFCF7]/60 sm:bg-[#FDFCF7]/40 backdrop-blur-[2px] pointer-events-none" />

          {/* Banner Content */}
          <div className="relative z-10 max-w-2xl mx-auto">
            <h2 className="font-serif-title text-3xl sm:text-4xl md:text-[42px] font-bold text-[#123321] tracking-tight leading-tight">
              Help Us Build Something Meaningful.
            </h2>

            <p className="mt-4 sm:mt-5 text-base sm:text-lg text-[#324D3E] font-normal leading-relaxed">
              Your support can help us complete development, improve the app, and make it accessible to more Muslims around the world.
            </p>

            {/* Action Buttons */}
            <div className="mt-8 sm:mt-10 flex flex-wrap items-center justify-center gap-4">
              {/* Partner Button */}
              <button
                onClick={onPartnerClick}
                className="inline-flex items-center gap-2.5 px-6 sm:px-7 py-3.5 rounded-full text-base font-semibold text-white bg-[#0A3825] hover:bg-[#0E4931] shadow-[0_4px_18px_rgba(10,56,37,0.35)] transition-all duration-200 active:scale-95 cursor-pointer group"
              >
                <FaHandshake className="w-4 h-4 text-[#F2BD5B]" />
                <span>Partner With Us</span>
                <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
              </button>

              {/* Explore Button */}
              <button
                onClick={onExploreClick}
                className="inline-flex items-center gap-2 px-6 sm:px-7 py-3.5 rounded-full text-base font-semibold text-[#143B27] bg-white/90 hover:bg-white border border-[#B9CDC0] shadow-sm transition-all duration-200 active:scale-95 cursor-pointer"
              >
                <span>Explore Our Work</span>
              </button>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

export default SupportBanner;
