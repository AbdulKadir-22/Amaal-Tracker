import React from 'react';
import { Mail } from 'lucide-react';
import { FaGithub, FaLinkedinIn, FaXTwitter } from 'react-icons/fa6';
import Logo from './Logo';
import { NAV_LINKS, SOCIAL_LINKS } from '../data/landingData';

export function Footer() {
  const handleNavClick = (e, href) => {
    e.preventDefault();
    const id = href.replace('#', '');
    const elem = document.getElementById(id);
    if (elem) elem.scrollIntoView({ behavior: 'smooth' });
    else window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  const getSocialIcon = (iconName) => {
    switch (iconName) {
      case 'github':
        return <FaGithub className="w-4 h-4" />;
      case 'linkedin':
        return <FaLinkedinIn className="w-4 h-4" />;
      case 'x':
        return <FaXTwitter className="w-4 h-4" />;
      default:
        return null;
    }
  };

  return (
    <footer className="bg-[#021F14] text-white pt-12 pb-10 border-t border-emerald-950">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col md:flex-row items-center justify-between gap-8 py-4">
          {/* Left: Brand Logo */}
          <div className="flex-shrink-0">
            <a href="#home" onClick={(e) => handleNavClick(e, '#home')} aria-label="Amaal Tracker">
              <Logo variant="light" />
            </a>
          </div>

          {/* Center: Nav Links with Dividers */}
          <nav className="flex flex-wrap items-center justify-center gap-4 text-xs sm:text-sm font-medium text-emerald-200/80">
            {NAV_LINKS.map((link, idx) => (
              <React.Fragment key={link.label}>
                <a
                  href={link.href}
                  onClick={(e) => handleNavClick(e, link.href)}
                  className="hover:text-white transition-colors cursor-pointer"
                >
                  {link.label}
                </a>
                {idx < NAV_LINKS.length - 1 && (
                  <span className="text-emerald-700 select-none">|</span>
                )}
              </React.Fragment>
            ))}
          </nav>

          {/* Right: Contact Email & Social Icons */}
          <div className="flex flex-wrap items-center gap-5 sm:gap-6">
            {/* Email link */}
            <a
              href="mailto:contact@amaaltracker.app"
              className="inline-flex items-center gap-2 text-xs sm:text-sm text-emerald-200/85 hover:text-white transition-colors group"
            >
              <Mail className="w-4 h-4 text-emerald-400 group-hover:text-[#E5A93C] transition-colors" />
              <span>contact@amaaltracker.app</span>
            </a>

            {/* Social Icons */}
            <div className="flex items-center gap-2.5">
              {SOCIAL_LINKS.map((social) => (
                <a
                  key={social.label}
                  href={social.href}
                  target="_blank"
                  rel="noopener noreferrer"
                  aria-label={social.label}
                  className="w-8 h-8 rounded-full bg-emerald-900/60 hover:bg-[#106A46] text-emerald-100 hover:text-white flex items-center justify-center transition-all duration-200 cursor-pointer hover:scale-110 active:scale-95"
                >
                  {getSocialIcon(social.icon)}
                </a>
              ))}
            </div>
          </div>
        </div>

        {/* Bottom subtle copyright */}
        <div className="mt-8 pt-6 border-t border-emerald-900/40 flex flex-col sm:flex-row items-center justify-between text-[11px] text-emerald-300/50 gap-2">
          <p>© {new Date().getFullYear()} Amaal Tracker. Built for the Muslim Ummah.</p>
          <p>Track · Reflect · Grow</p>
        </div>
      </div>
    </footer>
  );
}

export default Footer;
