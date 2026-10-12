import { useState, useEffect } from 'react';
import { useLocation } from 'react-router-dom';
import {
  ChevronRight,
  Mail,
  Handshake,
  Heart,
  TrendingUp,
  Sprout,
  Star,
  ArrowLeftRight,
  Send,
  FileText,
  Download,
  CheckCircle2,
  AlertCircle,
  Loader2,
  BookOpen,
  Globe,
  Users,
} from 'lucide-react';
import { sendSponsorshipInquiry } from '../services/sponsorshipService';
import {
  FaGithub,
  FaLinkedinIn,
  FaFigma,
  FaHandHoldingDollar,
  FaGear,
  FaHandshake,
  FaBullhorn,
} from 'react-icons/fa6';
import Footer from '../../landing/components/Footer';
import heroBg from '../../../assets/background/hero.webp';
import sponsorshipBg from '../../../assets/background/sponsorship-hero-bg.webp';
import {
  contributors,
  CONTRIBUTOR_FILTERS,
  SPONSORSHIP_OPPORTUNITIES,
  WHY_SPONSOR_REASONS,
  SPONSORSHIP_TYPES,
} from '../data/contributorsData';

export function ContributorsPage() {
  const [activeFilter, setActiveFilter] = useState('All');
  const location = useLocation();

  // Form State
  const [formData, setFormData] = useState({
    name: '',
    organization: '',
    email: '',
    sponsorshipType: '',
    message: '',
  });
  const [errors, setErrors] = useState({});
  const [isSubmitting, setIsSubmitting] = useState(false);
  const [submitError, setSubmitError] = useState(null);
  const [isSubmitted, setIsSubmitted] = useState(false);

  const filteredContributors =
    activeFilter === 'All'
      ? contributors
      : contributors.filter(
          (c) => c.category.toLowerCase() === activeFilter.toLowerCase()
        );

  const scrollToForm = () => {
    const el = document.getElementById('sponsor-form');
    if (el) {
      const headerOffset = 90;
      const elementPosition = el.getBoundingClientRect().top;
      const offsetPosition = elementPosition + window.pageYOffset - headerOffset;
      window.scrollTo({ top: offsetPosition, behavior: 'smooth' });
    }
  };

  useEffect(() => {
    if (location.hash === '#sponsor-form') {
      const timer = setTimeout(() => {
        scrollToForm();
      }, 150);
      return () => clearTimeout(timer);
    }
  }, [location]);

  const handleInputChange = (e) => {
    const { name, value } = e.target;
    if (name === 'message' && value.length > 500) return;
    setFormData((prev) => ({ ...prev, [name]: value }));
    if (errors[name]) {
      setErrors((prev) => ({ ...prev, [name]: '' }));
    }
    if (submitError) {
      setSubmitError(null);
    }
  };

  const validateForm = () => {
    const newErrors = {};
    if (!formData.name.trim()) newErrors.name = 'Your name is required';
    if (!formData.email.trim()) {
      newErrors.email = 'Email address is required';
    } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email)) {
      newErrors.email = 'Please enter a valid email address';
    }
    if (!formData.sponsorshipType) {
      newErrors.sponsorshipType = 'Please select a sponsorship type';
    }
    if (!formData.message.trim()) {
      newErrors.message = 'Please enter your message';
    }
    setErrors(newErrors);
    return Object.keys(newErrors).length === 0;
  };

  const handleSubmit = async (e) => {
    e.preventDefault();
    if (!validateForm()) return;
    setIsSubmitting(true);
    setSubmitError(null);

    try {
      await sendSponsorshipInquiry(formData);
      setIsSubmitted(true);
    } catch (err) {
      console.error('Failed to submit sponsorship inquiry:', err);
      setSubmitError(
        err.message || 'Something went wrong while sending your inquiry. Please try again.'
      );
    } finally {
      setIsSubmitting(false);
    }
  };

  const renderSocialIcon = (type) => {
    switch (type) {
      case 'linkedin':
        return <FaLinkedinIn className="w-3.5 h-3.5 text-[#0077B5]" />;
      case 'github':
        return <FaGithub className="w-3.5 h-3.5 text-[#24292E]" />;
      case 'figma':
        return <FaFigma className="w-3.5 h-3.5 text-[#F24E1E]" />;
      case 'globe':
        return <Globe className="w-3.5 h-3.5 text-emerald-700" />;
      case 'book':
        return <BookOpen className="w-3.5 h-3.5 text-[#106A46]" />;
      case 'users':
        return <Users className="w-3.5 h-3.5 text-emerald-700" />;
      case 'star':
        return <Star className="w-3.5 h-3.5 text-[#E5A93C] fill-[#E5A93C]" />;
      default:
        return <Globe className="w-3.5 h-3.5 text-emerald-700" />;
    }
  };

  const renderOppIcon = (icon) => {
    switch (icon) {
      case 'coins':
        return <FaHandHoldingDollar className="w-6 h-6 text-[#106A46]" />;
      case 'settings':
        return <FaGear className="w-6 h-6 text-[#106A46]" />;
      case 'handshake':
        return <FaHandshake className="w-6 h-6 text-[#106A46]" />;
      case 'megaphone':
        return <FaBullhorn className="w-6 h-6 text-[#106A46]" />;
      default:
        return <FaHandHoldingDollar className="w-6 h-6 text-[#106A46]" />;
    }
  };

  const renderWhyIcon = (icon) => {
    switch (icon) {
      case 'users':
        return <Users className="w-5 h-5 text-[#106A46]" />;
      case 'chart':
        return <TrendingUp className="w-5 h-5 text-[#106A46]" />;
      case 'heart':
        return <Heart className="w-5 h-5 text-[#106A46] fill-[#106A46]" />;
      case 'sprout':
        return <Sprout className="w-5 h-5 text-[#106A46]" />;
      case 'star':
        return <Star className="w-5 h-5 text-[#106A46] fill-[#106A46]" />;
      case 'arrows':
        return <ArrowLeftRight className="w-5 h-5 text-[#106A46]" />;
      default:
        return <Heart className="w-5 h-5 text-[#106A46]" />;
    }
  };

  return (
    <div className="flex-1 flex flex-col">
      <main className="flex-1">
        {/* 1. Hero Section - Authoritative Dark Mosque & Lantern Theme */}
        <section
          className="relative min-h-[520px] sm:min-h-[580px] pt-32 sm:pt-36 lg:pt-40 pb-24 overflow-hidden flex items-center bg-[#022316]"
          style={{
            backgroundImage: `url(${heroBg})`,
            backgroundSize: 'cover',
            backgroundPosition: 'top center',
            backgroundRepeat: 'no-repeat',
          }}
        >
          {/* Subtle dark gradient overlay for optimal text contrast */}
          <div className="absolute inset-0 bg-gradient-to-r from-[#021F14]/90 via-[#021F14]/75 to-transparent pointer-events-none" />

          <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 w-full z-10 text-left">
            <div className="max-w-3xl">
              {/* Badge */}
              <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full border border-emerald-400/25 bg-[#063321]/80 text-[#85E3B3] text-xs font-semibold mb-6 shadow-sm backdrop-blur-sm">
                <span>People · Purpose · Progress</span>
              </div>

              <h1 className="font-serif-title text-4xl sm:text-5xl md:text-[54px] font-bold tracking-tight text-white leading-[1.14] max-w-xl">
                Meet the People Behind Amaal Tracker
              </h1>

              <p className="mt-5 text-base sm:text-lg text-emerald-100/90 leading-relaxed font-normal max-w-xl">
                A passionate team of designers, developers, researchers and community volunteers working together to build a meaningful tool for the Muslim community.
              </p>
            </div>
          </div>

          {/* Organic Curved Wave Transition */}
          <div className="absolute bottom-0 left-0 right-0 w-full overflow-hidden leading-none z-20 pointer-events-none">
            <svg
              viewBox="0 0 1440 60"
              fill="none"
              xmlns="http://www.w3.org/2000/svg"
              className="w-full h-8 sm:h-12 md:h-16 text-[#FAF9F5]"
              preserveAspectRatio="none"
            >
              <path
                d="M0,0 C480,55 960,55 1440,0 L1440,60 L0,60 Z"
                fill="currentColor"
              />
            </svg>
          </div>
        </section>

        {/* 2. Our Contributors Section */}
        <section className="py-20 bg-[#FAF9F5]">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col md:flex-row md:items-end justify-between mb-10 gap-6">
              <div>
                <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                  Our Contributors
                </h2>
                <p className="mt-2 text-sm sm:text-base text-[#556E5F] max-w-2xl">
                  Amaal Tracker is built with the combined efforts of a dedicated team, each contributing their skills, time and heart to create a better experience for the Muslim community.
                </p>
              </div>

              <button
                onClick={scrollToForm}
                className="text-xs sm:text-sm font-semibold text-[#106A46] hover:text-[#0C4E33] inline-flex items-center gap-1 group cursor-pointer"
              >
                <span>Join Our Team</span>
                <ChevronRight className="w-4 h-4 transition-transform group-hover:translate-x-0.5" />
              </button>
            </div>

            {/* Category Filter Pills */}
            <div className="flex flex-wrap items-center gap-2 mb-12">
              {CONTRIBUTOR_FILTERS.map((filter) => (
                <button
                  key={filter}
                  onClick={() => setActiveFilter(filter)}
                  className={`px-4 py-2 rounded-full text-xs font-semibold transition-all cursor-pointer ${
                    activeFilter === filter
                      ? 'bg-[#106A46] text-white shadow-xs'
                      : 'bg-white text-[#4A6858] hover:text-[#113322] border border-[#E2EBE5]'
                  }`}
                >
                  {filter}
                </button>
              ))}
            </div>

            {/* Contributors Cards Grid - 4 Columns on Desktop */}
            {filteredContributors.length > 0 ? (
              <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-6">
                {filteredContributors.map((person) => (
                    <div
                      key={person.id}
                      className="relative bg-white rounded-3xl p-6 border border-[#E2EBE5] shadow-[0_4px_20px_rgba(2,35,22,0.04)] hover:shadow-[0_12px_32px_rgba(2,35,22,0.1)] hover:border-[#106A46]/40 transition-all duration-300 flex flex-col items-center text-center group overflow-hidden"
                    >
                      {/* Subtle top decorative accent line */}
                      <div className="absolute top-0 inset-x-0 h-1 bg-gradient-to-r from-transparent via-[#E5A93C]/40 to-transparent group-hover:via-[#E5A93C] transition-all" />

                      {/* Portrait Avatar with Premium Emerald/Gold Double Ring */}
                      <div className="relative mb-4">
                        <div className="w-24 h-24 rounded-full p-1 bg-gradient-to-tr from-[#0D4E33] via-[#E5A93C] to-[#F6CE74] shadow-md group-hover:scale-105 transition-transform duration-300">
                          <img
                            src={person.avatar}
                            alt={person.name}
                            className="w-full h-full rounded-full object-cover bg-[#EAF3ED]"
                          />
                        </div>
                      </div>

                      {/* Name & Role */}
                      <h3 className="font-serif-title text-lg font-bold text-[#103020] tracking-tight group-hover:text-[#0D4E33] transition-colors">
                        {person.name}
                      </h3>

                      <span className="inline-flex items-center gap-1.5 px-3 py-0.5 rounded-full text-[11px] font-bold text-[#0D4E33] bg-[#EAF5EF] border border-[#CCE2D5] mt-1.5 mb-3">
                        <span className="w-1.5 h-1.5 rounded-full bg-[#106A46]" />
                        {person.role}
                      </span>

                      <p className="text-xs text-[#526F60] leading-relaxed flex-1 mb-5">
                        {person.description}
                      </p>

                      {/* Social & Portfolio Links with enhanced styling */}
                      <div className="flex items-center justify-center gap-2 pt-3.5 border-t border-[#EAEFEA] w-full">
                        {person.socials?.map((soc, idx) => {
                          const isWebsite = soc.type === 'globe';
                          return (
                            <a
                              key={idx}
                              href={soc.href}
                              target="_blank"
                              rel="noopener noreferrer"
                              title={isWebsite ? `Visit ${soc.href.replace('https://', '')}` : soc.type}
                              className={`h-8 rounded-full flex items-center justify-center transition-all cursor-pointer ${
                                isWebsite
                                  ? 'px-3 gap-1.5 bg-[#FAF3E3] hover:bg-[#FCECC8] text-[#91620E] border border-[#F6CE74] shadow-xs hover:scale-105'
                                  : 'w-8 bg-[#F4F7F5] hover:bg-[#E8F0EA] text-[#244234] hover:text-[#0D4E33] hover:scale-105'
                              }`}
                            >
                              {renderSocialIcon(soc.type)}
                              {isWebsite && (
                                <span className="text-[11px] font-bold font-mono">
                                  {soc.href.replace('https://', '')}
                                </span>
                              )}
                            </a>
                          );
                        })}
                      </div>
                    </div>
                ))}
              </div>
            ) : (
              <div className="text-center py-12 bg-white rounded-3xl border border-[#E4ECE7] p-8 max-w-md mx-auto">
                <p className="text-sm text-[#556E5F]">
                  No contributors currently listed under{' '}
                  <span className="font-semibold text-[#113322]">
                    "{activeFilter}"
                  </span>
                  .
                </p>
                <button
                  onClick={() => setActiveFilter('All')}
                  className="mt-3 text-xs font-semibold text-[#106A46] hover:underline cursor-pointer"
                >
                  View All Contributors
                </button>
              </div>
            )}
          </div>
        </section>

        {/* 3. Sponsorship Opportunities */}
        <section className="relative py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80 overflow-hidden">
          {/* Full-width panoramic background image container */}
          <div
            className="absolute inset-0 pointer-events-none"
            style={{
              backgroundImage: `url(${sponsorshipBg})`,
              backgroundRepeat: 'no-repeat',
              backgroundPosition: 'center right',
              backgroundSize: 'cover',
            }}
          />

          {/* Gentle gradient wash so text & cards have crisp readability and left background blends cleanly */}
          <div className="absolute inset-0 bg-gradient-to-r from-[#FAF9F5]/95 via-[#FAF9F5]/85 to-transparent pointer-events-none" />
          <div className="absolute inset-0 bg-gradient-to-b from-[#FAF9F5] via-transparent to-[#FAF9F5] pointer-events-none" />
          <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 z-10">
            <div className="max-w-2xl mb-12 text-left">
              <div className="inline-flex items-center gap-2 px-3 py-1 rounded-full border border-emerald-600/30 bg-[#EBF5EF] text-[#106A46] text-xs font-semibold mb-3">
                <span>Support a Meaningful Cause</span>
              </div>

              <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                Sponsorship Opportunities
              </h2>

              <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                Help us grow Amaal Tracker and reach more Muslims around the world. Your support can make a real and lasting impact.
              </p>
            </div>

            {/* 4 Support Opportunity Cards */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-5">
              {SPONSORSHIP_OPPORTUNITIES.map((opp) => (
                <div
                  key={opp.id}
                  className="bg-white/95 backdrop-blur-xs rounded-2xl p-6 border border-[#E4ECE7] shadow-sm hover:shadow-md hover:border-[#106A46]/30 transition-all flex flex-col items-center text-center group cursor-pointer"
                  onClick={scrollToForm}
                >
                  <div className="w-12 h-12 rounded-2xl bg-[#EBF5EF] group-hover:bg-[#DEF0E5] flex items-center justify-center mb-4 transition-colors">
                    {renderOppIcon(opp.icon)}
                  </div>

                  <h3 className="font-serif-title text-base font-bold text-[#113322] mb-1.5 text-center">
                    {opp.title}
                  </h3>

                  <p className="text-xs text-[#556E5F] leading-relaxed text-center">
                    {opp.description}
                  </p>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 4. Why Sponsor Amaal Tracker? */}
        <section className="py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="max-w-3xl mb-12 text-left">
              <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                Why Sponsor Amaal Tracker?
              </h2>

              <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                Your support helps us build a reliable, authentic and impactful platform for the global Muslim community.
              </p>
            </div>

            {/* 6 Benefit Cards in 3x2 grid */}
            <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-6">
              {WHY_SPONSOR_REASONS.map((reason) => (
                <div
                  key={reason.id}
                  className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm hover:shadow-md transition-shadow flex items-start gap-4"
                >
                  <div className="w-10 h-10 rounded-xl bg-[#EBF5EF] flex items-center justify-center flex-shrink-0">
                    {renderWhyIcon(reason.icon)}
                  </div>

                  <div>
                    <h3 className="font-serif-title text-base font-bold text-[#113322] mb-1">
                      {reason.title}
                    </h3>
                    <p className="text-xs text-[#556E5F] leading-relaxed">
                      {reason.description}
                    </p>
                  </div>
                </div>
              ))}
            </div>
          </div>
        </section>

        {/* 5. Interested in Supporting Form Section */}
        <section id="sponsor-form" className="scroll-mt-28 py-20 bg-[#FAF9F5] border-t border-[#E8EFEA]/80">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div className="max-w-3xl mb-12 text-left">
              <h2 className="font-serif-title text-3xl sm:text-4xl font-bold text-[#103020] tracking-tight">
                Interested in Supporting Amaal Tracker?
              </h2>
              <p className="mt-2 text-sm sm:text-base text-[#556E5F]">
                Fill out the form below and we'll get in touch to discuss sponsorship and partnership opportunities.
              </p>
            </div>

            <div className="grid grid-cols-1 lg:grid-cols-12 gap-10 lg:gap-14 items-start">
              {/* Left Column: Direct Inquiries & Download Proposal */}
              <div className="lg:col-span-4 space-y-6">
                {/* Email Info */}
                <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm flex items-start gap-3.5">
                  <div className="w-10 h-10 rounded-xl bg-[#EBF5EF] flex items-center justify-center flex-shrink-0 text-[#106A46]">
                    <Mail className="w-5 h-5" />
                  </div>
                  <div>
                    <h4 className="font-serif-title text-sm font-bold text-[#113322]">
                      Email Us
                    </h4>
                    <a
                      href="mailto:amaaltracker@gmail.com"
                      className="text-xs font-semibold text-[#106A46] hover:underline block mt-0.5"
                    >
                      amaaltracker@gmail.com
                    </a>
                    <p className="text-[11px] text-[#556E5F] mt-0.5">
                      For sponsorship and partnership inquiries.
                    </p>
                  </div>
                </div>

                {/* Direct Message Info */}
                <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm flex items-start gap-3.5">
                  <div className="w-10 h-10 rounded-xl bg-[#EBF5EF] flex items-center justify-center flex-shrink-0 text-[#106A46]">
                    <Send className="w-5 h-5" />
                  </div>
                  <div>
                    <h4 className="font-serif-title text-sm font-bold text-[#113322]">
                      Direct Message
                    </h4>
                    <p className="text-xs text-[#556E5F] mt-1 leading-relaxed">
                      You can also reach out through our official social media channels.
                    </p>
                  </div>
                </div>

                {/* Download Proposal Action */}
                <div className="bg-white rounded-2xl p-6 border border-[#E4ECE7] shadow-sm">
                  <div className="flex items-center gap-3 mb-2.5">
                    <div className="w-9 h-9 rounded-xl bg-[#EBF5EF] flex items-center justify-center text-[#106A46]">
                      <FileText className="w-4 h-4" />
                    </div>
                    <h4 className="font-serif-title text-sm font-bold text-[#113322]">
                      Download Proposal
                    </h4>
                  </div>
                  <p className="text-xs text-[#556E5F] leading-relaxed mb-4">
                    Get a detailed sponsorship proposal with project overview, roadmap and funding needs.
                  </p>

                  <a
                    href="/amaal-tracker-sponsorship-proposal.pdf"
                    download="Amaal-Tracker-Sponsorship-Proposal.pdf"
                    className="w-full inline-flex items-center justify-center gap-2 px-4 py-2.5 rounded-full text-xs font-semibold text-[#106A46] bg-[#EBF5EF] hover:bg-[#DEF0E5] border border-emerald-300 transition-colors cursor-pointer"
                  >
                    <Download className="w-3.5 h-3.5" />
                    <span>Download PDF</span>
                  </a>
                </div>
              </div>

              {/* Right Column: Interactive Sponsorship Inquiry Form */}
              <div className="lg:col-span-8 bg-white rounded-3xl p-6 sm:p-8 border border-[#E4ECE7] shadow-sm">
                {isSubmitted ? (
                  <div className="py-12 text-center">
                    <div className="w-14 h-14 rounded-full bg-[#EBF5EF] text-[#106A46] flex items-center justify-center mx-auto mb-4">
                      <CheckCircle2 className="w-8 h-8" />
                    </div>
                    <h3 className="font-serif-title text-2xl font-bold text-[#103020]">
                      Inquiry Received
                    </h3>
                    <p className="mt-2 text-sm text-[#556E5F] max-w-md mx-auto leading-relaxed">
                      JazakAllahu Khairan for reaching out. We will review your inquiry and get in touch with you shortly.
                    </p>
                    <button
                      onClick={() => {
                        setIsSubmitted(false);
                        setSubmitError(null);
                        setFormData({
                          name: '',
                          organization: '',
                          email: '',
                          sponsorshipType: '',
                          message: '',
                        });
                      }}
                      className="mt-6 inline-flex items-center gap-2 px-5 py-2.5 rounded-full text-xs font-semibold text-[#106A46] bg-[#EBF5EF] hover:bg-[#DEF0E5] transition-colors cursor-pointer"
                    >
                      Send Another Inquiry
                    </button>
                  </div>
                ) : (
                  <form onSubmit={handleSubmit} noValidate className="space-y-5">
                    {/* Row 1: Name & Organization */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                      <div>
                        <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                          Your Name <span className="text-red-500">*</span>
                        </label>
                        <input
                          type="text"
                          name="name"
                          value={formData.name}
                          onChange={handleInputChange}
                          placeholder="Enter your name"
                          className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 transition-all ${
                            errors.name ? 'border-red-400' : 'border-[#D9E4DD]'
                          }`}
                        />
                        {errors.name && (
                          <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                            <AlertCircle className="w-3 h-3" />
                            <span>{errors.name}</span>
                          </p>
                        )}
                      </div>

                      <div>
                        <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                          Organization / Company
                        </label>
                        <input
                          type="text"
                          name="organization"
                          value={formData.organization}
                          onChange={handleInputChange}
                          placeholder="Enter your organization name"
                          className="w-full px-4 py-2.5 rounded-xl border border-[#D9E4DD] text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 transition-all"
                        />
                      </div>
                    </div>

                    {/* Row 2: Email & Sponsorship Type */}
                    <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
                      <div>
                        <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                          Email Address <span className="text-red-500">*</span>
                        </label>
                        <input
                          type="email"
                          name="email"
                          value={formData.email}
                          onChange={handleInputChange}
                          placeholder="Enter your email"
                          className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 transition-all ${
                            errors.email ? 'border-red-400' : 'border-[#D9E4DD]'
                          }`}
                        />
                        {errors.email && (
                          <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                            <AlertCircle className="w-3 h-3" />
                            <span>{errors.email}</span>
                          </p>
                        )}
                      </div>

                      <div>
                        <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                          Sponsorship Type <span className="text-red-500">*</span>
                        </label>
                        <select
                          name="sponsorshipType"
                          value={formData.sponsorshipType}
                          onChange={handleInputChange}
                          className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 transition-all ${
                            errors.sponsorshipType ? 'border-red-400' : 'border-[#D9E4DD]'
                          }`}
                        >
                          <option value="">Select an option</option>
                          {SPONSORSHIP_TYPES.map((type) => (
                            <option key={type} value={type}>
                              {type}
                            </option>
                          ))}
                        </select>
                        {errors.sponsorshipType && (
                          <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                            <AlertCircle className="w-3 h-3" />
                            <span>{errors.sponsorshipType}</span>
                          </p>
                        )}
                      </div>
                    </div>

                    {/* Row 3: Message Textarea with counter */}
                    <div>
                      <div className="flex items-center justify-between mb-1.5">
                        <label className="block text-xs font-semibold text-[#123321]">
                          Message <span className="text-red-500">*</span>
                        </label>
                        <span className="text-[11px] text-gray-400">
                          {formData.message.length}/500
                        </span>
                      </div>
                      <textarea
                        rows="4"
                        name="message"
                        value={formData.message}
                        onChange={handleInputChange}
                        placeholder="Tell us about your interest, how you would like to support, or any questions..."
                        className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 transition-all resize-none ${
                          errors.message ? 'border-red-400' : 'border-[#D9E4DD]'
                        }`}
                      />
                      {errors.message && (
                        <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                          <AlertCircle className="w-3 h-3" />
                          <span>{errors.message}</span>
                        </p>
                      )}
                    </div>

                    {/* Submission Error Banner */}
                    {submitError && (
                      <div className="p-3.5 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs flex items-start gap-2.5 animate-in fade-in">
                        <AlertCircle className="w-4 h-4 text-red-500 flex-shrink-0 mt-0.5" />
                        <div>
                          <p className="font-semibold">Unable to submit inquiry</p>
                          <p className="text-[11px] mt-0.5 text-red-600 leading-relaxed">
                            {submitError}
                          </p>
                        </div>
                      </div>
                    )}

                    {/* Submit Button */}
                    <div className="pt-2">
                      <button
                        type="submit"
                        disabled={isSubmitting}
                        className="inline-flex items-center justify-center gap-2 px-7 py-3 rounded-full text-sm font-semibold text-white bg-[#0F5A3B] hover:bg-[#146E49] disabled:opacity-70 disabled:cursor-not-allowed shadow-md transition-all active:scale-95 cursor-pointer"
                      >
                        {isSubmitting ? (
                          <>
                            <Loader2 className="w-4 h-4 animate-spin" />
                            <span>Sending Inquiry...</span>
                          </>
                        ) : (
                          <>
                            <Send className="w-4 h-4" />
                            <span>Send Inquiry</span>
                          </>
                        )}
                      </button>
                    </div>
                  </form>
                )}
              </div>
            </div>
          </div>
        </section>

        {/* 6. Bottom CTA Banner - Matches Reference 3 with Dark Emerald & Lantern */}
        <section className="py-16 bg-[#FAF9F5]">
          <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
            <div
              className="relative rounded-[2.5rem] p-8 sm:p-12 overflow-hidden shadow-xl border border-emerald-900/40 bg-[#022316] flex flex-col md:flex-row items-center justify-between gap-8"
              style={{
                backgroundImage: `url(${heroBg})`,
                backgroundSize: 'cover',
                backgroundPosition: 'center',
              }}
            >
              {/* Dark overlay for rich contrast */}
              <div className="absolute inset-0 bg-[#021F14]/80 pointer-events-none" />

              <div className="relative z-10 max-w-2xl text-left">
                <h2 className="font-serif-title text-2xl sm:text-3xl font-bold text-white tracking-tight">
                  Let's Build a Better Tomorrow Together
                </h2>
                <p className="mt-2.5 text-sm sm:text-base text-emerald-100/85">
                  Join us in making Amaal Tracker a valuable resource for Muslims worldwide.
                </p>
              </div>

              <div className="relative z-10 flex-shrink-0">
                <button
                  onClick={scrollToForm}
                  className="inline-flex items-center gap-2 px-6 py-3.5 rounded-full text-sm font-bold text-[#142D21] bg-[#F2BD5B] hover:bg-[#F6CE74] shadow-lg transition-transform active:scale-95 cursor-pointer"
                >
                  <Handshake className="w-4 h-4 text-[#142D21]" />
                  <span>Become a Sponsor</span>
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

export default ContributorsPage;
