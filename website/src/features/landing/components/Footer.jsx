import { Link, useLocation } from 'react-router-dom';
import { Mail } from 'lucide-react';
import { FaGithub, FaLinkedinIn, FaXTwitter, FaInstagram, FaYoutube } from 'react-icons/fa6';
import Logo from './Logo';

export function Footer({ variant }) {
  const location = useLocation();
  const isDetailed =
    variant
      ? variant === 'detailed'
      : ['/', '/project', '/contributors', '/sponsorship', '/privacy', '/terms', '/delete-account'].includes(location.pathname);

  // Detailed Footer (shared across Landing, Project, Contributors, Privacy, and Terms)
  if (isDetailed) {
    return (
      <footer className="bg-[#021810] text-white pt-16 pb-10 border-t border-emerald-950/80">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
          <div className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-10 lg:gap-8 pb-12 border-b border-emerald-900/50">
            {/* Left Column: Brand & Bio */}
            <div className="lg:col-span-4">
              <Link to="/" aria-label="Amaal Tracker">
                <Logo variant="light" />
              </Link>
              <p className="mt-4 text-xs sm:text-[13px] text-emerald-200/75 leading-relaxed max-w-sm">
                A Muslim's companion for building a more consistent and meaningful life through worship, reflection, and good habits.
              </p>

              {/* Social links */}
              <div className="mt-5 flex items-center gap-2.5">
                <a
                  href="https://x.com"
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label="X"
                  className="w-8 h-8 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
                >
                  <FaXTwitter className="w-3.5 h-3.5" />
                </a>
                <a
                  href="https://instagram.com"
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label="Instagram"
                  className="w-8 h-8 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
                >
                  <FaInstagram className="w-3.5 h-3.5" />
                </a>
                <a
                  href="https://youtube.com"
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label="YouTube"
                  className="w-8 h-8 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
                >
                  <FaYoutube className="w-3.5 h-3.5" />
                </a>
                <a
                  href="mailto:contact@amaaltracker.app"
                  aria-label="Email"
                  className="w-8 h-8 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
                >
                  <Mail className="w-3.5 h-3.5" />
                </a>
              </div>
            </div>

            {/* Middle Col 1: Quick Links */}
            <div className="lg:col-span-2 sm:col-span-1">
              <h4 className="text-xs font-bold text-white tracking-wider uppercase mb-3.5">
                Quick Links
              </h4>
              <ul className="space-y-2 text-xs text-emerald-200/75">
                <li>
                  <Link to="/" className="hover:text-white transition-colors">Home</Link>
                </li>
                <li>
                  <Link to="/project" className="hover:text-white transition-colors">Project</Link>
                </li>
                <li>
                  <Link to="/screens" className="hover:text-white transition-colors">UI Screens</Link>
                </li>
                <li>
                  <Link to="/contributors" className="text-[#E5A93C] font-semibold hover:text-[#F6CE74] transition-colors">Contributors</Link>
                </li>
                <li>
                  <Link to="/contributors#sponsor-form" className="hover:text-white transition-colors">Sponsor Us</Link>
                </li>
              </ul>
            </div>

            {/* Middle Col 2: Legal */}
            <div className="lg:col-span-2 sm:col-span-1">
              <h4 className="text-xs font-bold text-white tracking-wider uppercase mb-3.5">
                Legal
              </h4>
              <ul className="space-y-2 text-xs text-emerald-200/75">
                <li>
                  <Link to="/privacy" className="hover:text-white transition-colors">Privacy Policy</Link>
                </li>
                <li>
                  <Link to="/privacy#terms" className="hover:text-white transition-colors">Terms of Service</Link>
                </li>
                <li>
                  <Link to="/delete-account" className="hover:text-white transition-colors">
                    Delete Account
                  </Link>
                </li>
              </ul>
            </div>

            {/* Right Column: Islamic Arch Callout Card */}
            <div className="lg:col-span-4 flex justify-start lg:justify-end items-center">
              <div className="relative w-full max-w-[280px] rounded-3xl p-6 bg-gradient-to-b from-[#063020] to-[#032015] border border-[#E5A93C]/40 text-center shadow-xl overflow-hidden">
                <div className="absolute inset-1 rounded-[1.4rem] border border-[#E5A93C]/20 pointer-events-none" />
                <div className="relative z-10 flex flex-col items-center">
                  <div className="w-8 h-8 rounded-full bg-[#E5A93C]/15 border border-[#E5A93C]/40 flex items-center justify-center mb-2.5">
                    <span className="text-[#E5A93C] text-sm">🏮</span>
                  </div>
                  <h5 className="font-serif-title text-base font-bold text-white tracking-tight">
                    Small Steps
                  </h5>
                  <h6 className="font-serif-title text-base font-bold text-[#E5A93C] tracking-tight">
                    Big Changes
                  </h6>
                  <p className="mt-1 text-[11px] text-emerald-200/70 font-arabic italic">
                    In Sha Allah
                  </p>
                </div>
              </div>
            </div>
          </div>

          {/* Bottom Copyright Bar */}
          <div className="mt-8 flex flex-col sm:flex-row items-center justify-between text-xs text-emerald-300/55 gap-3">
            <p>© 2026 Amaal Tracker. All rights reserved.</p>
            <p className="flex items-center gap-1.5">
              <span>Built with</span>
              <span className="text-red-400">❤️</span>
              <span>for a better Ummah.</span>
            </p>
          </div>
        </div>
      </footer>
    );
  }

  // Authoritative Home Footer (Single streamlined bar matching Screenshot 1)
  return (
    <footer className="bg-[#021810] text-white py-6 sm:py-7 border-t border-emerald-950">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col md:flex-row items-center justify-between gap-5 md:gap-8">
          {/* Left: Brand Logo */}
          <div className="flex-shrink-0">
            <Link to="/" aria-label="Amaal Tracker">
              <Logo variant="light" />
            </Link>
          </div>

          {/* Right/Center cluster: Nav Links | Email | Socials */}
          <div className="flex flex-wrap items-center justify-center gap-4 sm:gap-6 text-xs sm:text-[13px] font-medium text-emerald-100/80">
            <nav className="flex items-center gap-3 sm:gap-4">
              <Link to="/" className="hover:text-white transition-colors cursor-pointer">
                Home
              </Link>
              <span className="text-emerald-700/80 select-none">|</span>
              <Link to="/project" className="hover:text-white transition-colors cursor-pointer">
                Project
              </Link>
              <span className="text-emerald-700/80 select-none">|</span>
              <Link to="/delete-account" className="hover:text-white transition-colors cursor-pointer">
                Delete Account
              </Link>
              <span className="text-emerald-700/80 select-none">|</span>
              <Link to="/contributors" className="hover:text-white transition-colors cursor-pointer">
                Contributors & Sponsorship
              </Link>
              <span className="text-emerald-700/80 select-none">|</span>
              <Link to="/privacy" className="hover:text-white transition-colors cursor-pointer">
                Privacy
              </Link>
            </nav>

            <span className="hidden sm:inline-block text-emerald-700/80 select-none">|</span>

            {/* Email link */}
            <a
              href="mailto:contact@amaaltracker.app"
              className="inline-flex items-center gap-2 text-xs sm:text-[13px] text-emerald-100/85 hover:text-white transition-colors group"
            >
              <Mail className="w-3.5 h-3.5 text-emerald-400 group-hover:text-[#E5A93C] transition-colors" />
              <span>contact@amaaltracker.app</span>
            </a>

            {/* Social Icons */}
            <div className="flex items-center gap-2 ml-1">
              <a
                href="https://github.com/AbdulKadir-22/Amaal-Tracker"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="GitHub"
                className="w-7 h-7 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
              >
                <FaGithub className="w-3.5 h-3.5" />
              </a>
              <a
                href="https://linkedin.com"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="LinkedIn"
                className="w-7 h-7 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
              >
                <FaLinkedinIn className="w-3.5 h-3.5" />
              </a>
              <a
                href="https://x.com"
                target="_blank"
                rel="noopener noreferrer"
                aria-label="X"
                className="w-7 h-7 rounded-full bg-emerald-900/50 hover:bg-[#106A46] text-emerald-200 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer"
              >
                <FaXTwitter className="w-3.5 h-3.5" />
              </a>
            </div>
          </div>
        </div>
      </div>
    </footer>
  );
}

export default Footer;
