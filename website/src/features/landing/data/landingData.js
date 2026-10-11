import splashImg from '../../../assets/screenshot/01 Splash.webp';
import duaListImg from '../../../assets/screenshot/02 Dua List & Search.webp';
import welcomeImg from '../../../assets/screenshot/02 Welcome.webp';
import duaDetailsImg from '../../../assets/screenshot/03 Dua Details.webp';
import loginImg from '../../../assets/screenshot/03 Login.webp';

export const NAV_LINKS = [
  { label: 'Home', href: '#home' },
  { label: 'Project', href: '#project' },
  { label: 'Contributors & Sponsorship', href: '#sponsorship' },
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

export const APP_PREVIEW_SCREENS = [
  {
    id: 'welcome-home',
    title: 'Assalamu Alaikum',
    subtitle: 'Daily Dashboard & Prayer Times',
    category: 'Home',
    image: welcomeImg,
    mockType: 'home',
  },
  {
    id: 'read-quran',
    title: 'Read Quran',
    subtitle: 'Juz & Surah Reader Tracker',
    category: "Qur'an",
    image: splashImg,
    mockType: 'quran',
  },
  {
    id: 'my-habits',
    title: 'My Habits',
    subtitle: 'Daily Progress & Consistency',
    category: 'Habits',
    image: null, // Renders the exact high-fidelity My Habits UI
    mockType: 'habits',
  },
  {
    id: 'my-duas',
    title: 'My Duas',
    subtitle: 'Authentic Adhkar & Supplications',
    category: 'Duas',
    image: duaListImg,
    mockType: 'duas',
  },
  {
    id: 'dua-details',
    title: 'Dua Details',
    subtitle: 'Arabic, Audio & Translations',
    category: 'Recitation',
    image: duaDetailsImg,
    mockType: 'dua-details',
  },
  {
    id: 'journal-auth',
    title: 'Journal & Account',
    subtitle: 'Spiritual Reflections & Secure Sync',
    category: 'Journal',
    image: loginImg,
    mockType: 'journal',
  },
];

export const SOCIAL_LINKS = [
  { label: 'GitHub', href: 'https://github.com/AbdulKadir-22/Amaal-Tracker', icon: 'github' },
  { label: 'LinkedIn', href: 'https://linkedin.com', icon: 'linkedin' },
  { label: 'X', href: 'https://x.com', icon: 'x' },
];
