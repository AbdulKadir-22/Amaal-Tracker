/**
 * Central registry for all Amaal Tracker UI screenshots.
 *
 * To add a new screenshot:
 * 1. Place your image (e.g., .webp, .png, .jpg) in `src/assets/screenshot/`
 * 2. Add an entry to the `ALL_UI_SCREENS` list below with `image: screenshotImages['./your-file.webp']`.
 * 3. It will automatically appear across the UI gallery, project previews, and landing page!
 */

// Vite glob import of all screenshots in src/assets/screenshot/
export const screenshotImages = import.meta.glob(
  '../../assets/screenshot/*.{webp,png,jpg,jpeg}',
  { eager: true, import: 'default' }
);

/**
 * Helper to get screenshot image path by filename
 */
export const getScreenshot = (filename) => {
  return screenshotImages[`../../assets/screenshot/${filename}`] || null;
};

export const ALL_UI_SCREENS = [
  // --- Home Screens ---
  {
    id: 'home-dashboard',
    title: 'Daily Dashboard',
    subtitle: 'Daily prayer schedule, next prayer counter, and quick progress overview.',
    category: 'Home',
    image: getScreenshot('home-dashboard.webp'),
    featured: true,
  },
  {
    id: 'home-activity',
    title: 'Daily Activity & Progress',
    subtitle: "Today's ibadah, prayers, and habit completion percentages.",
    category: 'Home',
    image: getScreenshot('home-activity.webp'),
    featured: true,
  },
  {
    id: 'home-calendar',
    title: 'Islamic Calendar & Dates',
    subtitle: 'Hijri dates, prayer timeline, and spiritual reminders.',
    category: 'Home',
    image: getScreenshot('home-calendar.webp'),
  },
  {
    id: 'home-quick-actions',
    title: 'Quick Actions & Goals',
    subtitle: 'Fast-track access to prayers, adhkar, and daily spiritual tasks.',
    category: 'Home',
    image: getScreenshot('home-quick-actions.webp'),
  },
  {
    id: 'home-insights',
    title: 'Spiritual Insights',
    subtitle: 'Weekly consistency trends and motivational milestones.',
    category: 'Home',
    image: getScreenshot('home-insights.webp'),
  },

  // --- Salah Screens ---
  {
    id: 'salah-prayer-times',
    title: 'Prayer Times & Adhan',
    subtitle: 'Accurate location-based prayer timings with adhan alert controls.',
    category: 'Salah',
    image: getScreenshot('salah-prayer-times.webp'),
    featured: true,
  },
  {
    id: 'salah-tracking',
    title: 'Salah Tracker',
    subtitle: 'Log each fard and sunnah prayer with prayer status notes.',
    category: 'Salah',
    image: getScreenshot('salah-tracking.webp'),
    featured: true,
  },
  {
    id: 'salah-monthly',
    title: 'Monthly Salah Log',
    subtitle: 'Historical calendar view of prayer consistency across the month.',
    category: 'Salah',
    image: getScreenshot('salah-monthly.webp'),
  },
  {
    id: 'salah-qibla',
    title: 'Qibla Direction Compass',
    subtitle: 'Precise compass indicating the direction of the Kaaba.',
    category: 'Salah',
    image: getScreenshot('salah-qibla.webp'),
  },
  {
    id: 'salah-settings',
    title: 'Prayer Notifications',
    subtitle: 'Customizable notifications, calculation methods, and juristic settings.',
    category: 'Salah',
    image: getScreenshot('salah-settings.webp'),
  },

  // --- Qur'an Screens ---
  {
    id: 'quran-surah-list',
    title: 'Surah & Juz Directory',
    subtitle: 'Browse all 114 Surahs and 30 Juz with verse counts and revelation details.',
    category: "Qur'an",
    image: getScreenshot('quran-surah-list.webp'),
    featured: true,
  },
  {
    id: 'quran-reading',
    title: "Qur'an Reader",
    subtitle: 'Distraction-free Arabic typography with authentic translations.',
    category: "Qur'an",
    image: getScreenshot('quran-reading.webp'),
    featured: true,
  },
  {
    id: 'quran-tracker',
    title: "Daily Qur'an Goal",
    subtitle: 'Track daily reading pages, time spent, and completion streaks.',
    category: "Qur'an",
    image: getScreenshot('quran-tracker.webp'),
  },
  {
    id: 'quran-bookmarks',
    title: 'Bookmarks & Favorites',
    subtitle: 'Save inspiring ayahs and resume reading from your last position.',
    category: "Qur'an",
    image: getScreenshot('quran-bookmarks.webp'),
  },
  {
    id: 'quran-audio',
    title: "Qur'an Audio Recitation",
    subtitle: 'Listen to verse-by-verse recitations from world-renowned Qaris.',
    category: "Qur'an",
    image: getScreenshot('quran-audio.webp'),
  },
  {
    id: 'quran-juz-overview',
    title: 'Juz & Khatm Tracker',
    subtitle: "Complete progress map for completing the Qur'an.",
    category: "Qur'an",
    image: getScreenshot('quran-juz-overview.webp'),
  },

  // --- Duas Screens ---
  {
    id: 'dua-list-search',
    title: 'Dua List & Search',
    subtitle: 'Instant search across hundreds of authentic supplications with tags.',
    category: 'Duas',
    image: getScreenshot('dua-list-search.webp'),
    featured: true,
  },
  {
    id: 'dua-details',
    title: 'Dua Details & Benefits',
    subtitle: 'Arabic script, phonetic transliteration, English translation, and virtues.',
    category: 'Duas',
    image: getScreenshot('dua-details.webp'),
    featured: true,
  },
  {
    id: 'dua-categories',
    title: 'Dua Categories',
    subtitle: 'Morning & evening, distress, forgiveness, and daily life prayers.',
    category: 'Duas',
    image: getScreenshot('dua-categories.webp'),
  },
  {
    id: 'dua-favorites',
    title: 'Favorite Duas',
    subtitle: 'Curate your personal collection of most recited supplications.',
    category: 'Duas',
    image: getScreenshot('dua-favorites.webp'),
  },
  {
    id: 'dua-counter',
    title: 'Dua Recitation Counter',
    subtitle: 'Count recommended repetitions with touch and haptic feedback.',
    category: 'Duas',
    image: getScreenshot('dua-counter.webp'),
  },

  // --- Dhikr Screens ---
  {
    id: 'dhikr-counter',
    title: 'Digital Tasbih Counter',
    subtitle: 'Minimalist circular tasbih with customizable target counters.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-counter.webp'),
    featured: true,
  },
  {
    id: 'dhikr-tasbih-modes',
    title: 'Tasbih Modes',
    subtitle: 'Switch between 33, 100, free-flow, or custom target counts.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-tasbih-modes.webp'),
    featured: true,
  },
  {
    id: 'dhikr-collection',
    title: 'Dhikr Collection',
    subtitle: 'Authentic remembrances from the Sunnah for daily contemplation.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-collection.webp'),
  },
  {
    id: 'dhikr-history',
    title: 'Dhikr History & Logs',
    subtitle: 'Detailed record of completed counts, daily totals, and milestones.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-history.webp'),
  },
  {
    id: 'dhikr-custom-dhikr',
    title: 'Custom Dhikr Goals',
    subtitle: 'Create and customize personal remembrance habits.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-custom-dhikr.webp'),
  },
  {
    id: 'dhikr-sound-haptic',
    title: 'Haptic & Audio Feedback',
    subtitle: 'Subtle vibration or click sound on every count without looking at screen.',
    category: 'Dhikr',
    image: getScreenshot('dhikr-sound-haptic.webp'),
  },

  // --- Authentication & Onboarding ---
  {
    id: 'auth-splash',
    title: 'Splash Screen',
    subtitle: 'Elegant Islamic geometric branding on initial application launch.',
    category: 'Auth',
    image: getScreenshot('auth-splash.webp'),
  },
  {
    id: 'auth-welcome',
    title: 'Welcome Screen',
    subtitle: 'Inspiring intro introducing daily worship tracking.',
    category: 'Auth',
    image: getScreenshot('auth-welcome.webp'),
  },
  {
    id: 'auth-login',
    title: 'Account Sign In',
    subtitle: 'Clean email and password sign in with social login options.',
    category: 'Auth',
    image: getScreenshot('auth-login.webp'),
  },
  {
    id: 'auth-register',
    title: 'Create Account',
    subtitle: 'Fast and secure account creation for cloud sync.',
    category: 'Auth',
    image: getScreenshot('auth-register.webp'),
  },
  {
    id: 'auth-verify',
    title: 'Email Verification',
    subtitle: 'Secure one-time verification code input screen.',
    category: 'Auth',
    image: getScreenshot('auth-verify.webp'),
  },
  {
    id: 'auth-profile-setup',
    title: 'Profile Setup',
    subtitle: 'Configure your name, calculation city, and reminder preferences.',
    category: 'Auth',
    image: getScreenshot('auth-profile-setup.webp'),
  },
  {
    id: 'auth-permissions',
    title: 'Permissions & Alerts',
    subtitle: 'Opt-in for precise prayer alerts, location services, and reminders.',
    category: 'Auth',
    image: getScreenshot('auth-permissions.webp'),
  },
  {
    id: 'auth-forgot',
    title: 'Forgot Password',
    subtitle: 'Simple password recovery workflow.',
    category: 'Auth',
    image: getScreenshot('auth-forgot.webp'),
  },
  {
    id: 'auth-reset-otp',
    title: 'Password Reset OTP',
    subtitle: 'Enter verification pin to unlock password change.',
    category: 'Auth',
    image: getScreenshot('auth-reset-otp.webp'),
  },
  {
    id: 'auth-new-password',
    title: 'New Password',
    subtitle: 'Set a new secure password.',
    category: 'Auth',
    image: getScreenshot('auth-new-password.webp'),
  },
  {
    id: 'auth-password-success',
    title: 'Password Updated',
    subtitle: 'Confirmation screen with seamless redirect back to sign in.',
    category: 'Auth',
    image: getScreenshot('auth-password-success.webp'),
  },
];

/**
 * Filter categories available in the UI gallery
 */
export const SCREEN_CATEGORIES = ['All', 'Home', 'Salah', "Qur'an", 'Duas', 'Dhikr', 'Auth'];
