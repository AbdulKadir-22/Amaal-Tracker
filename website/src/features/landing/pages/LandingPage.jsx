import React from 'react';
import Navbar from '../components/Navbar';
import HeroSection from '../components/HeroSection';
import AboutSection from '../components/AboutSection';
import FeaturesGrid from '../components/FeaturesGrid';
import AppPreviewCarousel from '../components/AppPreviewCarousel';
import SupportBanner from '../components/SupportBanner';
import Footer from '../components/Footer';

export function LandingPage() {
  const scrollToSection = (id) => {
    const elem = document.getElementById(id);
    if (elem) {
      elem.scrollIntoView({ behavior: 'smooth' });
    }
  };

  return (
    <div className="min-h-screen flex flex-col bg-[#FAF9F5] text-[#1E2923]">
      {/* Top Navigation */}
      <Navbar
        onSponsorClick={() => scrollToSection('sponsorship')}
      />

      {/* Main Page Flow */}
      <main className="flex-1">
        {/* 1. Hero Section */}
        <HeroSection
          onExploreClick={() => scrollToSection('project')}
          onSponsorClick={() => scrollToSection('sponsorship')}
        />

        {/* 2. What is Amaal Tracker? */}
        <AboutSection />

        {/* 3. Explore the App Feature Cards */}
        <FeaturesGrid />

        {/* 4. App Preview Interactive Carousel */}
        <AppPreviewCarousel />

        {/* 5. Support & Partnership Banner */}
        <SupportBanner
          onPartnerClick={() => scrollToSection('sponsorship')}
          onExploreClick={() => scrollToSection('project')}
        />
      </main>

      {/* Footer */}
      <Footer />
    </div>
  );
}

export default LandingPage;
