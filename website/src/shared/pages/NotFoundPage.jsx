import { Link } from 'react-router-dom';
import { Compass, Home, BookOpen, Users } from 'lucide-react';
import Footer from '../../features/landing/components/Footer';

export function NotFoundPage() {
  return (
    <div className="flex-1 flex flex-col min-h-[calc(100vh-90px)] justify-between bg-[#022316] text-white">
      <main className="flex-1 flex items-center justify-center px-4 sm:px-6 lg:px-8 py-20 sm:py-28">
        <div className="max-w-xl w-full text-center">
          {/* Decorative Icon */}
          <div className="mx-auto w-16 h-16 sm:w-20 sm:h-20 rounded-full bg-emerald-900/40 border border-[#E5A93C]/40 flex items-center justify-center text-[#E5A93C] mb-6 shadow-lg shadow-black/40">
            <Compass className="w-8 h-8 sm:w-10 sm:h-10 animate-pulse text-[#E5A93C]" />
          </div>

          {/* 404 Heading */}
          <span className="text-xs sm:text-sm font-bold tracking-[0.25em] text-[#E5A93C] uppercase">
            Error 404 • Page Not Found
          </span>
          <h1 className="mt-2 font-serif-title text-3xl sm:text-4xl md:text-5xl font-bold text-white tracking-tight leading-tight">
            Lost Your Way?
          </h1>

          <p className="mt-4 text-sm sm:text-base text-emerald-100/80 leading-relaxed max-w-md mx-auto">
            The page you are looking for doesn't exist or may have been moved. Let's guide you back to continuing your spiritual journey.
          </p>

          {/* Useful Navigation Links */}
          <div className="mt-8 flex flex-wrap items-center justify-center gap-3.5 sm:gap-4">
            <Link
              to="/"
              className="inline-flex items-center gap-2 px-6 py-3 rounded-full text-sm font-semibold text-white bg-[#0F5A3B] hover:bg-[#146E49] border border-emerald-500/40 shadow-md transition-all duration-200 active:scale-95"
            >
              <Home className="w-4 h-4 text-[#F2BD5B]" />
              <span>Return Home</span>
            </Link>

            <Link
              to="/project"
              className="inline-flex items-center gap-2 px-6 py-3 rounded-full text-sm font-semibold text-white bg-[#072F1F]/90 hover:bg-[#0B3D2A] border border-emerald-600/40 shadow-sm transition-all duration-200 active:scale-95"
            >
              <BookOpen className="w-4 h-4 text-emerald-300" />
              <span>Explore Project</span>
            </Link>

            <Link
              to="/contributors"
              className="inline-flex items-center gap-2 px-6 py-3 rounded-full text-sm font-semibold text-emerald-200 hover:text-white bg-black/20 hover:bg-black/30 border border-emerald-800/40 transition-all duration-200 active:scale-95"
            >
              <Users className="w-4 h-4 text-[#E5A93C]" />
              <span>Contributors</span>
            </Link>
          </div>
        </div>
      </main>

      <Footer />
    </div>
  );
}

export default NotFoundPage;
