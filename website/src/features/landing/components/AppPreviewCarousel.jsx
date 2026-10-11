import React, { useState, useId } from 'react';
import { ChevronLeft, ChevronRight, Maximize2, X } from 'lucide-react';
import { APP_PREVIEW_SCREENS } from '../data/landingData';
import PhoneMockup from './PhoneMockup';

export function AppPreviewCarousel() {
  const [activeIndex, setActiveIndex] = useState(2); // Center on "My Habits" by default
  const [lightboxScreen, setLightboxScreen] = useState(null);
  const carouselId = useId();

  const total = APP_PREVIEW_SCREENS.length;

  const handlePrev = () => {
    setActiveIndex((prev) => (prev === 0 ? total - 1 : prev - 1));
  };

  const handleNext = () => {
    setActiveIndex((prev) => (prev === total - 1 ? 0 : prev + 1));
  };

  return (
    <section className="py-20 sm:py-24 bg-[#FAF9F5] overflow-hidden select-none">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Section Heading */}
        <div className="text-center max-w-3xl mx-auto mb-12 sm:mb-16">
          <div className="inline-flex items-center justify-center gap-3 mb-2">
            <span className="w-8 h-[1px] bg-gradient-to-r from-transparent to-[#E5A93C]" />
            <span className="text-[#E5A93C] text-sm">✦</span>
            <h2 className="font-serif-title text-3xl sm:text-4xl lg:text-[40px] font-bold text-[#103020] tracking-tight">
              App Preview
            </h2>
            <span className="text-[#E5A93C] text-sm">✦</span>
            <span className="w-8 h-[1px] bg-gradient-to-l from-transparent to-[#E5A93C]" />
          </div>

          <p className="text-base sm:text-lg text-[#556E5F] font-normal">
            A look at the Amaal Tracker app and its key screens.
          </p>
        </div>

        {/* Carousel Container with Side Controls */}
        <div className="relative flex items-center justify-center">
          {/* Left Arrow Button */}
          <button
            onClick={handlePrev}
            aria-label="Previous app screen"
            className="absolute left-0 sm:left-4 lg:left-8 z-30 w-11 h-11 sm:w-12 sm:h-12 rounded-full bg-[#113B28] hover:bg-[#185238] text-white flex items-center justify-center shadow-lg hover:shadow-xl transition-all duration-200 active:scale-90 cursor-pointer"
          >
            <ChevronLeft className="w-6 h-6 text-emerald-200" />
          </button>

          {/* Right Arrow Button */}
          <button
            onClick={handleNext}
            aria-label="Next app screen"
            className="absolute right-0 sm:right-2 lg:right-6 z-30 w-10 h-10 sm:w-11 sm:h-11 rounded-full bg-[#113B28] hover:bg-[#185238] text-white flex items-center justify-center shadow-lg hover:shadow-xl transition-all duration-200 active:scale-90 cursor-pointer"
          >
            <ChevronRight className="w-5 h-5 sm:w-6 sm:h-6 text-emerald-200" />
          </button>

          {/* Panoramic Screen Cards View */}
          <div className="relative w-full max-w-5xl py-6 flex items-center justify-center overflow-hidden min-h-[480px] sm:min-h-[530px] md:min-h-[570px]">
            <div className="flex items-center justify-center gap-2 sm:gap-3 md:gap-4.5 px-2">
              {APP_PREVIEW_SCREENS.map((screen, idx) => {
                // Calculate circular relative distance from active index
                let offset = idx - activeIndex;
                if (offset < -Math.floor(total / 2)) offset += total;
                if (offset > Math.floor(total / 2)) offset -= total;

                const isCenter = offset === 0;
                const isAdjacent = Math.abs(offset) === 1;
                const isEdge = Math.abs(offset) === 2;
                const isHidden = Math.abs(offset) > 2;

                if (isHidden) return null;

                let scaleClass = 'scale-100 z-30 drop-shadow-2xl';
                let opacityClass = 'opacity-100';
                let sizeClass = 'w-[195px] sm:w-[215px] md:w-[230px]';

                if (isAdjacent) {
                  scaleClass = 'scale-[0.88] z-20';
                  opacityClass = 'opacity-85 hover:opacity-100';
                  sizeClass = 'w-[170px] sm:w-[185px] md:w-[200px] hidden sm:block';
                } else if (isEdge) {
                  scaleClass = 'scale-[0.76] z-10';
                  opacityClass = 'opacity-65 hover:opacity-90';
                  sizeClass = 'w-[150px] sm:w-[160px] md:w-[175px] hidden lg:block';
                }

                return (
                  <div
                    key={`${carouselId}-${screen.id}`}
                    onClick={() => setActiveIndex(idx)}
                    className={`relative transition-all duration-500 ease-out cursor-pointer transform ${scaleClass} ${opacityClass}`}
                  >
                    <PhoneMockup
                      screenType={screen.image ? 'image' : 'custom'}
                      imageSrc={screen.image}
                      alt={`${screen.title} Preview`}
                      className={sizeClass}
                    />

                    {/* Active Screen Badge / Quick Zoom Button */}
                    {isCenter && (
                      <div className="mt-3.5 text-center">
                        <span className="inline-flex items-center gap-1.5 px-3 py-0.5 rounded-full text-xs font-semibold bg-[#113B28] text-emerald-100 shadow-sm">
                          {screen.category}
                        </span>
                        {screen.image && (
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              setLightboxScreen(screen);
                            }}
                            className="ml-2 inline-flex items-center p-1 rounded-full text-emerald-800 hover:text-emerald-950 transition-colors"
                            title="Expand preview"
                          >
                            <Maximize2 className="w-3.5 h-3.5" />
                          </button>
                        )}
                      </div>
                    )}
                  </div>
                );
              })}
            </div>
          </div>
        </div>


        {/* Carousel Pagination Dots */}
        <div className="mt-6 flex items-center justify-center gap-2">
          {APP_PREVIEW_SCREENS.map((screen, idx) => (
            <button
              key={`dot-${screen.id}`}
              onClick={() => setActiveIndex(idx)}
              aria-label={`Go to slide ${idx + 1}: ${screen.title}`}
              className={`h-2 rounded-full transition-all duration-300 cursor-pointer ${
                activeIndex === idx
                  ? 'w-7 bg-[#113B28]'
                  : 'w-2 bg-[#D3E0D8] hover:bg-[#A8C2B3]'
              }`}
            />
          ))}
        </div>
      </div>

      {/* Lightbox Modal for high-res zoom */}
      {lightboxScreen && (
        <div
          className="fixed inset-0 z-50 bg-black/80 backdrop-blur-md flex items-center justify-center p-4"
          onClick={() => setLightboxScreen(null)}
        >
          <div
            className="relative max-w-sm w-full bg-[#032317] rounded-3xl p-4 shadow-2xl border border-emerald-800"
            onClick={(e) => e.stopPropagation()}
          >
            <button
              onClick={() => setLightboxScreen(null)}
              className="absolute top-3 right-3 p-2 rounded-full bg-black/40 text-white hover:bg-black/60 transition-colors"
            >
              <X className="w-5 h-5" />
            </button>
            <div className="mt-2 text-center text-white mb-3">
              <h4 className="font-serif-title text-lg font-bold">{lightboxScreen.title}</h4>
              <p className="text-xs text-emerald-200/80">{lightboxScreen.subtitle}</p>
            </div>
            <img
              src={lightboxScreen.image}
              alt={lightboxScreen.title}
              className="w-full rounded-2xl max-h-[75vh] object-contain mx-auto"
            />
          </div>
        </div>
      )}
    </section>
  );
}

export default AppPreviewCarousel;
