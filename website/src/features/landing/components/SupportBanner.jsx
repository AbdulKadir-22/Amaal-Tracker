import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import { FaHandshake } from 'react-icons/fa6';
import supportBannerBg from '../../../assets/background/support-banner-bg.webp';

export function SupportBanner({ onPartnerClick, onExploreClick }) {

  const handlePartner = (e) => {
    if (onPartnerClick) {
      e.preventDefault();
      onPartnerClick();
    }
  };

  const handleExplore = (e) => {
    if (onExploreClick) {
      e.preventDefault();
      onExploreClick();
    }
  };

  return (
    <section id="sponsorship" className="py-12 sm:py-16 bg-[#FAF9F5] overflow-hidden">
      <div className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8">
        <div
          className="relative rounded-[2rem] p-8 sm:p-10 md:p-12 overflow-hidden shadow-sm border border-[#DEECE2] flex items-center justify-center text-center bg-[#EEF6F1]"
          style={{
            backgroundImage: `url(${supportBannerBg})`,
            backgroundSize: 'cover',
            backgroundPosition: 'center',
            backgroundRepeat: 'no-repeat',
          }}
        >
          {/* Soft center gradient allowing left mosque and right lantern artwork to shine clearly */}
          <div className="absolute inset-0 bg-gradient-to-r from-transparent via-[#FAF9F5]/45 to-transparent pointer-events-none" />

          {/* Banner Content */}
          <div className="relative z-10 max-w-2xl mx-auto">
            <h2 className="font-serif-title text-2xl sm:text-3xl md:text-[34px] font-bold text-[#123321] tracking-tight leading-tight">
              Help Us Build Something Meaningful.
            </h2>

            <p className="mt-3 sm:mt-3.5 text-sm sm:text-base text-[#324D3E] font-normal leading-relaxed">
              Your support can help us complete development, improve the app, and make it accessible to more Muslims around the world.
            </p>

            {/* Action Buttons */}
            <div className="mt-6 sm:mt-8 flex flex-wrap items-center justify-center gap-3.5 sm:gap-4">
              {/* Partner Button */}
              <Link
                to="/contributors#sponsor-form"
                onClick={handlePartner}
                className="inline-flex items-center gap-2 px-6 sm:px-7 py-3 rounded-full text-sm font-semibold text-white bg-[#0A3825] hover:bg-[#0E4931] shadow-md transition-all duration-200 active:scale-95 cursor-pointer group"
              >
                <FaHandshake className="w-4 h-4 text-[#F2BD5B]" />
                <span>Partner With Us</span>
                <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
              </Link>

              {/* Explore Button */}
              <Link
                to="/project"
                onClick={handleExplore}
                className="inline-flex items-center gap-2 px-6 sm:px-7 py-3 rounded-full text-sm font-semibold text-[#143B27] bg-white/95 hover:bg-white border border-[#B9CDC0] shadow-xs transition-all duration-200 active:scale-95 cursor-pointer"
              >
                <span>Explore Our Work</span>
              </Link>
            </div>
          </div>
        </div>
      </div>
    </section>
  );
}

export default SupportBanner;
