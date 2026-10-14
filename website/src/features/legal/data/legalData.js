export const PRIVACY_POLICY_DATA = {
  lastUpdated: 'October 12, 2026',
  effectiveDate: 'October 12, 2026',
  summary: [
    {
      title: 'Local-First Storage',
      description: 'Your prayer logs, Quran progress, and personal reflections are stored securely on your device by default.',
      icon: 'HardDrive',
      badge: 'Zero Knowledge',
    },
    {
      title: 'No Sale of Personal Data',
      description: 'We do not sell, rent, or monetize your spiritual activities or private information to data brokers or ad networks.',
      icon: 'ShieldCheck',
      badge: 'Ethical & Pure',
    },
    {
      title: 'Transparent Cloud Sync',
      description: 'Opt-in end-to-end encrypted synchronization for cross-device backup whenever you enable cloud sync.',
      icon: 'Lock',
      badge: 'Encrypted',
    },
    {
      title: 'Full User Control',
      description: 'Export your data as JSON or delete your records and account at any time with one click.',
      icon: 'UserCheck',
      badge: 'Complete Ownership',
    },
  ],
  sections: [
    {
      id: 'introduction',
      number: '01',
      title: 'Introduction & Our Ethical Commitment',
      content: [
        'Amaal Tracker ("we", "our", or "the App") is an Islamic productivity and spiritual habit tracking platform designed to help Muslims cultivate consistency in prayer, Quran recitation, dhikr, fasting, and good deeds (Amaal).',
        'We believe spiritual and worship records are sacred and deeply private matters between the believer and the Creator. Our privacy philosophy is rooted in Islamic ethics of Amanah (trust and stewardship) and modern zero-knowledge engineering principles. We adhere strictly to data minimization and user sovereignty.',
      ],
    },
    {
      id: 'information-collected',
      number: '02',
      title: 'Information We Collect',
      subsections: [
        {
          subtitle: 'A. Spiritual & Habit Data (Local by Default)',
          paragraphs: [
            'Daily prayer completion (Fard, Sunnah, Nafl), Quranic reading milestones, dhikr counters, fasting days, charitable pledges, and personal journal reflections.',
            'By default, this information is stored locally on your device using sandboxed secure SQLite and encrypted preferences. We do not access or index your private journal logs on remote servers without explicit cloud sync activation.',
          ],
        },
        {
          subtitle: 'B. Device & Approximate Location',
          paragraphs: [
            'Approximate geographical coordinates (latitude and longitude) are requested strictly on your device to calculate accurate astronomical prayer times and Qibla direction.',
            'Location data is processed directly on your device. We do not track, log, or store your real-time GPS history on any remote server.',
          ],
        },
        {
          subtitle: 'C. Account & Optional Cloud Sync',
          paragraphs: [
            'If you opt in to create an account for cross-device synchronization, we collect your verified email address, hashed credentials, and device identifiers necessary for authentication.',
            'Sync payloads containing your habits are transmitted via TLS 1.3 encryption and stored with robust database-level encryption.',
          ],
        },
        {
          subtitle: 'D. Anonymous Diagnostics & Crash Analytics',
          paragraphs: [
            'To maintain app stability across thousands of Android and iOS devices, we may collect aggregated, non-personally identifiable crash reports (e.g., app version, device model, stack trace). You can disable telemetry diagnostics in the app settings at any time.',
          ],
        },
      ],
    },
    {
      id: 'how-we-use-data',
      number: '03',
      title: 'How We Use Your Information',
      content: [
        'To calculate precise prayer schedules, adhan alerts, and Islamic lunar calendar milestones based on your calculation method preferences (ISNA, MWL, Umm al-Qura, etc.).',
        'To display streak statistics, weekly worship summaries, and reflective visualizations within your personal dashboard.',
        'To provide reliable encrypted sync between your phone, tablet, and smart devices when enabled.',
        'To protect our platform against spam, abuse, and technical vulnerabilities.',
      ],
      notice: 'We will never use your worship logs, prayers, or reflections to build commercial advertising profiles.',
    },
    {
      id: 'data-sharing',
      number: '04',
      title: 'Data Sharing & Third Parties',
      content: [
        'We do not sell, license, or barter your personal information to third-party advertisers, data broker syndicates, or commercial telemetry firms.',
        'We only work with trusted infrastructure providers (such as encrypted cloud hosting and transactional email providers for password resets) bound by strict data processing agreements matching GDPR and international privacy standards.',
        'We may disclose minimal information only if required by lawful court subpoenas, in which case we will notify the user where legally permitted.',
      ],
    },
    {
      id: 'security-retention',
      number: '05',
      title: 'Data Security & Storage Safeguards',
      content: [
        'We enforce industry-standard security measures including AES-256 encryption at rest and TLS 1.3 encryption in transit.',
        'Local storage on mobile devices utilizes iOS Keychain and Android Keystore backed secure containers.',
        'Account credentials utilize salted, slow cryptographic hashing (Argon2id/bcrypt) preventing unauthorized credential harvesting.',
      ],
    },
    {
      id: 'user-rights',
      number: '06',
      title: 'Your Rights & Data Portability',
      content: [
        'Under applicable regulations (including GDPR, CCPA, and privacy frameworks worldwide), you retain full rights over your data:',
      ],
      bullets: [
        'Right to Access: Request a copy of all information tied to your account.',
        'Right to Portability: Export your complete historical worship logs in standard JSON or CSV formats at any time.',
        'Right to Erasure (Be Forgotten): Delete your cloud account and all associated remote records immediately with permanent irreversible deletion.',
        'Right to Withdraw Consent: Opt out of cloud synchronization and transition back to offline-only storage seamlessly.',
      ],
    },
    {
      id: 'children',
      number: '07',
      title: 'Children’s Privacy',
      content: [
        'Amaal Tracker is designed as a family-friendly tool. We do not knowingly collect personal identifiable information from children under 13 without verified parental consent.',
        'Parents and guardians can use the app offline with their children without creating cloud accounts or transmitting identifiers.',
      ],
    },
    {
      id: 'contact',
      number: '08',
      title: 'Contact Our Data Protection Steward',
      content: [
        'If you have questions, feedback, or requests regarding this Privacy Policy or your personal data, reach out to our team at:',
      ],
      contactEmail: 'privacy@amaaltracker.com',
      contactGithub: 'https://github.com/AbdulKadir-22/Amaal-Tracker',
    },
  ],
};

export const TERMS_CONDITIONS_DATA = {
  lastUpdated: 'October 12, 2026',
  effectiveDate: 'October 12, 2026',
  summary: [
    {
      title: 'Honoring Amanah',
      description: 'A mutual covenant of ethical use, respectful conduct, and responsible spiritual utility.',
      icon: 'Scale',
      badge: 'Ethical Core',
    },
    {
      title: 'Religious Guidance Notice',
      description: 'Tools are educational assists. Canonical fiqh questions should be referred to qualified scholars.',
      icon: 'BookOpen',
      badge: 'Scholarly Deference',
    },
    {
      title: 'Account Stewardship',
      description: 'You are responsible for maintaining confidentiality of your device and login credentials.',
      icon: 'Key',
      badge: 'Your Security',
    },
    {
      title: 'Community Contribution',
      description: 'Open source collaboration under respectful, constructive Islamic community standards.',
      icon: 'HeartHandshake',
      badge: 'Open & United',
    },
  ],
  sections: [
    {
      id: 'agreement',
      number: '01',
      title: 'Acceptance of Terms',
      content: [
        'By downloading, accessing, browsing, or using the Amaal Tracker website, mobile application, and related services ("the Service"), you agree to be bound by these Terms and Conditions ("Terms").',
        'If you do not agree to these terms in their entirety, you should discontinue use of the Service immediately.',
      ],
    },
    {
      id: 'nature-of-service',
      number: '02',
      title: 'Nature of Service & Religious Educational Disclaimer',
      content: [
        'Amaal Tracker provides productivity instruments, digital prayer calendars, qibla alignment calculators, habit trackers, and educational Islamic texts.',
        'Calculation methods for prayer times and Hijri dates are based on respected astronomical formulas (such as ISNA, Muslim World League, Umm Al-Qura, and Egyptian General Authority). Because regional astronomical sighting variations exist, users should verify localized prayer times with their community mosques when exact precision is required.',
        'The content, commentaries, and reminders inside the app are intended for personal spiritual enhancement and educational purposes and do not constitute binding Fatwa or theological decrees. Consult qualified scholars of Islamic jurisprudence (Fuqaha) for personal religious rulings.',
      ],
    },
    {
      id: 'acceptable-use',
      number: '03',
      title: 'Acceptable & Permissible Use',
      content: [
        'You agree to use Amaal Tracker in good faith, in adherence to these Terms and all applicable laws.',
        'You specifically agree not to:',
      ],
      bullets: [
        'Reverse engineer, decompile, or harvest proprietary algorithms or API interfaces for unauthorized commercial duplication.',
        'Attempt to overwhelm, attack, inject malicious payloads, or disrupt our servers and network infrastructure.',
        'Use the platform to distribute harmful, obscene, harassing, or blasphemous material.',
        'Impersonate other users, developers, or sponsors of the Amaal Tracker project.',
      ],
    },
    {
      id: 'intellectual-property',
      number: '04',
      title: 'Intellectual Property & Open Collaboration',
      content: [
        'The trademarks, logos, visual branding, illustrations, and unique UI designs of Amaal Tracker are the intellectual property of the project custodians and contributors.',
        'Portions of the codebase are maintained as open-source software under specified open licensing on GitHub. When contributing code, documentation, or translations, you grant the project a non-exclusive, worldwide, royalty-free license to integrate your contributions for the benefit of the Ummah.',
        'Sacred Islamic texts (including Ayat of the Holy Quran, authentic Hadith, and established classical Adhkar) belong to the collective heritage of humanity and are respectfully presented without claim of ownership.',
      ],
    },
    {
      id: 'accounts-termination',
      number: '05',
      title: 'User Accounts & Termination',
      content: [
        'You are solely responsible for safeguarding your login credentials and for all activities occurring under your authenticated session.',
        'You may delete your account at any time directly through the application settings, which will promptly trigger deletion of synced cloud records.',
        'We reserve the right to suspend or terminate accounts that engage in malicious network behavior, API abuse, or severe violations of these Terms.',
      ],
    },
    {
      id: 'disclaimer-warranties',
      number: '06',
      title: 'Disclaimer of Warranties',
      content: [
        'The Service is provided on an "AS IS" and "AS AVAILABLE" basis without warranties of any kind, whether express or implied, including fitness for a particular purpose, non-infringement, or continuous uninterrupted uptime.',
        'While we strive for exceptional reliability, we do not warrant that notifications or adhan alarms will fire without interruption under third-party operating system battery-saving restrictions (e.g. OEM battery optimizations).',
      ],
    },
    {
      id: 'limitation-liability',
      number: '07',
      title: 'Limitation of Liability',
      content: [
        'To the fullest extent permitted by applicable law, Amaal Tracker, its creators, contributors, and affiliates shall not be liable for any indirect, incidental, special, consequential, or punitive damages resulting from your use or inability to use the Service.',
      ],
    },
    {
      id: 'governing-law-modifications',
      number: '08',
      title: 'Modifications to Terms & Inquiries',
      content: [
        'We may update these Terms periodically to reflect app evolutions or legislative changes. When updates occur, we will revise the "Last Updated" date at the top of this document.',
        'Continued use of the Service following published updates constitutes your agreement to the modified terms.',
      ],
      contactEmail: 'legal@amaaltracker.com',
      contactGithub: 'https://github.com/AbdulKadir-22/Amaal-Tracker',
    },
  ],
};
