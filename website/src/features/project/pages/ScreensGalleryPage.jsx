import { useState, useEffect } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import {
  ChevronLeft,
  X,
  Maximize2,
  ChevronRight,
  Sparkles,
  Layers,
  ArrowLeft,
  Download,
} from 'lucide-react';
import Footer from '../../landing/components/Footer';
import PhoneMockup from '../../landing/components/PhoneMockup';
import { ALL_UI_SCREENS, SCREEN_CATEGORIES } from '../../../shared/data/screenshotsData';

export function ScreensGalleryPage() {
  const [searchParams, setSearchParams] = useSearchParams();
  const initialCategory = searchParams.get('category') || 'All';
  const [activeCategory, setActiveCategory] = useState(
    SCREEN_CATEGORIES.includes(initialCategory) ? initialCategory : 'All'
  );
  const [magnifiedIndex, setMagnifiedIndex] = useState(null);

  useEffect(() => {
    window.scrollTo(0, 0);
  }, []);

  // Sync category changes with URL query parameter
  const handleCategoryChange = (category) => {
    setActiveCategory(category);
    if (category === 'All') {
      searchParams.delete('category');
      setSearchParams(searchParams);
    } else {
      setSearchParams({ category });
    }
  };

  const filteredScreens =
    activeCategory === 'All'
      ? ALL_UI_SCREENS
      : ALL_UI_SCREENS.filter(
          (s) => s.category.toLowerCase() === activeCategory.toLowerCase()
        );

  // Lock body scrolling when magnified modal is open to keep background fixed
  useEffect(() => {
    if (magnifiedIndex !== null) {
      const original = document.body.style.overflow;
      document.body.style.overflow = 'hidden';
      return () => {
        document.body.style.overflow = original;
      };
    }
  }, [magnifiedIndex]);

  // Keyboard navigation for magnified screen modal
  useEffect(() => {
    const handleKeyDown = (e) => {
      if (magnifiedIndex === null) return;
      if (e.key === 'Escape') {
        setMagnifiedIndex(null);
      } else if (e.key === 'ArrowRight') {
        setMagnifiedIndex((prev) => (prev + 1) % filteredScreens.length);
      } else if (e.key === 'ArrowLeft') {
        setMagnifiedIndex((prev) =>
          prev === 0 ? filteredScreens.length - 1 : prev - 1
        );
      }
    };
    window.addEventListener('keydown', handleKeyDown);
    return () => window.removeEventListener('keydown', handleKeyDown);
  }, [magnifiedIndex, filteredScreens.length]);

  const activeMagnifiedScreen =
    magnifiedIndex !== null ? filteredScreens[magnifiedIndex] : null;

  return (
    <div className="min-h-screen flex flex-col bg-[#FAF9F5]">
      {/* Hero Header with Islamic motifs and navigation breadcrumbs */}
      <section className="relative pt-32 pb-16 bg-[#032317] text-white overflow-hidden">
        {/* Subtle decorative glow */}
        <div className="absolute top-0 right-1/4 w-96 h-96 bg-emerald-600/10 rounded-full blur-3xl pointer-events-none" />
        <div className="absolute bottom-0 left-1/4 w-96 h-96 bg-[#E5A93C]/10 rounded-full blur-3xl pointer-events-none" />

        <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          {/* Back to Project navigation link */}
          <Link
            to="/project"
            className="inline-flex items-center gap-2 text-sm text-emerald-200/80 hover:text-white transition-colors mb-6 group cursor-pointer"
          >
            <ArrowLeft className="w-4 h-4 transition-transform group-hover:-translate-x-1" />
            <span>Back to Project Overview</span>
          </Link>

          <div className="flex flex-col md:flex-row md:items-end justify-between gap-6">
            <div>
              <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-emerald-500/30 bg-[#063321]/90 text-[#85E3B3] text-xs font-semibold mb-3">
                <Layers className="w-3.5 h-3.5 text-[#E5A93C]" />
                <span>Complete UI Gallery</span>
                <span className="text-[#E5A93C]">✦</span>
                <span>{ALL_UI_SCREENS.length} Screens</span>
              </div>
              <h1 className="font-serif-title text-3xl sm:text-4xl md:text-5xl font-bold tracking-tight text-white">
                All App UI Screens
              </h1>
              <p className="mt-3 text-base sm:text-lg text-emerald-100/80 max-w-2xl">
                Explore every screen and interaction designed for Amaal Tracker. Tap any screen below to zoom in and view high-resolution details.
              </p>
            </div>

            <div className="hidden sm:flex items-center gap-3 bg-[#021A12] px-4 py-2.5 rounded-2xl border border-emerald-800/60 text-xs text-emerald-200/90">
              <Sparkles className="w-4 h-4 text-[#E5A93C]" />
              <span>Tap any mockup to magnify & browse full size</span>
            </div>
          </div>
        </div>

        {/* Curved bottom edge */}
        <div className="absolute bottom-0 left-0 right-0 w-full overflow-hidden leading-none z-10 pointer-events-none">
          <svg
            viewBox="0 0 1440 40"
            fill="none"
            xmlns="http://www.w3.org/2000/svg"
            className="w-full h-6 sm:h-10 text-[#FAF9F5] preserve-3d"
            preserveAspectRatio="none"
          >
            <path
              d="M0,0 C480,35 960,35 1440,0 L1440,40 L0,40 Z"
              fill="currentColor"
            />
          </svg>
        </div>
      </section>

      {/* Screens Filter & Gallery Section */}
      <section className="py-12 sm:py-16 flex-1">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          {/* Category Filter Pills */}
          <div className="flex flex-wrap items-center justify-between gap-4 mb-10 pb-6 border-b border-[#E3ECE6]">
            <div className="flex flex-wrap items-center gap-2">
              {SCREEN_CATEGORIES.map((cat) => {
                const count =
                  cat === 'All'
                    ? ALL_UI_SCREENS.length
                    : ALL_UI_SCREENS.filter(
                        (s) => s.category.toLowerCase() === cat.toLowerCase()
                      ).length;
                const active = activeCategory.toLowerCase() === cat.toLowerCase();

                return (
                  <button
                    key={cat}
                    onClick={() => handleCategoryChange(cat)}
                    className={`inline-flex items-center gap-1.5 px-4 py-2 rounded-full text-xs sm:text-sm font-semibold transition-all duration-200 cursor-pointer ${
                      active
                        ? 'bg-[#106A46] text-white shadow-md shadow-[#106A46]/20'
                        : 'bg-white text-[#385344] hover:bg-[#EBF5EF] hover:text-[#106A46] border border-[#E2EBE5]'
                    }`}
                  >
                    <span>{cat}</span>
                    <span
                      className={`text-[10px] px-1.5 py-0.5 rounded-full font-bold ${
                        active
                          ? 'bg-emerald-900/60 text-emerald-200'
                          : 'bg-emerald-50 text-emerald-800'
                      }`}
                    >
                      {count}
                    </span>
                  </button>
                );
              })}
            </div>

            <div className="text-xs text-[#556E5F]">
              Showing <strong className="text-[#103020]">{filteredScreens.length}</strong> screens
            </div>
          </div>

          {/* Interactive Responsive Grid of Phone Mockups */}
          <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-4 gap-6 sm:gap-8">
            {filteredScreens.map((screen, idx) => (
              <div
                key={screen.id}
                onClick={() => setMagnifiedIndex(idx)}
                className="group bg-white rounded-3xl p-5 border border-[#E4ECE7] shadow-xs hover:shadow-xl hover:border-[#106A46]/40 transition-all duration-300 flex flex-col items-center cursor-pointer relative"
              >
                {/* Category Pill Tag */}
                <div className="w-full flex items-center justify-between mb-3 px-1">
                  <span className="text-[10px] font-bold uppercase tracking-wider px-2.5 py-1 rounded-full bg-[#EBF5EF] text-[#106A46]">
                    {screen.category}
                  </span>
                  <span className="text-xs text-[#6F8A79] group-hover:text-[#106A46] inline-flex items-center gap-1 transition-colors">
                    <Maximize2 className="w-3.5 h-3.5" />
                    <span className="text-[11px] font-medium hidden group-hover:inline">Zoom</span>
                  </span>
                </div>

                {/* Phone Mockup Frame */}
                <div className="w-full max-w-[210px] transition-transform duration-300 group-hover:scale-[1.03]">
                  <PhoneMockup
                    screenType="image"
                    imageSrc={screen.image}
                    alt={screen.title}
                    className="w-full"
                  />
                </div>

                {/* Title & Description */}
                <div className="mt-5 text-center w-full px-2">
                  <h3 className="font-serif-title text-base font-bold text-[#103020] group-hover:text-[#106A46] transition-colors">
                    {screen.title}
                  </h3>
                  <p className="mt-1 text-xs text-[#556E5F] line-clamp-2 leading-relaxed">
                    {screen.subtitle}
                  </p>
                </div>
              </div>
            ))}
          </div>
        </div>
      </section>

      {/* Magnify Lightbox Modal */}
      {activeMagnifiedScreen && (
        <div
          className="fixed inset-0 z-50 bg-black/85 backdrop-blur-md flex items-center justify-center p-3 sm:p-6 select-none animate-in fade-in duration-200"
          onClick={() => setMagnifiedIndex(null)}
        >
          {/* Close button */}
          <button
            onClick={() => setMagnifiedIndex(null)}
            aria-label="Close magnification view"
            className="absolute top-4 right-4 sm:top-6 sm:right-6 z-50 p-2.5 rounded-full bg-white/10 hover:bg-white/20 text-white transition-colors cursor-pointer border border-white/10"
          >
            <X className="w-6 h-6" />
          </button>

          {/* Previous Screen Arrow */}
          <button
            onClick={(e) => {
              e.stopPropagation();
              setMagnifiedIndex((prev) =>
                prev === 0 ? filteredScreens.length - 1 : prev - 1
              );
            }}
            aria-label="Previous screen"
            className="absolute left-2 sm:left-6 z-50 w-11 h-11 sm:w-13 sm:h-13 rounded-full bg-[#05281B] hover:bg-[#0B402C] text-white flex items-center justify-center shadow-2xl transition-transform active:scale-90 cursor-pointer border border-emerald-700/60"
          >
            <ChevronLeft className="w-6 h-6 text-emerald-200" />
          </button>

          {/* Next Screen Arrow */}
          <button
            onClick={(e) => {
              e.stopPropagation();
              setMagnifiedIndex((prev) => (prev + 1) % filteredScreens.length);
            }}
            aria-label="Next screen"
            className="absolute right-2 sm:right-6 z-50 w-11 h-11 sm:w-13 sm:h-13 rounded-full bg-[#05281B] hover:bg-[#0B402C] text-white flex items-center justify-center shadow-2xl transition-transform active:scale-90 cursor-pointer border border-emerald-700/60"
          >
            <ChevronRight className="w-6 h-6 text-emerald-200" />
          </button>

          {/* Centered Modal Content Card - fixed and fitted to viewport without scrolling */}
          <div
            className="relative max-w-sm sm:max-w-md w-full bg-[#032014] rounded-3xl p-4 sm:p-5 shadow-2xl border border-emerald-800/80 flex flex-col items-center overflow-hidden select-none"
            onClick={(e) => e.stopPropagation()}
          >
            {/* Header info */}
            <div className="w-full text-center text-white mb-2 sm:mb-3 px-3 flex-shrink-0">
              <span className="inline-block px-3 py-0.5 rounded-full text-[11px] font-semibold bg-emerald-900/80 text-[#85E3B3] border border-emerald-700/50 mb-1">
                {activeMagnifiedScreen.category} • {magnifiedIndex + 1} of {filteredScreens.length}
              </span>
              <h2 className="font-serif-title text-lg sm:text-xl font-bold tracking-tight text-white">
                {activeMagnifiedScreen.title}
              </h2>
              <p className="mt-0.5 text-xs text-emerald-200/80 leading-snug">
                {activeMagnifiedScreen.subtitle}
              </p>
            </div>

            {/* High-Resolution Screen Image Inside Fixed Phone Frame */}
            <div className="w-full max-w-[260px] sm:max-w-[295px] flex-shrink flex items-center justify-center">
              <div className="rounded-[2.2rem] p-2 bg-gradient-to-b from-[#253A2F] via-[#12231B] to-[#0A1711] shadow-[0_20px_50px_-10px_rgba(0,0,0,0.9),0_0_0_1px_rgba(255,255,255,0.18)]">
                <div className="rounded-[1.9rem] bg-[#031A12] overflow-hidden border border-emerald-950/80">
                  <img
                    src={activeMagnifiedScreen.image}
                    alt={activeMagnifiedScreen.title}
                    className="w-full max-h-[54vh] sm:max-h-[58vh] object-contain mx-auto select-none rounded-[1.8rem]"
                  />
                </div>
              </div>
            </div>

            {/* Keyboard shortcut hint */}
            <div className="mt-2.5 text-center text-[11px] text-emerald-300/60 hidden sm:block flex-shrink-0">
              Use ← and → arrow keys to browse, or Esc to close
            </div>
          </div>
        </div>
      )}

      <Footer variant="detailed" />
    </div>
  );
}

export default ScreensGalleryPage;
