import React, { useState, useEffect } from 'react';
import { FaHandshake } from 'react-icons/fa6';
import { Menu, X } from 'lucide-react';
import Logo from './Logo';
import { NAV_LINKS } from '../data/landingData';

export function Navbar({ onSponsorClick }) {
  const [isScrolled, setIsScrolled] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [activeTab, setActiveTab] = useState('Home');

  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);
    };
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const handleLinkClick = (e, label, href) => {
    e.preventDefault();
    setActiveTab(label);
    setMobileMenuOpen(false);

    if (label === 'Contributors & Sponsorship') {
      const elem = document.getElementById('sponsorship');
      if (elem) elem.scrollIntoView({ behavior: 'smooth' });
      else if (onSponsorClick) onSponsorClick();
      return;
    }

    if (label === 'Project') {
      const elem = document.getElementById('project');
      if (elem) elem.scrollIntoView({ behavior: 'smooth' });
      return;
    }

    const homeElem = document.getElementById('home');
    if (homeElem) homeElem.scrollIntoView({ behavior: 'smooth' });
    else window.scrollTo({ top: 0, behavior: 'smooth' });
  };

  return (
    <header
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-300 ${
        isScrolled
          ? 'bg-[#032317]/90 backdrop-blur-md py-3.5 shadow-lg shadow-black/20 border-b border-emerald-900/30'
          : 'bg-transparent py-5 sm:py-6'
      }`}
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between">
          {/* Logo */}
          <a
            href="#home"
            onClick={(e) => handleLinkClick(e, 'Home', '#home')}
            className="focus:outline-none focus-visible:ring-2 focus-visible:ring-[#E5A93C] rounded-lg"
            aria-label="Amaal Tracker Home"
          >
            <Logo variant="light" />
          </a>

          {/* Desktop Navigation Links */}
          <nav className="hidden md:flex items-center gap-8 lg:gap-10">
            {NAV_LINKS.map((link) => {
              const isActive = activeTab === link.label;
              return (
                <a
                  key={link.label}
                  href={link.href}
                  onClick={(e) => handleLinkClick(e, link.label, link.href)}
                  className={`relative text-sm lg:text-[15px] font-medium transition-colors duration-200 cursor-pointer ${
                    isActive
                      ? 'text-white'
                      : 'text-emerald-100/75 hover:text-white'
                  }`}
                >
                  {link.label}
                  {isActive && (
                    <span className="absolute -bottom-1.5 left-0 right-0 h-0.5 bg-gradient-to-r from-transparent via-[#E5A93C] to-transparent rounded-full" />
                  )}
                </a>
              );
            })}
          </nav>

          {/* Sponsor Button (Desktop) */}
          <div className="hidden md:flex items-center">
            <button
              onClick={() => {
                const elem = document.getElementById('sponsorship');
                if (elem) elem.scrollIntoView({ behavior: 'smooth' });
                else if (onSponsorClick) onSponsorClick();
              }}
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-full text-sm font-semibold bg-[#F2BD5B] hover:bg-[#F6CE74] text-[#152B20] shadow-[0_4px_16px_rgba(242,189,91,0.25)] hover:shadow-[0_6px_22px_rgba(242,189,91,0.4)] transition-all duration-200 active:scale-95 cursor-pointer"
            >
              <FaHandshake className="w-4 h-4 text-[#152B20]" />
              <span>Sponsor Us</span>
            </button>
          </div>

          {/* Mobile Hamburger Toggle */}
          <div className="flex md:hidden items-center">
            <button
              onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
              className="p-2 rounded-lg text-emerald-100 hover:text-white hover:bg-emerald-800/40 transition-colors cursor-pointer"
              aria-label={mobileMenuOpen ? 'Close menu' : 'Open menu'}
            >
              {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
            </button>
          </div>
        </div>
      </div>

      {/* Mobile Drawer Menu */}
      {mobileMenuOpen && (
        <div className="md:hidden bg-[#032317]/98 backdrop-blur-xl border-b border-emerald-900/50 px-4 pt-4 pb-6 shadow-2xl transition-all">
          <nav className="flex flex-col gap-3">
            {NAV_LINKS.map((link) => (
              <a
                key={link.label}
                href={link.href}
                onClick={(e) => handleLinkClick(e, link.label, link.href)}
                className={`px-3 py-2.5 rounded-xl text-base font-medium transition-colors ${
                  activeTab === link.label
                    ? 'bg-emerald-900/60 text-white'
                    : 'text-emerald-100/80 hover:bg-emerald-900/40 hover:text-white'
                }`}
              >
                {link.label}
              </a>
            ))}
            <div className="pt-2">
              <button
                onClick={() => {
                  setMobileMenuOpen(false);
                  const elem = document.getElementById('sponsorship');
                  if (elem) elem.scrollIntoView({ behavior: 'smooth' });
                  else if (onSponsorClick) onSponsorClick();
                }}
                className="w-full flex items-center justify-center gap-2 px-5 py-3 rounded-full text-sm font-semibold bg-[#F2BD5B] text-[#152B20] shadow-md active:scale-95 cursor-pointer"
              >
                <FaHandshake className="w-4 h-4" />
                <span>Sponsor Us</span>
              </button>
            </div>
          </nav>
        </div>
      )}
    </header>
  );
}

export default Navbar;
