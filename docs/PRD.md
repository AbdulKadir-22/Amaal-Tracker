Amaal Tracker V2 – Islamic Worship & Lifestyle Companion (Mobile Application)
1. Document Control
Field	Details
Product Name	Amaal Tracker V2
Document Version	1.0
Status	Draft
Prepared For	Product, Engineering & Design Teams
Platform	Mobile Application (Android & iOS)
Target Release	Phase 1 (MVP) → Phase 2 (Scale)
Revision History
Version	Date	Author	Summary
1.0	—	Product Team	Initial PRD – Mobile Application only
2. Executive Summary
Amaal Tracker V2 evolves the existing Ramadan-focused tracking application into a year-round Islamic companion that helps Muslims build consistency in worship (Ibadah), self-improvement, and daily Islamic practices.

The mobile application delivers personalized worship tracking, habit building, Islamic learning, self-reflection, and spiritual growth — all in a single, intuitive experience designed for daily use beyond Ramadan.

3. Goals & Objectives
3.1 Business Goals
Transition from seasonal (Ramadan-only) usage to year-round daily engagement.

Deliver a comprehensive, self-contained worship companion.

Establish trust through authentic, well-sourced Islamic content.

3.2 User Goals
Track all daily worship in one place.

Build consistent habits with streaks, reminders, and progress visibility.

Access authentic, searchable Islamic content (duas, hadith, verses, sunnah).

3.3 Success Metrics (KPIs)
Metric	Target
Daily Active Users (DAU)	+40% vs. current app baseline
30-Day Retention	≥ 35%
Average Daily Salah Log Rate	≥ 60% of active users
Notification CTR	≥ 12%
Crash-Free Sessions	≥ 99.5%
4. Scope
4.1 In Scope – Mobile Application
Authentication & onboarding (email, Google, preferences)

Personalized home dashboard

Salah tracker (obligatory + Jummah + Taraweeh)

Female menstruation management (exemption, qaza bank)

Nawafil tracker (default + custom)

Quran tracker (progress, khatm management)

Daily zikr tracker (default + custom)

Daily duas (searchable, categorized, audio)

Self-reflection & daily journal

Daily niyyah planner

Habit builder

Streak system (per module)

Reports & analytics (daily, monthly, visuals)

Islamic calendar (Hijri events)

Smart reminder system

Achievement system

Progress sharing (share cards)

Donation module

Settings (language, theme, backup, export)

4.2 Out of Scope (Current Release)
Item	Reason
Admin Web Dashboard	Removed from product scope
Islamic Learning Center (mobile)	Removed per product decision
Suggested Worship (calendar)	Removed per product decision
Quiz Management	Deferred – "For Later"
Community Management	Future phase
AI Features	Feature-flagged for future
5. Target Users & Personas
Persona	Description	Primary Needs
Aisha – Practicing Muslim	28, working professional	Track salah, Quran, zikr; reminders; streaks
Omar – Habit Builder	22, student	Nawafil, habits, reflection, journal
Fatima – Female User	30, homemaker	Menstruation exemption, qaza tracking
Yusuf – New Learner	19, university student	Duas, Islamic calendar, daily motivation
6. Functional Requirements
FR-1: Authentication & Onboarding
Email and Google login.

Capture: gender, language, country, time zone, prayer calculation method, madhab (optional), initial worship goals, notification preferences.

Data backup & restore support.

Acceptance Criteria: User completes onboarding in ≤ 6 steps; preferences persist across sessions and devices (via backup/restore).

FR-2: Home Dashboard
Greeting (time-based), Hijri & Gregorian dates, Islamic event.

Today's progress %, current streak, prayer countdown, next prayer.

Daily motivation: Verse, Hadith, Sunnah of the Day.

Daily goals and quick actions.

FR-3: Salah Tracker
Obligatory prayers: Fajr, Dhuhr, Asr, Maghrib, Isha.

Additional: Jummah, Taraweeh (Ramadan).

Completion states: On Time, Jamaat, At Home, Qaza, Missed, Exempted (female).

Track Sunnah, Fard, Nafl, Witr rakats; prayer time; reminder; history.

Acceptance Criteria: Each prayer logs a status and rakat detail; history view is filterable by date.

FR-4: Female Menstruation Management
Daily period toggle.

Automatic salah exemption, streak protection, qaza prayer bank, qaza completion tracking, monthly statistics.

Acceptance Criteria: Enabling period toggle exempts salah for the day and does not break streak; qaza bank entries are created and completable.

FR-5: Nawafil Tracker
Default: Tahajjud, Ishraq, Chasht (Duha), Awwabin.

Custom nawafil with rakah count, reminder, notes, history.

FR-6: Quran Tracker
Track current juz, surah, pages read, reading time, history.

Khatm management: auto-tracking, completion history, days taken, number of khatms, auto-restart.

Daily/weekly goals and reading streak.

FR-7: Daily Zikr Tracker
Default azkar: Astaghfirullah, SubhanAllah, Alhamdulillah, Allahu Akbar.

Counter, daily goal, reminder, progress %, custom zikr, favorites, history.

FR-8: Daily Duas
Categories: Morning, Evening, Travel, Food, Sleep, Waking Up, Home, Mosque, Illness, Exams, Rain, Emergency.

Arabic, translation, transliteration, audio, bookmark, completion tracking, search.

FR-9: Self-Reflection
Default reflections: Avoided Lying, Lowered Gaze, Avoided Backbiting, Controlled Anger, Avoided Arguments, Controlled Thoughts.

Custom reflections, daily rating, weekly improvement, search feature.

FR-10: Daily Journal
Private entries: reflections, gratitude, personal duas, thoughts, lessons learned.

FR-11: Daily Niyyah Planner
Islamic to-do checklist (e.g., call parents, give charity, read 2 juz, visit mosque, help someone).

Reminder, completion, history.

FR-12: Habit Builder
Islamic habits (e.g., morning/evening adhkar, smile often, Surah Mulk, Surah Kahf, drink water sitting, use miswak).

Daily streak, progress, statistics.

FR-13: Streak System
Separate streaks for Salah, Quran, Zikr, Nawafil, Self-Reflection, Habits.

Displays: current streak, longest streak, monthly performance.

FR-14: Reports & Analytics
Daily Report: prayer completion, Quran, zikr, journal, reflection, habits, streak.

Monthly Report: worship consistency, salah/Quran/zikr statistics, reflection trends, khatm progress.

Visuals: pie charts, progress rings, bar graphs, heatmaps.

FR-15: Islamic Calendar
Hijri calendar, Ramadan, Ashura, Arafah, White Days, Eid, special Islamic events.

FR-16: Smart Reminder System
Notifications for prayer, Quran, zikr, journal, reflection, daily goals, Ramadan, Friday, custom habits.

FR-17: Achievement System
Examples: First Salah Week, First Khatm, 1000 Zikr, 30-Day Streak, Tahajjud Master, Friday Champion.

FR-18: Progress Sharing
Share cards: daily, weekly, monthly, yearly.

FR-19: Donation Module
UPI, bank transfer, donation history, campaigns, transparency report.

FR-20: Settings
Language, theme, dark mode, notification, privacy, backup, export data, developer info, about.

7. Non-Functional Requirements
Category	Requirement
Performance	App cold start ≤ 3s; API p95 ≤ 500ms
Availability	99.5% uptime
Scalability	Support 100k+ users
Security	Encrypted data in transit & at rest
Privacy	Journal entries private; user data export supported
Localization	Multi-language UI; RTL support for Arabic/Urdu
Offline	Core tracking works offline with local sync
Accessibility	Mobile screen-reader support
8. Technical Architecture (Proposed)
Layer	Technology
Mobile	Flutter (Android & iOS)
Authentication	Firebase Authentication
Local Storage	SQLite / Isar
API	REST API Integration
Notifications	Firebase Cloud Messaging (FCM)
Charts	Built-in Flutter chart libraries
9. Release Plan
Phase	Scope	Timeline
Phase 1 – MVP	Auth, dashboard, salah, Quran, zikr, duas, reflection, journal, planner, habits, streaks, basic reports	TBD
Phase 2 – Scale	Advanced analytics, achievements, sharing, donation module, Ramadan features	TBD
Phase 3 – Future	Community features, AI features, family mode, leaderboard	TBD
10. Assumptions & Dependencies
Prayer calculation methods and Hijri calendar data sources are reliable and configurable.

FCM and Firebase Auth are available in target regions.

Payment gateway (UPI/bank) integration is approved for the donation module.

Islamic content sources are verified and authentic.

11. Risks & Mitigations
Risk	Impact	Mitigation
Low year-round engagement	High	Streaks, reminders, personalized content, achievements
Content authenticity concerns	High	Verified sources; scholarly review
Notification fatigue	Medium	Granular preferences and smart scheduling
Offline sync conflicts	Medium	Conflict-resolution strategy in local DB sync
Data loss on device change	Medium	Backup & restore, export data
12. Open Questions
Which prayer calculation methods must be supported at launch?

What is the final list of supported languages for Phase 1?

What donation gateway(s) are approved for UPI and bank transfer?

What is the retention policy for journal and reflection data?

Which analytics events are mandatory for Phase 1 KPIs?

13. Appendix – Glossary
Term	Definition
Ibadah	Worship
Salah	Obligatory prayer
Nawafil	Optional prayers
Zikr	Remembrance of Allah
Khatm	Complete recitation of the Quran
Qaza	Missed prayer to be made up
Niyyah	Intention
Hijri	Islamic calendar
