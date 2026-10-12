import { useState, useEffect } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  LegalHero,
  LegalSummaryCards,
  LegalTableOfContents,
  LegalSectionCard,
  LegalTabSwitcher,
} from '../components/LegalComponents';
import { TERMS_CONDITIONS_DATA } from '../data/legalData';
import Footer from '../../landing/components/Footer';

export function TermsConditionsPage() {
  const navigate = useNavigate();
  const [activeSection, setActiveSection] = useState(TERMS_CONDITIONS_DATA.sections[0]?.id || '');

  useEffect(() => {
    const handleScroll = () => {
      const scrollPosition = window.scrollY + 200;
      for (const section of TERMS_CONDITIONS_DATA.sections) {
        const el = document.getElementById(section.id);
        if (el) {
          const top = el.offsetTop;
          const height = el.offsetHeight;
          if (scrollPosition >= top && scrollPosition < top + height) {
            setActiveSection(section.id);
            break;
          }
        }
      }
    };

    window.addEventListener('scroll', handleScroll, { passive: true });
    return () => window.removeEventListener('scroll', handleScroll);
  }, []);

  const handleSelectSection = (id) => {
    setActiveSection(id);
    const el = document.getElementById(id);
    if (el) {
      const yOffset = -110;
      const y = el.getBoundingClientRect().top + window.pageYOffset + yOffset;
      window.scrollTo({ top: y, behavior: 'smooth' });
    }
  };

  const handleTabSwitch = (tab) => {
    if (tab === 'privacy') {
      navigate('/privacy');
    }
  };

  return (
    <div className="flex-1 flex flex-col bg-[#FAF9F5] text-[#1A382B] min-h-screen">
      {/* 1. Hero Header */}
      <LegalHero
        badge="Mutual Covenant & Community Principles"
        title="Terms &"
        highlight="Conditions"
        description="Our mutual agreement ensuring integrity, respectful collaboration, and transparent guidance as we serve the Ummah."
        lastUpdated={TERMS_CONDITIONS_DATA.lastUpdated}
        effectiveDate={TERMS_CONDITIONS_DATA.effectiveDate}
      />

      {/* 2. Key Pillars & Tab Switcher */}
      <LegalSummaryCards items={TERMS_CONDITIONS_DATA.summary} />

      <LegalTabSwitcher activeTab="terms" onSwitch={handleTabSwitch} />

      {/* 3. Main Body with Sticky Sidebar TOC & Reading Content */}
      <main className="max-w-6xl mx-auto px-4 sm:px-6 lg:px-8 pb-24 w-full">
        <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-start">
          {/* Left Table of Contents */}
          <aside className="hidden lg:block lg:col-span-4 xl:col-span-4">
            <LegalTableOfContents
              sections={TERMS_CONDITIONS_DATA.sections}
              activeSection={activeSection}
              onSelectSection={handleSelectSection}
            />
          </aside>

          {/* Right Detailed Sections */}
          <div className="lg:col-span-8 xl:col-span-8 space-y-6">
            {TERMS_CONDITIONS_DATA.sections.map((section) => (
              <LegalSectionCard key={section.id} section={section} />
            ))}
          </div>
        </div>
      </main>

      {/* Detailed Footer - matches Project and Contributors pages */}
      <Footer variant="detailed" />
    </div>
  );
}

export default TermsConditionsPage;
