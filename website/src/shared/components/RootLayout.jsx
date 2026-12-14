import { useEffect, Suspense } from 'react';
import { useLocation, Outlet } from 'react-router-dom';
import Navbar from '../../features/landing/components/Navbar';
import SEOHead from './SEOHead';

export function RootLayout() {
  const { pathname, hash } = useLocation();

  useEffect(() => {
    if (hash) {
      const id = hash.replace('#', '');
      const el = document.getElementById(id);
      if (el) {
        const timer = setTimeout(() => {
          const headerOffset = 90;
          const elementPosition = el.getBoundingClientRect().top;
          const offsetPosition = elementPosition + window.pageYOffset - headerOffset;
          window.scrollTo({ top: offsetPosition, behavior: 'smooth' });
        }, 120);
        return () => clearTimeout(timer);
      }
    } else {
      window.scrollTo(0, 0);
    }
  }, [pathname, hash]);

  const isLightPage = ['/privacy', '/terms', '/delete-account'].includes(pathname);

  return (
    <div className={`min-h-screen flex flex-col ${isLightPage ? 'bg-[#FAF9F5] text-[#133324]' : 'bg-[#022316] text-[#1E2923]'}`}>
      <SEOHead />
      <Navbar />
      <div key={pathname} className={`flex-1 flex flex-col page-transition-enter ${isLightPage ? 'bg-[#FAF9F5]' : 'bg-[#022316]'}`}>
        <Suspense fallback={<div className="min-h-[50vh] flex items-center justify-center text-emerald-300 text-sm">Loading...</div>}>
          <Outlet />
        </Suspense>
      </div>
    </div>
  );
}

export default RootLayout;
