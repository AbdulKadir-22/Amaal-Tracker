import { useState, useEffect } from 'react';
import { Link, useLocation, useNavigate } from 'react-router-dom';
import { FaHandshake } from 'react-icons/fa6';
import { Menu, X } from 'lucide-react';
import Logo from './Logo';

export function Navbar({ onSponsorClick }) {
  const [isScrolled, setIsScrolled] = useState(false);
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const location = useLocation();
  const navigate = useNavigate();

  useEffect(() => {
    const handleScroll = () => {
      setIsScrolled(window.scrollY > 20);
    };
    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const handleSponsorClick = () => {
    setMobileMenuOpen(false);
    if (location.pathname === '/contributors') {
      const elem = document.getElementById('sponsor-form');
      if (elem) {
        const headerOffset = 90;
        const elementPosition = elem.getBoundingClientRect().top;
        const offsetPosition = elementPosition + window.pageYOffset - headerOffset;
        window.scrollTo({ top: offsetPosition, behavior: 'smooth' });
        return;
      }
    }
    navigate('/contributors#sponsor-form');
    if (onSponsorClick) onSponsorClick();
  };

  const isActive = (path) => {
    if (path === '/') return location.pathname === '/';
    return location.pathname.startsWith(path);
  };

  const navLinks = [
    { label: 'Home', path: '/' },
    { label: 'Project', path: '/project' },
    { label: 'UI Screens', path: '/screens' },
    {
      label: location.pathname === '/' ? 'Contributors & Sponsorship' : 'Contributors',
      path: '/contributors',
    },
  ];

  const isLightPage = ['/privacy', '/terms'].includes(location.pathname);

  return (
    <header
      className={`fixed top-0 left-0 right-0 z-50 transition-all duration-300 ${
        isScrolled
          ? isLightPage
            ? 'bg-[#FAF9F5]/95 backdrop-blur-md py-3.5 shadow-md border-b border-[#E3ECE6]'
            : 'bg-[#021F14]/95 backdrop-blur-md py-3.5 shadow-lg shadow-black/30 border-b border-emerald-900/40'
          : isLightPage
            ? 'bg-[#FAF9F5]/80 backdrop-blur-sm py-5 sm:py-6 border-b border-[#EAEFEA]'
            : 'bg-transparent py-5 sm:py-6'
      }`}
    >
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
        <div className="flex items-center justify-between">
          {/* Brand Logo with exact circular gold medallion and wordmark */}
          <Link
            to="/"
            className="focus:outline-none focus-visible:ring-2 focus-visible:ring-[#E5A93C] rounded-lg"
            aria-label="Amaal Tracker Home"
          >
            <Logo variant={isLightPage ? 'dark' : 'light'} />
          </Link>

          {/* Desktop Navigation Links */}
          <nav className="hidden md:flex items-center gap-8 lg:gap-10">
            {navLinks.map((link) => {
              const active = isActive(link.path);
              return (
                <Link
                  key={link.path}
                  to={link.path}
                  className={`relative text-sm lg:text-[15px] font-medium transition-colors duration-200 cursor-pointer ${
                    active
                      ? isLightPage
                        ? 'text-[#062D1D] font-bold'
                        : 'text-white font-semibold'
                      : isLightPage
                        ? 'text-[#2D4A3E] hover:text-[#062D1D]'
                        : 'text-emerald-100/75 hover:text-white'
                  }`}
                >
                  {link.label}
                  {active && (
                    <span className="absolute -bottom-1.5 left-0 right-0 h-0.5 bg-gradient-to-r from-transparent via-[#E5A93C] to-transparent rounded-full shadow-[0_0_8px_rgba(229,169,60,0.6)]" />
                  )}
                </Link>
              );
            })}
          </nav>

          {/* Sponsor Us Button (Desktop) */}
          <div className="hidden md:flex items-center">
            <button
              onClick={handleSponsorClick}
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-full text-sm font-semibold bg-[#F2BD5B] hover:bg-[#F6CE74] text-[#152B20] shadow-[0_4px_16px_rgba(242,189,91,0.28)] hover:shadow-[0_6px_22px_rgba(242,189,91,0.45)] transition-all duration-200 active:scale-95 cursor-pointer"
            >
              <FaHandshake className="w-4 h-4 text-[#152B20]" />
              <span>Sponsor Us</span>
            </button>
          </div>

          {/* Mobile Hamburger Toggle */}
          <div className="flex md:hidden items-center">
            <button
              onClick={() => setMobileMenuOpen(!mobileMenuOpen)}
              className={`p-2 rounded-lg transition-colors cursor-pointer ${
                isLightPage
                  ? 'text-[#062D1D] hover:bg-[#E8EFEA]'
                  : 'text-emerald-100 hover:text-white hover:bg-emerald-800/40'
              }`}
              aria-label={mobileMenuOpen ? 'Close menu' : 'Open menu'}
            >
              {mobileMenuOpen ? <X className="w-6 h-6" /> : <Menu className="w-6 h-6" />}
            </button>
          </div>
        </div>
      </div>

      {/* Mobile Drawer Menu */}
      {mobileMenuOpen && (
        <div className="md:hidden bg-[#021F14]/98 backdrop-blur-xl border-b border-emerald-900/50 px-4 pt-4 pb-6 shadow-2xl transition-all">
          <nav className="flex flex-col gap-2.5">
            {navLinks.map((link) => {
              const active = isActive(link.path);
              return (
                <Link
                  key={link.path}
                  to={link.path}
                  onClick={() => setMobileMenuOpen(false)}
                  className={`px-3.5 py-2.5 rounded-xl text-base font-medium transition-colors ${
                    active
                      ? 'bg-emerald-900/60 text-white'
                      : 'text-emerald-100/80 hover:bg-emerald-900/40 hover:text-white'
                  }`}
                >
                  {link.label}
                </Link>
              );
            })}
            <div className="pt-2">
              <button
                onClick={handleSponsorClick}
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
