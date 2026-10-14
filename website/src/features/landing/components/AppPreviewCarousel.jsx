import { useState, useRef, useEffect, useCallback } from 'react';
import { ChevronLeft, ChevronRight, Maximize2, X } from 'lucide-react';
import { APP_PREVIEW_SCREENS } from '../data/landingData';
import PhoneMockup from './PhoneMockup';

const CLONED_SCREENS = [
  ...APP_PREVIEW_SCREENS.map((s) => ({ ...s, cloneKey: 's0' })),
  ...APP_PREVIEW_SCREENS.map((s) => ({ ...s, cloneKey: 's1' })),
  ...APP_PREVIEW_SCREENS.map((s) => ({ ...s, cloneKey: 's2' })),
];

export function AppPreviewCarousel() {
  const total = APP_PREVIEW_SCREENS.length;
  // Center initially on middle of Set 1 (total + floor(total / 2))
  const initialIndex = total + Math.floor(total / 2);
  const [displayIndex, setDisplayIndex] = useState(initialIndex);
  const [isTransitioning, setIsTransitioning] = useState(true);
  const [lightboxScreen, setLightboxScreen] = useState(null);

  const trackRef = useRef(null);
  const cardRef = useRef(null);
  const [cardWidth, setCardWidth] = useState(
    typeof window !== 'undefined'
      ? window.innerWidth < 640
        ? 180
        : window.innerWidth < 768
        ? 195
        : 210
      : 210
  );
  const [stride, setStride] = useState(
    typeof window !== 'undefined'
      ? window.innerWidth < 640
        ? 190
        : window.innerWidth < 768
        ? 209
        : 228
      : 228
  );

  const activeDotIndex = ((displayIndex % total) + total) % total;

  // Dynamically compute exact stride between phone cards based on card width + gap
  const updateStride = useCallback(() => {
    if (cardRef.current && trackRef.current) {
      const cardRect = cardRef.current.getBoundingClientRect();
      const cardW = cardRect.width;
      const gap = parseFloat(window.getComputedStyle(trackRef.current).gap) || 16;
      if (cardW > 0) {
        setCardWidth(cardW);
        setStride(cardW + gap);
      }
    }
  }, []);

  useEffect(() => {
    updateStride();
    window.addEventListener('resize', updateStride);
    return () => window.removeEventListener('resize', updateStride);
  }, [updateStride]);

  // Prevent background scroll when lightbox is open
  useEffect(() => {
    if (lightboxScreen) {
      const original = document.body.style.overflow;
      document.body.style.overflow = 'hidden';
      return () => {
        document.body.style.overflow = original;
      };
    }
  }, [lightboxScreen]);

  // Seamless boundary wrap when scrolling past set 0 or set 2
  useEffect(() => {
    if (displayIndex >= total * 2 || displayIndex < total) {
      const timer = setTimeout(() => {
        setIsTransitioning(false);
        setDisplayIndex((prev) => {
          if (prev >= total * 2) return prev - total;
          if (prev < total) return prev + total;
          return prev;
        });
        requestAnimationFrame(() => {
          requestAnimationFrame(() => {
            setIsTransitioning(true);
          });
        });
      }, 500);
      return () => clearTimeout(timer);
    }
  }, [displayIndex, total]);

  const handlePrev = () => {
    setDisplayIndex((prev) => prev - 1);
  };

  const handleNext = () => {
    setDisplayIndex((prev) => prev + 1);
  };

  const handleDotClick = (targetIdx) => {
    let diff = targetIdx - activeDotIndex;
    const half = Math.floor(total / 2);
    if (diff > half) diff -= total;
    if (diff < -half) diff += total;
    setDisplayIndex((prev) => prev + diff);
  };

  return (
    <section className="py-16 sm:py-20 bg-[#FAF9F5] overflow-hidden select-none">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        {/* Section Heading with Islamic Star Ornaments */}
        <div className="text-center max-w-3xl mx-auto mb-10 sm:mb-14">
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

        {/* Compact 5-Phone Panorama Container */}
        <div className="relative flex items-center justify-center max-w-5xl mx-auto">
          {/* Left Arrow Button */}
          <button
            onClick={handlePrev}
            aria-label="Previous app screen"
            className="absolute -left-2 sm:left-0 md:left-2 z-40 w-10 h-10 sm:w-11 sm:h-11 rounded-full bg-[#113B28] hover:bg-[#185238] text-white flex items-center justify-center shadow-lg transition-all duration-200 active:scale-90 cursor-pointer border border-emerald-700/40"
          >
            <ChevronLeft className="w-5 h-5 text-emerald-200" />
          </button>

          {/* Right Arrow Button */}
          <button
            onClick={handleNext}
            aria-label="Next app screen"
            className="absolute -right-2 sm:right-0 md:right-2 z-40 w-10 h-10 sm:w-11 sm:h-11 rounded-full bg-[#113B28] hover:bg-[#185238] text-white flex items-center justify-center shadow-lg transition-all duration-200 active:scale-90 cursor-pointer border border-emerald-700/40"
          >
            <ChevronRight className="w-5 h-5 text-emerald-200" />
          </button>

          {/* 5 Visible Phone Mockups Panorama */}
          <div className="relative w-full py-4 flex items-center overflow-hidden min-h-[460px] sm:min-h-[500px]">
            <div
              ref={trackRef}
              className={`flex items-center justify-start gap-2.5 sm:gap-3.5 md:gap-4.5 ${
                isTransitioning ? 'transition-transform duration-500 ease-out' : ''
              }`}
              style={{
                position: 'relative',
                left: '50%',
                transform: `translateX(-${displayIndex * stride + cardWidth / 2}px)`,
              }}
            >
              {CLONED_SCREENS.map((screen, idx) => {
                const distance = Math.abs(idx - displayIndex);
                const isCenter = distance === 0;
                const isAdjacent = distance === 1;
                const isEdge = distance === 2;

                let scaleClass;
                if (isCenter) {
                  scaleClass = 'scale-100 z-30 drop-shadow-xl opacity-100';
                } else if (isAdjacent) {
                  scaleClass = 'scale-[0.92] z-20 opacity-90 hover:opacity-100';
                } else if (isEdge) {
                  scaleClass = 'scale-[0.84] z-10 opacity-70 hover:opacity-90';
                } else {
                  scaleClass = 'scale-[0.76] z-0 opacity-0 pointer-events-none';
                }

                return (
                  <div
                    key={`${screen.cloneKey}-${screen.id}`}
                    ref={idx === initialIndex ? cardRef : null}
                    onClick={() => setDisplayIndex(idx)}
                    className={`relative transition-all duration-500 ease-out cursor-pointer transform flex-shrink-0 w-[180px] sm:w-[195px] md:w-[210px] ${scaleClass}`}
                  >
                    <PhoneMockup
                      screenType={screen.image ? 'image' : (screen.mockType || 'habits')}
                      imageSrc={screen.image}
                      alt={`${screen.title} Preview`}
                      className="w-full"
                    />

                    {/* Active Center Badge */}
                    {isCenter && (
                      <div className="mt-3 text-center">
                        <span className="inline-flex items-center gap-1.5 px-3 py-0.5 rounded-full text-xs font-semibold bg-[#113B28] text-emerald-100 shadow-sm border border-emerald-700/40">
                          {screen.category}
                        </span>
                        {screen.image && (
                          <button
                            onClick={(e) => {
                              e.stopPropagation();
                              setLightboxScreen(screen);
                            }}
                            className="ml-1.5 inline-flex items-center p-1 rounded-full text-emerald-800 hover:text-emerald-950 transition-colors"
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

        {/* 5 Carousel Pagination Dots */}
        <div className="mt-5 flex items-center justify-center gap-2">
          {APP_PREVIEW_SCREENS.map((screen, idx) => (
            <button
              key={`dot-${screen.id}`}
              onClick={() => handleDotClick(idx)}
              aria-label={`Go to slide ${idx + 1}: ${screen.title}`}
              className={`h-2 rounded-full transition-all duration-300 cursor-pointer ${
                activeDotIndex === idx
                  ? 'w-6 bg-[#113B28]'
                  : 'w-2 bg-[#D3E0D8] hover:bg-[#A8C2B3]'
              }`}
            />
          ))}
        </div>
      </div>

      {/* Lightbox Modal */}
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
              className="absolute top-3 right-3 p-2 rounded-full bg-black/40 text-white hover:bg-black/60 transition-colors cursor-pointer"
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
