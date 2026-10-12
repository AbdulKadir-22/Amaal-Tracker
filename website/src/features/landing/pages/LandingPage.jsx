import { useNavigate } from 'react-router-dom';
import HeroSection from '../components/HeroSection';
import AboutSection from '../components/AboutSection';
import FeaturesGrid from '../components/FeaturesGrid';
import AppPreviewCarousel from '../components/AppPreviewCarousel';
import SupportBanner from '../components/SupportBanner';
import Footer from '../components/Footer';

export function LandingPage() {
  const navigate = useNavigate();

  const goToSponsorForm = () => {
    navigate('/contributors#sponsor-form');
  };

  const goToProject = () => {
    navigate('/project');
  };

  return (
    <div className="flex-1 flex flex-col">
      {/* Main Page Flow */}
      <main className="flex-1">
        {/* 1. Hero Section */}
        <HeroSection
          onExploreClick={goToProject}
          onSponsorClick={goToSponsorForm}
        />

        {/* 2. What is Amaal Tracker? */}
        <AboutSection />

        {/* 3. Explore the App Feature Cards */}
        <FeaturesGrid />

        {/* 4. App Preview Interactive Carousel */}
        <AppPreviewCarousel />

        {/* 5. Support & Partnership Banner */}
        <SupportBanner
          onPartnerClick={goToSponsorForm}
          onExploreClick={goToProject}
        />
      </main>

      {/* Authoritative Single-Row Home Footer */}
      <Footer />
    </div>
  );
}

export default LandingPage;
