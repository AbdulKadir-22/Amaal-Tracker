import { useEffect } from 'react';
import { useLocation } from 'react-router-dom';

const ROUTE_METADATA = {
  '/': {
    title: 'Amaal Tracker – Daily Islamic Practice & Prayer Tracker',
    description: 'Amaal Tracker is an all-in-one Islamic productivity companion to help Muslims build consistent habits of worship, prayer streaks, Qur\'an, and reflection.',
    canonical: 'https://amaal-tracker.neargrab.in/',
    ogType: 'website',
  },
  '/project': {
    title: 'Project & Features – Amaal Tracker Islamic Habit & Prayer App',
    description: 'Explore Amaal Tracker\'s features: Salah and prayer streak tracking, daily Qur\'an reading, authentic duas, dhikr tasbeeh, and product roadmap.',
    canonical: 'https://amaal-tracker.neargrab.in/project',
    ogType: 'article',
  },
  '/contributors': {
    title: 'Contributors & Sponsorship – Support Amaal Tracker',
    description: 'Meet the team behind Amaal Tracker and discover sponsorship opportunities to help build trustworthy Islamic habit tracking technology.',
    canonical: 'https://amaal-tracker.neargrab.in/contributors',
    ogType: 'website',
  },
  '/sponsorship': {
    title: 'Sponsorship Opportunities – Support Amaal Tracker',
    description: 'Partner with Amaal Tracker to empower Muslims worldwide with tools for daily worship consistency and spiritual habit tracking.',
    canonical: 'https://amaal-tracker.neargrab.in/contributors',
    ogType: 'website',
  },
  '/privacy': {
    title: 'Privacy Policy – Amaal Tracker',
    description: 'Read the official Amaal Tracker privacy policy. Understand how user data, prayer tracking records, and habits are protected.',
    canonical: 'https://amaal-tracker.neargrab.in/privacy',
    ogType: 'website',
  },
  '/terms': {
    title: 'Terms of Service – Amaal Tracker',
    description: 'Review the terms and conditions for using the Amaal Tracker application and platform.',
    canonical: 'https://amaal-tracker.neargrab.in/terms',
    ogType: 'website',
  },
  '/delete-account': {
    title: 'Delete Account – Amaal Tracker',
    description: 'Submit an Amaal Tracker account deletion appeal. Data is retained for up to 14 days from the appeal date before permanent deletion.',
    canonical: 'https://amaal-tracker.neargrab.in/delete-account',
    ogType: 'website',
  },
};

export function SEOHead() {
  const { pathname } = useLocation();

  useEffect(() => {
    const meta = ROUTE_METADATA[pathname] || {
      title: 'Amaal Tracker – Daily Islamic Practice & Prayer Tracker',
      description: 'Amaal Tracker is an all-in-one Islamic productivity companion to help Muslims build consistent habits of worship, prayer streaks, Qur\'an, and reflection.',
      canonical: `https://amaal-tracker.neargrab.in${pathname}`,
      ogType: 'website',
    };

    // Update document title
    document.title = meta.title;

    // Helper to update or create meta tags
    const updateMetaTag = (attribute, name, content) => {
      let tag = document.querySelector(`meta[${attribute}="${name}"]`);
      if (!tag) {
        tag = document.createElement('meta');
        tag.setAttribute(attribute, name);
        document.head.appendChild(tag);
      }
      tag.setAttribute('content', content);
    };

    // Update standard meta
    updateMetaTag('name', 'description', meta.description);

    // Update Open Graph
    updateMetaTag('property', 'og:title', meta.title);
    updateMetaTag('property', 'og:description', meta.description);
    updateMetaTag('property', 'og:url', meta.canonical);
    updateMetaTag('property', 'og:type', meta.ogType);

    // Update Twitter Cards
    updateMetaTag('name', 'twitter:title', meta.title);
    updateMetaTag('name', 'twitter:description', meta.description);

    // Update Canonical Link
    let canonicalTag = document.querySelector('link[rel="canonical"]');
    if (!canonicalTag) {
      canonicalTag = document.createElement('link');
      canonicalTag.setAttribute('rel', 'canonical');
      document.head.appendChild(canonicalTag);
    }
    canonicalTag.setAttribute('href', meta.canonical);
  }, [pathname]);

  return null;
}

export default SEOHead;
