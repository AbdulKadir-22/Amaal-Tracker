export const PROJECT_OVERVIEW_CARDS = [
  {
    id: 'mission',
    iconName: 'Target',
    title: 'Our Mission',
    description: 'To help Muslims build consistent and meaningful habits that bring them closer to Allah.',
  },
  {
    id: 'vision',
    iconName: 'Eye',
    title: 'Our Vision',
    description: 'To be the most trusted Islamic productivity platform for Muslims worldwide.',
  },
  {
    id: 'users',
    iconName: 'Users',
    title: 'Our Users',
    description: 'Muslims of all ages who want to improve their daily worship, learn, and grow spiritually.',
  },
];

export const CORE_FEATURES = [
  {
    id: 'salah',
    iconName: 'Mosque',
    title: 'Salah & Ibadah',
    description: 'Track your daily prayers and build consistency.',
  },
  {
    id: 'quran',
    iconName: 'Quran',
    title: "Qur'an",
    description: 'Read, learn and reflect with ease.',
  },
  {
    id: 'dhikr',
    iconName: 'Dhikr',
    title: 'Dhikr',
    description: 'Keep track of your remembrances of Allah.',
  },
  {
    id: 'duas',
    iconName: 'Duas',
    title: 'Duas',
    description: 'Authentic duas for daily life with translations.',
  },
  {
    id: 'habits',
    iconName: 'Habits',
    title: 'Habits',
    description: 'Set Islamic habits and track your progress.',
  },
  {
    id: 'journal',
    iconName: 'Journal',
    title: 'Journal',
    description: 'Write, reflect and grow spiritually.',
  },
  {
    id: 'progress',
    iconName: 'Trend',
    title: 'Progress & insights',
    description: 'Track your consistency with detailed insights.',
  },
  {
    id: 'reminders',
    iconName: 'Reminders',
    title: 'Reminders',
    description: 'Stay on track with prayer and habit reminders.',
  },
];

import { getScreenshot } from '../../../shared/data/screenshotsData';

export const APP_SHOWCASE_SCREENS = [
  {
    id: 'home',
    title: 'Daily Dashboard',
    subtitle: 'Track your daily progress and prayers at a glance.',
    category: 'Home',
    image: getScreenshot('home-dashboard.webp'),
  },
  {
    id: 'salah',
    title: 'Salah Tracker',
    subtitle: 'Daily prayer times, adhan, and worship tracking.',
    category: 'Salah',
    image: getScreenshot('salah-tracking.webp'),
  },
  {
    id: 'quran',
    title: "Qur'an Reader",
    subtitle: 'Read, explore Surahs and track your Khatm.',
    category: "Qur'an",
    image: getScreenshot('quran-reading.webp'),
  },
  {
    id: 'dhikr',
    title: 'Dhikr Counter',
    subtitle: 'Keep track of your remembrance and tasbih easily.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-counter.webp'),
  },
  {
    id: 'dua-details',
    title: 'Dua Details',
    subtitle: 'Read authentic duas with translation and virtues.',
    category: 'Duas',
    image: getScreenshot('dua-details.webp'),
  },
  {
    id: 'my-duas',
    title: 'Dua List & Search',
    subtitle: 'Search and save your favorite daily supplications.',
    category: 'Duas',
    image: getScreenshot('dua-list-search.webp'),
  },
  {
    id: 'home-activity',
    title: 'Habits & Activity',
    subtitle: 'Build consistent habits and see daily completion.',
    category: 'Home',
    image: getScreenshot('home-activity.webp'),
  },
  {
    id: 'auth-welcome',
    title: 'Onboarding & Profile',
    subtitle: 'Seamless personalized Islamic experience.',
    category: 'Auth',
    image: getScreenshot('auth-welcome.webp'),
  },
];

export const USER_FLOWS = [
  {
    step: 1,
    title: 'Home',
    description: 'Open the app and view your progress',
    icon: 'Home',
  },
  {
    step: 2,
    title: 'Select Module',
    description: 'e.g. Dhikr, Duas, Habits, or Journal',
    icon: 'Grid',
  },
  {
    step: 3,
    title: 'Take Action',
    description: 'Perform, read, log, or add',
    icon: 'Check',
  },
  {
    step: 4,
    title: 'Track Progress',
    description: 'See your progress and build consistency',
    icon: 'BarChart',
  },
  {
    step: 5,
    title: 'Grow Closer to Allah',
    description: 'Stay consistent and improve over time.',
    icon: 'Heart',
  },
];

export const TECH_STACK = [
  {
    id: 'flutter',
    title: 'Flutter',
    subtitle: 'Cross-platform app',
    type: 'flutter',
  },
  {
    id: 'firebase',
    title: 'Firebase',
    subtitle: 'Backend & Database',
    type: 'firebase',
  },
  {
    id: 'cloud',
    title: 'Cloud Services',
    subtitle: 'Scalable infrastructure',
    type: 'cloud',
  },
  {
    id: 'analytics',
    title: 'Analytics',
    subtitle: 'Usage Insights',
    type: 'analytics',
  },
  {
    id: 'security',
    title: 'Security',
    subtitle: 'User Data Protection',
    type: 'security',
  },
];

export const ROADMAP_STAGES = [
  {
    status: 'Completed',
    dotColor: '#106A46',
    items: [
      'Core app development',
      'Salah tracking',
      'Duas, Dhikr, Journal',
      'Habit tracking',
      'Initial release',
    ],
  },
  {
    status: 'In Progress',
    dotColor: '#0E9F6E',
    items: [
      'Enhanced progress insights',
      'More Islamic content',
      'Performance improvements',
    ],
  },
  {
    status: 'Upcoming',
    dotColor: '#E5A93C',
    items: [
      'Community features',
      'Widgets & notifications',
      'Multi-language support',
      'Advanced analytics',
    ],
  },
  {
    status: 'Long Term',
    dotColor: '#8E9AA0',
    items: [
      'Web version',
      'Personalized learning paths',
      'AI-powered recommendations',
      'Global community platform',
    ],
  },
];
