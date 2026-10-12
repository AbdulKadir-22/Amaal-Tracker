import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  ChevronRight,
  Target,
  Eye,
  Users,
  BarChart3,
  Check,
  Heart,
  Home,
  LayoutGrid,
  TrendingUp,
  Cloud,
  Shield,
} from 'lucide-react';
import Footer from '../../landing/components/Footer';
import PhoneMockup from '../../landing/components/PhoneMockup';
import heroBg from '../../../assets/background/hero.webp';
import {
  PROJECT_OVERVIEW_CARDS,
  CORE_FEATURES,
  APP_SHOWCASE_SCREENS,
  USER_FLOWS,
  TECH_STACK,
  ROADMAP_STAGES,
} from '../data/projectData';

export function ProjectPage() {
  const [activeScreenFilter, setActiveScreenFilter] = useState('All');
  const navigate = useNavigate();

  const screenFilters = ['All', 'Home', 'Ibadah', 'Duas', 'Dhikr', 'Habits', 'Journal'];

  const filteredScreens = activeScreenFilter === 'All'
    ? APP_SHOWCASE_SCREENS
    : APP_SHOWCASE_SCREENS.filter(
        (s) => s.category.toLowerCase() === activeScreenFilter.toLowerCase()
      );

  const scrollTo = (id) => {
    const el = document.getElementById(id);
    if (el) el.scrollIntoView({ behavior: 'smooth' });
  };

  const renderIcon = (name) => {
    switch (name) {
      case 'Mosque':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="currentColor">
            <path d="M12 2a1 1 0 0 1 1 1v1.1c2.8.5 5 3 5 6v1H6v-1c0-3 2.2-5.5 5-6V3a1 1 0 0 1 1-1z" />
            <path d="M4 11h16v10H4V11zm7 5a1 1 0 0 0-1 1v4h2v-4a1 1 0 0 0-1-1z" />
            <path d="M2 13h2v8H2v-8zm18 0h2v8h-2v-8z" />
          </svg>
        );
      case 'Quran':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1-2.5-2.5Z" />
            <path d="M6 6h10" />
            <path d="M6 10h10" />
          </svg>
        );
      case 'Dhikr':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2.2" strokeLinecap="round" strokeLinejoin="round">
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
      case 'Duas':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M18 11V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v2" />
            <path d="M14 10V4a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v3" />
            <path d="M10 10.5V6a2 2 0 0 0-2-2v0a2 2 0 0 0-2 2v6" />
            <path d="M18 8a2 2 0 1 1 4 0v6a8 8 0 0 1-8 8h-2c-2.8 0-4.5-.8-6-2.5L3 16.5a1.5 1.5 0 0 1 2.2-2L8 16" />
          </svg>
        );
      case 'Habits':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="currentColor">
            <rect x="5" y="14" width="3.5" height="7" rx="1.5" />
            <rect x="10.25" y="9" width="3.5" height="12" rx="1.5" />
            <rect x="15.5" y="4" width="3.5" height="17" rx="1.5" />
          </svg>
        );
      case 'Journal':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <rect x="5" y="3" width="15" height="18" rx="2" />
            <line x1="9" y1="8" x2="15" y2="8" />
            <line x1="9" y1="12" x2="15" y2="12" />
            <line x1="9" y1="16" x2="13" y2="16" />
            <line x1="2" y1="6" x2="5" y2="6" />
            <line x1="2" y1="11" x2="5" y2="11" />
            <line x1="2" y1="16" x2="5" y2="16" />
          </svg>
        );
      case 'Trend':
        return <TrendingUp className="w-5 h-5 text-[#106A46]" />;
      case 'Reminders':
        return (
          <svg className="w-5 h-5 text-[#106A46]" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round">
            <path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9" />
            <path d="M10.3 21a1.94 1.94 0 0 0 3.4 0" />
          </svg>
        );
      default:
        return <Check className="w-5 h-5 text-[#106A46]" />;
    }
  };

  const renderTechIcon = (type) => {
    switch (type) {
      case 'flutter':
        return (
          <div className="w-9 h-9 rounded-xl bg-cyan-50 flex items-center justify-center">
            <svg className="w-5 h-5 text-cyan-500" viewBox="0 0 24 24" fill="currentColor">
              <path d="M14.314 0L2.3 12 6 15.7 21.686 0h-7.372zm.006 11.088L7.69 17.72 14.32 24h7.374l-9.988-9.984 2.614-2.928z" />
            </svg>
          </div>
        );
      case 'firebase':
        return (
          <div className="w-9 h-9 rounded-xl bg-amber-50 flex items-center justify-center">
            <svg className="w-5 h-5 text-amber-500" viewBox="0 0 24 24" fill="currentColor">
              <path d="M4.611 14.397L1.135 7.828c-.288-.544.116-1.196.728-1.173.344.013.65.207.785.524l3.177 7.426-1.214-.208zm14.778 0l-1.214.208 3.177-7.426a.885.885 0 01.785-.524c.612-.023 1.016.629.728 1.173l-3.476 6.569zM12 2l2.673 5.438-5.346 0L12 2zm-8.3 14.223L11.5 22.3a1.05 1.05 0 001 0l7.8-6.077L12 17.5l-8.3-1.277z" />
            </svg>
          </div>
        );
      case 'cloud':
        return (
          <div className="w-9 h-9 rounded-xl bg-sky-50 flex items-center justify-center text-sky-600">
            <Cloud className="w-5 h-5" />
          </div>
        );
      case 'analytics':
        return (
          <div className="w-9 h-9 rounded-xl bg-orange-50 flex items-center justify-center text-orange-600">
            <TrendingUp className="w-5 h-5" />
          </div>
        );
      case 'security':
        return (
          <div className="w-9 h-9 rounded-xl bg-emerald-50 flex items-center justify-center text-emerald-600">
            <Shield className="w-5 h-5" />
          </div>
        );
      default:
        return null;
    }
  };

  return (
    <div className="flex-1 flex flex-col">
      <main className="flex-1">
        {/* 1. Project Hero with Dark Emerald Mosque & Lantern Backdrop */}
        <section
          className="relative min-h-[520px] sm:min-h-[580px] pt-32 sm:pt-36 lg:pt-40 pb-24 overflow-hidden flex items-center bg-[#022316]"
          style={{
            backgroundImage: `url(${heroBg})`,
            backgroundSize: 'cover',
            backgroundPosition: 'top center',
            backgroundRepeat: 'no-repeat',
          }}
        >
          {/* Horizontal dark overlay for pristine text contrast on left, keeping mosque artwork bright on right */}
          <div className="absolute inset-0 bg-gradient-to-r from-[#021F14]/95 via-[#021F14]/70 to-transparent pointer-events-none" />

          <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 w-full z-10 text-left">
            <div className="max-w-2xl">
              {/* Badge Tag */}
              <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full border border-emerald-500/30 bg-[#063321]/80 text-[#85E3B3] text-xs font-semibold mb-6 shadow-sm backdrop-blur-sm">
                <span>The Project</span>
              </div>

              <h1 className="font-serif-title text-4xl sm:text-5xl md:text-[52px] lg:text-[54px] font-bold tracking-tight text-white leading-[1.14] max-w-xl">
                A Complete Islamic <br className="hidden sm:inline" />Companion
              </h1>

              <p className="mt-4 sm:mt-5 text-base sm:text-lg text-emerald-100/90 leading-relaxed font-normal max-w-xl">
                Amaal Tracker is a comprehensive Islamic productivity app designed to help Muslims build consistent habits of worship, remembrance, learning, and reflection — all in one place.
              </p>

              {/* CTAs */}
              <div className="mt-8 flex flex-wrap items-center gap-4">
                <button
                  onClick={() => scrollTo('screens')}
                  className="inline-flex items-center gap-2 px-6 py-3.5 rounded-full text-sm font-semibold text-white bg-[#0F5A3B] hover:bg-[#146E49] border border-emerald-500/40 shadow-lg transition-all duration-200 active:scale-95 cursor-pointer"
                >
                  <span>Explore Screens</span>
                  <ChevronRight className="w-4 h-4" />
                </button>

                <button
                  onClick={() => scrollTo('overview')}
                  className="inline-flex items-center gap-2 px-6 py-3.5 rounded-full text-sm font-semibold text-white bg-[#072F1F]/90 hover:bg-[#0B3D2A] border border-emerald-600/40 shadow-sm transition-all duration-200 active:scale-95 cursor-pointer"
                >
                  <span>Our Vision</span>
                  <ChevronRight className="w-4 h-4" />
                </button>
              </div>
            </div>
          </div>

          {/* Organic Curved Wave Transition to cream background */}
          <div className="absolute bottom-0 left-0 right-0 w-full overflow-hidden leading-none z-20 pointer-events-none">
            <svg
              viewBox="0 0 1440 60"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
              className="w-full h-8 sm:h-12 md:h-16 text-[#FAF9F5] preserve-3d"
              preserveAspectRatio="none"
            >
              <path
                d="M0,0 C480,55 960,55 1440,0 L1440,60 L0,60 Z"
                fill="currentColor"
              />
            </svg>
          </div>
        </section>

        {/* 2. Project Overview */}
        <section id="overview" className="py-16 sm:py-20 bg-[#FAF9F5]">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 lg:gap-12 items-start">
              {/* Left Column: Heading & Narrative */}
              <div className="lg:col-span-5">
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  Project Overview
                </h2>
                <p className="mt-4 sm:mt-5 text-sm sm:text-base text-[#354F3F] leading-relaxed font-normal">
                  Amaal Tracker aims to make it easier for Muslims to stay connected with Allah through simple, consistent daily actions. It combines essential Islamic tools in one beautifully designed app, helping users track their ibadah, develop good habits, and reflect on their spiritual journey.
                </p>
              </div>

              {/* Right Column: 3 Side-by-Side Vertical Cards */}
              <div className="lg:col-span-7 grid grid-cols-1 sm:grid-cols-3 gap-3.5">
                {PROJECT_OVERVIEW_CARDS.map((card) => (
                  <div
                    key={card.id}
                    className="bg-white rounded-2xl p-5 border border-[#E4ECE7] shadow-xs hover:shadow-sm transition-shadow flex flex-col items-start"
                  >
                    <div className="w-10 h-10 rounded-full bg-[#EBF5EF] flex items-center justify-center flex-shrink-0 text-[#106A46] mb-3.5">
                      {card.id === 'mission' && <Target className="w-5 h-5" />}
                      {card.id === 'vision' && <Eye className="w-5 h-5" />}
                      {card.id === 'users' && <Users className="w-5 h-5" />}
                    </div>
                    <div>
                      <h3 className="font-serif-title text-sm sm:text-base font-bold text-[#113322] mb-1.5">
                        {card.title}
                      </h3>
                      <p className="text-xs text-[#556E5F] leading-relaxed">
                        {card.description}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>

        {/* 3. Core Features */}
        <section className="py-16 sm:py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between mb-10 gap-4">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  Core Features
                </h2>
                <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                  A complete set of Islamic tools for a more consistent and meaningful life.
                </p>
              </div>
              <a
                href="#screens"
                onClick={(e) => {
                  e.preventDefault();
                  scrollTo('screens');
                }}
                className="text-xs sm:text-sm font-semibold text-[#106A46] hover:text-[#0C4E33] inline-flex items-center gap-1 group"
              >
                <span>See All Features</span>
                <ChevronRight className="w-4 h-4 transition-transform group-hover:translate-x-0.5" />
              </a>
            </div>

            {/* 8 Feature Cards */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 sm:gap-5">
              {CORE_FEATURES.map((feat) => (
                <div
                  key={feat.id}
                  className="bg-white rounded-2xl p-5 border border-[#E4ECE7] shadow-sm hover:shadow-md hover:border-[#106A46]/30 transition-all flex items-start gap-3.5 group"
                >
                  <div className="w-10 h-10 rounded-xl bg-[#EBF5EF] group-hover:bg-[#DEF0E5] flex items-center justify-center flex-shrink-0 transition-colors">
                    {renderIcon(feat.iconName)}
                  </div>
                  <div>
                    <h3 className="font-serif-title text-sm sm:text-base font-bold text-[#113322] mb-1">
                      {feat.title}
                    </h3>
                    <p className="text-xs text-[#556E5F] leading-relaxed">
                      {feat.description}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 4. App UI Showcase */}
        <section id="screens" className="py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col md:flex-row md:items-end justify-between mb-12 gap-6">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  App UI Showcase
                </h2>
                <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                  A glimpse of the actual app screens. A clean, intuitive and beautiful design.
                </p>
              </div>

              {/* Category Filter Pills */}
              <div className="flex flex-wrap items-center gap-1.5 bg-white p-1 rounded-full border border-[#E2EBE5] shadow-xs">
                {screenFilters.map((tab) => (
                  <button
                    key={tab}
                    onClick={() => setActiveScreenFilter(tab)}
                    className={`px-3.5 py-1.5 rounded-full text-xs font-semibold transition-all cursor-pointer ${
                      activeScreenFilter === tab
                        ? 'bg-[#106A46] text-white shadow-xs'
                        : 'text-[#4A6858] hover:text-[#113322] hover:bg-[#F0F5F2]'
                    }`}
                  >
                    {tab}
                  </button>
                ))}
              </div>
            </div>

            {/* 6 Phone Showcase Cards */}
            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-6 gap-6 justify-center">
              {filteredScreens.map((screen) => (
                <div key={screen.id} className="flex flex-col items-center text-center">
                  <div className="w-[185px] transition-transform duration-300 hover:scale-[1.03]">
                    <PhoneMockup
                      screenType={screen.screenType}
                      alt={screen.title}
                      className="w-full"
                    />
                  </div>

                  <div className="mt-4">
                    <h3 className="font-serif-title text-sm font-bold text-[#123321]">
                      {screen.title}
                    </h3>
                    <p className="mt-0.5 text-[11px] text-[#556E5F] leading-tight max-w-[170px]">
                      {screen.subtitle}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 5. User Flows */}
        <section className="py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between mb-12 gap-4">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  User Flows
                </h2>
                <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                  Simple and intuitive flows to make the experience seamless.
                </p>
              </div>
              <span className="text-xs sm:text-sm font-semibold text-[#106A46] inline-flex items-center gap-1 cursor-pointer">
                <span>View All Flows</span>
                <ChevronRight className="w-4 h-4" />
              </span>
            </div>

            {/* 5 Connected Steps */}
            <div className="grid grid-cols-1 md:grid-cols-5 gap-6 relative">
              {USER_FLOWS.map((flow, idx) => (
                <div key={flow.step} className="flex flex-col items-center text-center relative group">
                  {/* Step Icon Circle */}
                  <div className="w-14 h-14 rounded-full bg-white border border-[#D5E3DA] shadow-sm flex items-center justify-center text-[#106A46] mb-4 relative z-10 group-hover:border-[#106A46] transition-colors">
                    {flow.icon === 'Home' && <Home className="w-6 h-6" />}
                    {flow.icon === 'Grid' && <LayoutGrid className="w-6 h-6" />}
                    {flow.icon === 'Check' && (
                      <div className="w-8 h-8 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                        <Check className="w-4 h-4" />
                      </div>
                    )}
                    {flow.icon === 'BarChart' && <BarChart3 className="w-6 h-6" />}
                    {flow.icon === 'Heart' && (
                      <div className="w-8 h-8 rounded-full bg-[#106A46] text-white flex items-center justify-center">
                        <Heart className="w-4 h-4 fill-white" />
                      </div>
                    )}
                  </div>

                  {/* Connecting Arrow for desktop */}
                  {idx < USER_FLOWS.length - 1 && (
                    <div className="hidden md:block absolute top-7 left-[65%] w-[70%] h-[1px] bg-emerald-200 z-0">
                      <ChevronRight className="absolute right-0 -top-2 w-4 h-4 text-emerald-400" />
                    </div>
                  )}

                  <h3 className="font-serif-title text-sm sm:text-base font-bold text-[#113322] mb-1">
                    {flow.title}
                  </h3>
                  <p className="text-xs text-[#556E5F] leading-relaxed max-w-[180px]">
                    {flow.description}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 6. Design System */}
        <section className="py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col lg:flex-row lg:items-center justify-between mb-12 gap-8">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  Design System
                </h2>
                <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                  A clean and consistent design language inspired by Islamic aesthetics.
                </p>
              </div>

              {/* 4 Color Swatches */}
              <div className="flex flex-wrap items-center gap-3">
                <div className="flex items-center gap-2 bg-white px-3 py-2 rounded-xl border border-[#E3ECE6] shadow-xs">
                  <div className="w-7 h-7 rounded-lg bg-[#063B2B] shadow-xs" />
                  <div className="text-[11px] leading-tight">
                    <span className="font-bold text-[#123321] block">Primary</span>
                    <span className="text-gray-400">#063B2B</span>
                  </div>
                </div>

                <div className="flex items-center gap-2 bg-white px-3 py-2 rounded-xl border border-[#E3ECE6] shadow-xs">
                  <div className="w-7 h-7 rounded-lg bg-[#0A7D45] shadow-xs" />
                  <div className="text-[11px] leading-tight">
                    <span className="font-bold text-[#123321] block">Brand Green</span>
                    <span className="text-gray-400">#0A7D45</span>
                  </div>
                </div>

                <div className="flex items-center gap-2 bg-white px-3 py-2 rounded-xl border border-[#E3ECE6] shadow-xs">
                  <div className="w-7 h-7 rounded-lg bg-[#D6AC50] shadow-xs" />
                  <div className="text-[11px] leading-tight">
                    <span className="font-bold text-[#123321] block">Accent Gold</span>
                    <span className="text-gray-400">#D6AC50</span>
                  </div>
                </div>

                <div className="flex items-center gap-2 bg-white px-3 py-2 rounded-xl border border-[#E3ECE6] shadow-xs">
                  <div className="w-7 h-7 rounded-lg bg-[#F7F8F3] border border-gray-200 shadow-xs" />
                  <div className="text-[11px] leading-tight">
                    <span className="font-bold text-[#123321] block">Background</span>
                    <span className="text-gray-400">#F7F8F3</span>
                  </div>
                </div>
              </div>
            </div>

            {/* Typography, Icons, Buttons Cards Grid */}
            <div className="grid grid-cols-1 md:grid-cols-3 gap-6">
              {/* Typography */}
              <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm flex items-center justify-around">
                <div className="text-center">
                  <span className="font-serif text-3xl font-bold text-[#103020] block mb-1">
                    Aa
                  </span>
                  <span className="text-xs font-bold text-[#113322] block">Playfair Display</span>
                  <span className="text-[10px] text-gray-400">Headings</span>
                </div>
                <div className="h-12 w-[1px] bg-gray-200" />
                <div className="text-center">
                  <span className="font-sans text-3xl font-bold text-[#103020] block mb-1">
                    Aa
                  </span>
                  <span className="text-xs font-bold text-[#113322] block">Inter</span>
                  <span className="text-[10px] text-gray-400">Body Text</span>
                </div>
              </div>

              {/* Iconography */}
              <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm flex items-center justify-center gap-2 flex-wrap">
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Mosque')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Quran')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Dhikr')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Duas')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Habits')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Journal')}
                </div>
                <div className="w-8 h-8 rounded-lg bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                  {renderIcon('Reminders')}
                </div>
              </div>

              {/* Buttons */}
              <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm flex items-center justify-center gap-3">
                <button className="px-4 py-2 rounded-full text-xs font-semibold text-white bg-[#0F5A3B] flex items-center gap-1.5 shadow-xs">
                  <span>Primary Button</span>
                  <ChevronRight className="w-3.5 h-3.5" />
                </button>
                <button className="px-4 py-2 rounded-full text-xs font-semibold text-[#143B27] bg-white border border-[#B9CDC0] shadow-2xs">
                  <span>Secondary Button</span>
                </button>
              </div>
            </div>
          </div>
        </section>

        {/* 7. Technology & Architecture */}
        <section className="py-10 sm:py-12 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="mb-6 sm:mb-8">
              <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                Technology & Architecture
              </h2>
              <p className="mt-1.5 text-sm sm:text-base text-[#556E5F]">
                Built with modern and reliable technologies for a scalable and maintainable app.
              </p>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 md:grid-cols-3 lg:grid-cols-5 gap-3.5 sm:gap-4">
              {TECH_STACK.map((tech) => (
                <div
                  key={tech.id}
                  className="bg-white rounded-2xl p-4 sm:p-5 border border-[#E4ECE7] shadow-xs hover:shadow-sm transition-shadow flex items-center gap-3.5"
                >
                  {renderTechIcon(tech.type)}
                  <div>
                    <h3 className="font-serif-title text-sm font-bold text-[#113322]">
                      {tech.title}
                    </h3>
                    <p className="text-[11px] text-[#556E5F] leading-tight">
                      {tech.subtitle}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 8. Roadmap */}
        <section className="py-10 sm:py-14 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col sm:flex-row sm:items-end justify-between mb-8 sm:mb-10 gap-3">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  Roadmap
                </h2>
                <p className="mt-1.5 text-sm sm:text-base text-[#556E5F]">
                  We are continuously improving Amaal Tracker with new features and content.
                </p>
              </div>
              <a
                href="#screens"
                onClick={(e) => {
                  e.preventDefault();
                  scrollTo('screens');
                }}
                className="text-xs sm:text-sm font-semibold text-[#106A46] hover:text-[#0C4E33] inline-flex items-center gap-1 group cursor-pointer"
              >
                <span>View Full Roadmap</span>
                <ChevronRight className="w-4 h-4 transition-transform group-hover:translate-x-0.5" />
              </a>
            </div>

            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6 lg:gap-8">
              {ROADMAP_STAGES.map((col) => {
                const isCompleted = col.status === 'Completed';
                const isInProgress = col.status === 'In Progress';
                const isUpcoming = col.status === 'Upcoming';

                let barColor = 'bg-[#D1D5DB]';
                if (isCompleted) barColor = 'bg-[#106A46]';
                else if (isInProgress) barColor = 'bg-[#0E9F6E]';
                else if (isUpcoming) barColor = 'bg-[#E5A93C]';

                return (
                  <div key={col.status} className="flex flex-col">
                    {/* Top Connected Stage Line Indicator */}
                    <div className={`h-1 w-full rounded-full mb-3.5 ${barColor}`} />

                    {/* Stage Status Indicator */}
                    <div className="flex items-center gap-2 mb-3">
                      {isCompleted ? (
                        <div className="w-4 h-4 rounded-full bg-[#106A46] text-white flex items-center justify-center text-[10px]">
                          <Check className="w-2.5 h-2.5 stroke-[3]" />
                        </div>
                      ) : (
                        <span
                          className="w-2.5 h-2.5 rounded-full"
                          style={{ backgroundColor: col.dotColor }}
                        />
                      )}
                      <h3
                        className="text-xs font-bold"
                        style={{ color: col.dotColor }}
                      >
                        {col.status}
                      </h3>
                    </div>

                    {/* Unboxed Bullet List */}
                    <ul className="space-y-2 mt-1">
                      {col.items.map((item, idx) => (
                        <li key={idx} className="text-xs text-[#556E5F] flex items-start gap-2">
                          <span className="text-gray-400 select-none leading-relaxed">•</span>
                          <span className="leading-relaxed">{item}</span>
                        </li>
                      ))}
                    </ul>
                  </div>
                );
              })}
            </div>
          </div>
        </section>

        {/* 9. Bottom CTA Banner */}
        <section className="py-16 bg-[#FAF9F5]">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div
              className="relative rounded-[2.5rem] p-8 sm:p-12 overflow-hidden shadow-xl border border-emerald-900/40 bg-[#032317] flex flex-col md:flex-row items-center justify-between gap-8"
              style={{
                backgroundImage: `url(${heroBg})`,
                backgroundSize: 'cover',
                backgroundPosition: 'center',
              }}
            >
              <div className="relative z-10 max-w-2xl text-left">
                <h2 className="font-serif-title text-2xl sm:text-3xl font-bold text-white tracking-tight">
                  Help Us Take Amaal Tracker Further
                </h2>
                <p className="mt-2.5 text-sm sm:text-base text-emerald-100/85">
                  Your support can help us reach more Muslims, add new features, and create a lasting impact in communities around the world.
                </p>
              </div>

              <div className="relative z-10 flex-shrink-0">
                <button
                  onClick={() => navigate('/contributors#sponsor-form')}
                  className="inline-flex items-center gap-2 px-6 py-3.5 rounded-full text-sm font-bold text-[#142D21] bg-[#F2BD5B] hover:bg-[#F6CE74] shadow-lg transition-transform active:scale-95 cursor-pointer"
                >
                  <span>Become a Sponsor</span>
                  <ChevronRight className="w-4 h-4" />
                </button>
              </div>
            </div>
          </div>
        </section>
      </main>

      <Footer variant="detailed" />
    </div>
  );
}

export default ProjectPage;
