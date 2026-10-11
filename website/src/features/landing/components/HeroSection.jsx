import React from 'react';
import { ArrowRight } from 'lucide-react';
import { FaHandshake } from 'react-icons/fa6';
import heroBg from '../../../assets/background/hero.webp';
import duaDetailsImg from '../../../assets/screenshot/03 Dua Details.webp';
import PhoneMockup from './PhoneMockup';

export function HeroSection({ onExploreClick, onSponsorClick }) {
  return (
    <section
      id="home"
      className="relative min-h-[820px] lg:min-h-[900px] pt-32 sm:pt-36 lg:pt-40 pb-20 sm:pb-24 overflow-hidden flex items-center bg-[#032317]"
      style={{
        backgroundImage: `url(${heroBg})`,
        backgroundSize: 'cover',
        backgroundPosition: 'top center',
        backgroundRepeat: 'no-repeat',
      }}
    >
      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 w-full z-10">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-6 items-center">
          {/* Left Column: Headline, Description & CTAs */}
          <div className="lg:col-span-7 xl:col-span-6 text-left">
            <h1 className="font-serif-title text-4xl sm:text-5xl md:text-6xl lg:text-[60px] font-bold tracking-tight text-white leading-[1.12]">
              Make Every Day Count.{' '}
              <span className="block mt-1 sm:mt-2 text-transparent bg-clip-text bg-gradient-to-r from-[#FCD87D] via-[#F2BD5B] to-[#E5A93C] drop-shadow-[0_2px_12px_rgba(229,169,60,0.3)]">
                Grow Closer to Allah.
              </span>
            </h1>

            <p className="mt-5 sm:mt-6 text-base sm:text-lg lg:text-[18px] leading-relaxed text-emerald-100/90 font-normal max-w-xl">
              <strong className="font-semibold text-white">Amaal Tracker</strong> is an all-in-one Islamic productivity companion to help Muslims build consistent habits of worship, remembrance, and reflection — one day at a time.
            </p>

            {/* CTAs */}
            <div className="mt-8 sm:mt-10 flex flex-wrap items-center gap-4 sm:gap-5">
              {/* Primary CTA */}
              <button
                onClick={onExploreClick}
                className="inline-flex items-center gap-2.5 px-6 sm:px-7 py-3.5 rounded-full text-base font-semibold text-white bg-[#0F5A3B] hover:bg-[#146E49] border border-emerald-500/40 shadow-[0_4px_20px_rgba(15,90,59,0.5)] hover:shadow-[0_6px_28px_rgba(20,110,73,0.7)] transition-all duration-200 active:scale-95 cursor-pointer group"
              >
                <span>Explore the Project</span>
                <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
              </button>

              {/* Secondary CTA */}
              <button
                onClick={onSponsorClick}
                className="inline-flex items-center gap-2.5 px-6 sm:px-7 py-3.5 rounded-full text-base font-semibold text-white bg-[#072F1F]/90 hover:bg-[#0B3D2A] border border-emerald-600/40 shadow-sm transition-all duration-200 active:scale-95 cursor-pointer"
              >
                <FaHandshake className="w-4 h-4 text-[#F2BD5B]" />
                <span>Become a Sponsor</span>
              </button>
            </div>
          </div>

          {/* Right Column: Layered Smartphone Mockups */}
          <div className="lg:col-span-5 xl:col-span-6 flex justify-center lg:justify-end overflow-hidden sm:overflow-visible">
            <div className="relative w-full max-w-[320px] sm:max-w-[380px] md:max-w-[430px] h-[460px] sm:h-[520px] md:h-[560px] flex items-center justify-center">
              {/* Back Phone (Dua Details) - Slightly tilted right and back */}
              <div
                className="absolute right-0 sm:right-2 md:right-4 top-2 sm:top-4 z-10 transition-transform duration-300 hover:z-30 hover:scale-[1.03]"
                style={{
                  transform: 'rotate(4deg) scale(0.92)',
                  filter: 'drop-shadow(0 20px 35px rgba(0,0,0,0.55))',
                }}
              >
                <PhoneMockup
                  screenType="image"
                  imageSrc={duaDetailsImg}
                  alt="Dua Details App Screen"
                  priority={true}
                  className="w-[195px] sm:w-[225px] md:w-[245px]"
                />
              </div>

              {/* Front Phone (My Habits) - Upright center/left */}
              <div
                className="absolute left-0 sm:left-2 md:left-4 top-8 sm:top-10 z-20 transition-transform duration-300 hover:scale-[1.03]"
                style={{
                  transform: 'rotate(-3deg) scale(0.98)',
                  filter: 'drop-shadow(0 25px 45px rgba(0,0,0,0.7))',
                }}
              >
                <PhoneMockup
                  screenType="custom"
                  alt="My Habits Screen"
                  priority={true}
                  className="w-[205px] sm:w-[235px] md:w-[255px]"
                />
              </div>
            </div>
          </div>
        </div>
      </div>

    </section>
  );
}

export default HeroSection;
