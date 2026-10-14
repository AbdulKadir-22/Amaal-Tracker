
export const NAV_LINKS = [
  { label: 'Home', href: '/' },
  { label: 'Project', href: '/project' },
  { label: 'Contributors', href: '/contributors' },
];

export const VALUE_PROPOSITIONS = [
  {
    id: 'mission',
    iconName: 'Target',
    title: 'Our Mission',
    description: 'To make it easier for Muslims to build consistent habits of worship and get closer to Allah.',
  },
  {
    id: 'vision',
    iconName: 'Eye',
    title: 'Our Vision',
    description: 'A globally accessible app that supports a stronger, more mindful Muslim Ummah.',
  },
  {
    id: 'everyone',
    iconName: 'Users',
    title: 'For Everyone',
    description: 'Designed for Muslims of all ages who want to organize their Islamic life.',
  },
];

export const EXPLORE_FEATURES = [
  {
    id: 'salah',
    iconName: 'Mosque',
    title: 'Salah & Ibadah',
    description: 'Track daily prayers and worship.',
  },
  {
    id: 'quran',
    iconName: 'Quran',
    title: "Qur'an",
    description: 'Read, track and build a daily habit.',
  },
  {
    id: 'duas',
    iconName: 'Duas',
    title: 'Duas',
    description: 'Browse, save and recite authentic duas.',
  },
  {
    id: 'dhikr',
    iconName: 'Dhikr',
    title: 'Dhikr',
    description: 'Count and build remembrance habits.',
  },
  {
    id: 'habits',
    iconName: 'Habits',
    title: 'Habits & Progress',
    description: 'Stay consistent and see your growth.',
  },
  {
    id: 'journal',
    iconName: 'Journal',
    title: 'Journal',
    description: 'Write, reflect and track your journey.',
  },
  {
    id: 'reminders',
    iconName: 'Reminders',
    title: 'Reminders',
    description: 'Get gentle reminders for your worship.',
  },
  {
    id: 'streaks',
    iconName: 'Streaks',
    title: 'Streaks & Insights',
    description: 'Stay motivated with meaningful insights.',
  },
];

import { getScreenshot } from '../../../shared/data/screenshotsData';

export const APP_PREVIEW_SCREENS = [
  {
    id: 'welcome-home',
    title: 'Daily Dashboard',
    subtitle: 'Daily Dashboard & Prayer Times',
    category: 'Home',
    image: getScreenshot('home-dashboard.webp'),
    mockType: 'home',
  },
  {
    id: 'salah-tracking',
    title: 'Salah Tracker',
    subtitle: 'Daily Prayers & Adhan Times',
    category: 'Salah',
    image: getScreenshot('salah-tracking.webp'),
    mockType: 'home',
  },
  {
    id: 'read-quran',
    title: 'Read Quran',
    subtitle: 'Juz & Surah Reader Tracker',
    category: "Qur'an",
    image: getScreenshot('quran-reading.webp'),
    mockType: 'quran',
  },
  {
    id: 'my-duas',
    title: 'My Duas',
    subtitle: 'Authentic Adhkar & Supplications',
    category: 'Duas',
    image: getScreenshot('dua-details.webp'),
    mockType: 'dua-details',
  },
  {
    id: 'dhikr-counter',
    title: 'Tasbih & Dhikr',
    subtitle: 'Remembrance & Daily Goals',
    category: 'Dhikr',
    image: getScreenshot('dhikr-counter.webp'),
    mockType: 'dhikr',
  },
  {
    id: 'my-habits',
    title: 'Daily Activity',
    subtitle: 'Habits & Spiritual Consistency',
    category: 'Home',
    image: getScreenshot('home-activity.webp'),
    mockType: 'habits',
  },
];

export const SOCIAL_LINKS = [
  { label: 'GitHub', href: 'https://github.com/AbdulKadir-22/Amaal-Tracker', icon: 'github' },
  { label: 'LinkedIn', href: 'https://linkedin.com', icon: 'linkedin' },
  { label: 'X', href: 'https://x.com', icon: 'x' },
];
