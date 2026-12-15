export const PRIVACY_POLICY_DATA = {
  lastUpdated: 'December 12, 2026',
  effectiveDate: 'December 12, 2026',
  summary: [
    {
      title: 'Stored On Your Device',
      description:
        'Your prayer logs, Qur’an progress, dhikr, duas, habits, journal entries and reports are stored only on your device. They are never uploaded to our servers.',
      icon: 'HardDrive',
      badge: 'On-Device',
    },
    {
      title: 'Minimal Account Data',
      description:
        'We store only your name, email, age, gender and sign-in credentials to run your account, plus your email if you contact support.',
      icon: 'UserCheck',
      badge: 'Data Minimization',
    },
    {
      title: 'No Sale, No Ads',
      description:
        'We do not sell or rent your personal data, and we do not show ads or build advertising profiles from your worship.',
      icon: 'ShieldCheck',
      badge: 'Ethical & Pure',
    },
    {
      title: 'You Stay In Control',
      description:
        'You can ask to access, correct or delete your account data at any time, and you decide what you share outside the app.',
      icon: 'Lock',
      badge: 'Your Rights',
    },
  ],
  sections: [
    {
      id: 'introduction',
      number: '01',
      title: 'Introduction & Scope',
      content: [
        'Amaal Tracker (“we”, “our”, “us” or “the App”) is an Islamic ibadah tracking app that helps you build consistency in salah, Qur’an recitation, dhikr, duas, fasting, daily habits and self-reflection. The App is operated by [Legal Entity / Developer Name].',
        'This Privacy Policy explains what information we collect, how we use it, who we share it with, how long we keep it, and the choices you have. It applies to the Amaal Tracker mobile application and related support services.',
        'We treat your worship records as a trust (Amanah). Our approach is simple: collect as little as possible, keep your ibadah data on your device, and never sell it. By creating an account or using the App, you acknowledge that you have read this Policy.',
      ],
    },
    {
      id: 'information-collected',
      number: '02',
      title: 'Information We Collect',
      subsections: [
        {
          subtitle: 'A. Account Information (stored on our servers)',
          paragraphs: [
            'When you create an account, we collect your name, email address, age and gender. If you register with an email and password, we also receive your password, which is stored only as a salted cryptographic hash and never in readable form.',
            'If you sign in with Google, we receive your name and email address from your Google account through Google Sign-In. We never see or store your Google password.',
            'Authentication and account records are handled by Supabase, our authentication and database provider. We use this information only to create and secure your account and to personalize the App (for example, gender-specific features and language).',
          ],
        },
        {
          subtitle: 'B. Support Requests',
          paragraphs: [
            'If you raise a support ticket or contact us, we collect your email address and the message or details you choose to send us, so that we can reply and resolve your issue.',
          ],
        },
        {
          subtitle: 'C. Information Stored Only On Your Device',
          paragraphs: [
            'All other App data is stored locally on your device and is not sent to us. This includes your daily salah and nawafil logs, Qur’an reading progress, dhikr counters and custom dhikr, duas, bookmarks, favorites and custom duas, daily habits, journal and self-reflection entries, fasting records, Menstrual Mode settings and dates, streaks, reports, reminders and app preferences such as language.',
            'Because this data stays on your device, we cannot see it, access it, recover it or restore it for you.',
          ],
        },
        {
          subtitle: 'D. Device Permissions',
          paragraphs: [
            'Location: with your permission, your device’s location is used to calculate prayer times and the Qibla direction. This is processed on your device and we do not collect, store or track your location history on our servers.',
            'Notifications: with your permission, the App schedules reminders on your device for prayers, dhikr and habits. These reminders are generated locally.',
            'Internet access: needed for sign-in, account management and support. Most features also work offline.',
            'You can turn off any permission at any time in your device settings, although some features may then stop working.',
          ],
        },
        {
          subtitle: 'E. Information We Do Not Collect',
          paragraphs: [
            'We do not collect your ibadah logs, journal entries, habits, reports, dhikr or dua history, or your location history. We do not use advertising identifiers, and the App does not include advertising or third-party analytics SDKs.',
          ],
        },
      ],
    },
    {
      id: 'sensitive-information',
      number: '03',
      title: 'Sensitive Information',
      content: [
        'Information about religious practice, gender and menstrual cycles can be considered sensitive in some jurisdictions. We handle it with particular care.',
        'Your gender is stored with your account. Your worship records, journal entries and Menstrual Mode dates stay only on your device and are never transmitted to us.',
        'Menstrual Mode is a worship-tracking feature that pauses salah tracking. It is not a health or medical feature, and we do not collect or analyze menstrual health data.',
      ],
    },
    {
      id: 'how-we-use-data',
      number: '04',
      title: 'How We Use Your Information',
      content: [
        'To create, authenticate and secure your account, including signing you in with Google or your email and password.',
        'To personalize your experience, such as language and gender-specific features.',
        'To respond to support tickets and communicate with you about your request, including password reset messages.',
        'To protect the App and our services against fraud, abuse, spam and technical problems.',
        'To comply with legal obligations and enforce our Terms and Conditions.',
      ],
      notice:
        'We never use your worship logs, journal entries or reflections for advertising, profiling or any commercial purpose. They are not on our servers.',
    },
    {
      id: 'data-sharing',
      number: '05',
      title: 'Sharing & Third Parties',
      content: [
        'We do not sell, rent or trade your personal information, and we do not share it with advertisers or data brokers.',
        'We share limited information only in the following situations:',
      ],
      bullets: [
        'Service providers: Supabase hosts our authentication and account database, and processes your account information on our behalf under its own security and data-protection commitments.',
        'Google Sign-In: if you choose to sign in with Google, Google processes your sign-in under its own privacy policy.',
        'Legal reasons: we may disclose information if required by law, legal process or a valid government request, or to protect the rights, safety and security of our users and the App. Where legally permitted, we will notify you.',
        'Business changes: if the App is transferred to another owner, your account information may be transferred with it, subject to this Policy.',
      ],
      notice:
        'Sharing to WhatsApp Status or any other app only happens when you choose to share. See the section below.',
      subsections: [
        {
          subtitle: 'Sharing From the App (WhatsApp Status and Others)',
          paragraphs: [
            'The App lets you share progress cards, reports, duas and similar content to WhatsApp Status or other apps using your device’s share function. Sharing is always started by you.',
            'When you share, the content you chose leaves the App and is handled by the receiving app under its own terms and privacy policy. We do not receive a copy and we do not control what happens to it afterward. Please review what you share, as it may reveal details about your worship routine.',
          ],
        },
      ],
    },
    {
      id: 'local-storage',
      number: '06',
      title: 'Local Storage & Your Device',
      content: [
        'Because your ibadah data is stored only on your device, it is protected by your device’s own security. We recommend using a screen lock and keeping your device’s operating system up to date.',
        'We do not keep a backup of your local data. If you uninstall the App, clear its data, reset or lose your device, that data may be permanently lost. Your device’s own backup features, such as Google or Apple device backups, are managed by those providers under their own policies.',
        'Signing out or deleting your account does not by itself erase the data already stored on your device. You can remove it by clearing the App’s data or uninstalling the App.',
      ],
    },
    {
      id: 'security',
      number: '07',
      title: 'Data Security',
      content: [
        'Account data is transmitted over encrypted connections (TLS) and stored with our provider using encryption at rest and access controls.',
        'Passwords are stored only as salted hashes, which means we cannot read them.',
        'No method of transmission or storage is completely secure. We work to protect your account data, but we cannot guarantee absolute security. Please use a strong, unique password and tell us promptly if you suspect unauthorized access to your account.',
      ],
    },
    {
      id: 'retention-deletion',
      number: '08',
      title: 'Data Retention & Deletion',
      content: [
        'Account information is kept for as long as your account is active. You can delete your account at any time from the App settings, or by emailing amaal-tracker@neargrab.in from the email address linked to your account.',
        'When you delete your account, we delete or anonymize your account information from our systems within 30 days, except where we must keep limited information to meet legal obligations, resolve disputes or prevent fraud.',
        'Support emails are kept for as long as needed to resolve your request and for a reasonable period afterward in case of follow-up, then deleted. You may ask us to delete them sooner.',
        'Data stored on your device is controlled by you and is removed when you clear the App’s data or uninstall it.',
      ],
    },
    {
      id: 'user-rights',
      number: '09',
      title: 'Your Rights & Choices',
      content: [
        'Depending on where you live (for example under the GDPR, UK GDPR, CCPA/CPRA and similar laws), you may have the following rights regarding the personal data we hold about you:',
      ],
      bullets: [
        'Access: request a copy of the account information we hold about you.',
        'Correction: ask us to correct inaccurate or incomplete account information.',
        'Deletion: ask us to delete your account and associated data.',
        'Portability: receive your account information in a common, machine-readable format.',
        'Restriction and objection: ask us to limit or stop certain processing of your account data.',
        'Withdraw consent: where we rely on your consent, you may withdraw it at any time without affecting earlier processing.',
        'Complaint: lodge a complaint with your local data protection authority.',
      ],
      notice:
        'To exercise your rights, email amaal-tracker@neargrab.in. We may need to verify your identity and will respond within the time required by applicable law. We do not sell or share personal information for cross-context advertising, and we do not discriminate against you for exercising your rights. Data stored only on your device is already under your direct control.',
    },
    {
      id: 'international-transfers',
      number: '10',
      title: 'International Data Transfers',
      content: [
        'Our service provider may store and process your account information in data centers located outside your country of residence. Where required, we rely on appropriate safeguards, such as standard contractual clauses, to protect your information when it is transferred internationally.',
      ],
    },
    {
      id: 'children',
      number: '11',
      title: 'Children’s Privacy',
      content: [
        'Amaal Tracker is not directed to children under 13, and we do not knowingly collect personal information from children under 13. If your country sets a higher minimum age for consenting to the processing of personal data, you must meet that age or have your parent or guardian’s consent to create an account.',
        'If you believe a child has provided us with personal information without appropriate consent, contact us at amaal-tracker@neargrab.in and we will delete it promptly.',
      ],
    },
    {
      id: 'changes',
      number: '12',
      title: 'Changes to This Policy',
      content: [
        'We may update this Privacy Policy from time to time, for example if we add features or change how we handle data. We will update the “Last Updated” date above and, for material changes, notify you in the App or by email before they take effect.',
        'Continued use of the App after an update means you accept the revised Policy.',
      ],
    },
    {
      id: 'contact',
      number: '13',
      title: 'Contact Us',
      content: [
        'If you have questions, feedback or requests regarding this Privacy Policy or your personal data, reach out to us at:',
      ],
      contactEmail: 'amaal-tracker@neargrab.in',
      contactGithub: 'https://github.com/AbdulKadir-22/Amaal-Tracker',
    },
  ],
};

export const TERMS_CONDITIONS_DATA = {
  lastUpdated: 'December 12, 2026',
  effectiveDate: 'December 12, 2026',
  summary: [
    {
      title: 'Honoring Amanah',
      description:
        'A mutual covenant of ethical use, respectful conduct and responsible spiritual utility.',
      icon: 'Scale',
      badge: 'Ethical Core',
    },
    {
      title: 'Not a Source of Fatwa',
      description:
        'The App is a worship-tracking aid. Questions of Islamic ruling should be referred to qualified scholars.',
      icon: 'BookOpen',
      badge: 'Scholarly Deference',
    },
    {
      title: 'Your Data, Your Device',
      description:
        'Your ibadah data lives on your device. You are responsible for keeping your device and your data safe.',
      icon: 'HardDrive',
      badge: 'Your Responsibility',
    },
    {
      title: 'Account Stewardship',
      description:
        'Keep your sign-in details secure and provide accurate account information.',
      icon: 'Key',
      badge: 'Your Security',
    },
  ],
  sections: [
    {
      id: 'agreement',
      number: '01',
      title: 'Acceptance of Terms',
      content: [
        'By downloading, installing, accessing or using the Amaal Tracker mobile application and related services (“the Service”), you agree to be bound by these Terms and Conditions (“Terms”) and our Privacy Policy.',
        'If you do not agree to these Terms, please do not use the Service. The Service is operated by [Legal Entity / Developer Name].',
      ],
    },
    {
      id: 'eligibility-accounts',
      number: '02',
      title: 'Eligibility & Accounts',
      content: [
        'You must be at least 13 years old, or the minimum age required in your country to consent to the processing of personal data, to create an account. If you are below the age of majority where you live, you confirm that a parent or guardian has agreed to these Terms on your behalf.',
        'You agree to provide accurate information when creating your account, including your name, age and gender, and to keep it up to date.',
        'You are responsible for keeping your sign-in credentials and your device secure, and for all activity under your account. Contact us promptly if you suspect unauthorized use.',
        'You may delete your account at any time from the App settings or by contacting us.',
      ],
    },
    {
      id: 'nature-of-service',
      number: '03',
      title: 'The Service',
      content: [
        'Amaal Tracker provides tools for tracking salah, Qur’an recitation, dhikr, duas, fasting, daily habits and self-reflection, along with a journal, progress reports, reminders, Qibla direction, Ramadan features and sharing features.',
        'We may add, change or remove features, and update the App from time to time. We do not guarantee that any particular feature will always be available.',
      ],
    },
    {
      id: 'religious-disclaimer',
      number: '04',
      title: 'Religious Content & Accuracy Disclaimer',
      content: [
        'The App is a personal worship-tracking and educational aid. Its content, duas, reminders and features do not constitute a fatwa or binding religious ruling. Please consult qualified scholars of Islamic jurisprudence for personal religious questions.',
        'Prayer times, Hijri dates, fasting times and the Qibla direction are calculated using recognized methods and your device’s location and sensors. Accuracy can vary due to calculation method, regional sighting differences, device sensor quality and magnetic interference. Please verify times and direction with your local mosque or community when precision matters.',
        'Qur’an verses, hadith and adhkar are presented respectfully for remembrance and learning, and we do not claim ownership of them. Please verify important religious texts with authentic sources.',
      ],
    },
    {
      id: 'menstrual-mode',
      number: '05',
      title: 'Menstrual Mode',
      content: [
        'Menstrual Mode is an optional worship-tracking feature that pauses salah tracking so that it is not counted against your streak or completion. You turn it on and off yourself.',
        'It is not a medical or health tool, does not predict or diagnose anything, and is not a source of religious ruling. Please consult a qualified scholar for religious questions and a medical professional for health concerns.',
      ],
    },
    {
      id: 'your-data',
      number: '06',
      title: 'Your Data & Responsibility for Backups',
      content: [
        'The ibadah, journal, habit and other records you create in the App are yours. They are stored locally on your device, and we do not receive or hold a copy.',
        'Because we have no copy, we cannot recover lost data. Uninstalling the App, clearing its data, or losing or resetting your device may permanently erase your records. You are responsible for backing up your device if you wish to keep them.',
        'How we handle your account information is described in our Privacy Policy.',
      ],
    },
    {
      id: 'acceptable-use',
      number: '07',
      title: 'Acceptable Use',
      content: [
        'You agree to use the Service in good faith and in line with applicable law. You agree not to:',
      ],
      bullets: [
        'Reverse engineer, decompile or extract protected parts of the App or its services, except as permitted by applicable open-source licenses or by law.',
        'Attempt to attack, overload, probe or disrupt our servers, authentication or network, or bypass security measures.',
        'Access or attempt to access another person’s account or data.',
        'Impersonate any person or the Amaal Tracker team, or provide false account information.',
        'Use the Service, including sharing features and support channels, to distribute unlawful, harassing, hateful, obscene or blasphemous content.',
        'Use the Service for any commercial resale or unauthorized automated activity.',
      ],
    },
    {
      id: 'sharing-features',
      number: '08',
      title: 'Sharing Features',
      content: [
        'The App lets you share content, such as progress cards, reports or duas, to WhatsApp Status and other apps through your device’s share function. Sharing is optional and started by you.',
        'You are responsible for what you share and with whom. Shared content is handled by the receiving app under its own terms and privacy policy, and we do not control or receive it. Please consider your privacy before sharing details of your worship.',
      ],
    },
    {
      id: 'intellectual-property',
      number: '09',
      title: 'Intellectual Property & Open Source',
      content: [
        'The Amaal Tracker name, logo, visual branding, illustrations and user interface designs belong to the project’s owners and contributors, and may not be used without permission.',
        'Parts of the codebase are published as open source on GitHub under the license stated in the repository. Your use of that code is governed by that license. If you contribute code, documentation or translations, you grant the project a non-exclusive, worldwide, royalty-free license to use and distribute your contribution as part of the project.',
      ],
    },
    {
      id: 'third-party-services',
      number: '10',
      title: 'Third-Party Services',
      content: [
        'The Service relies on third parties, including Google Sign-In, our authentication and database provider (Supabase), app stores, and apps you share to, such as WhatsApp. These services are governed by their own terms and privacy policies, and we are not responsible for their availability or conduct.',
      ],
    },
    {
      id: 'notifications-availability',
      number: '11',
      title: 'Reminders & Availability',
      content: [
        'Reminders depend on your device. Battery optimization, power-saving modes, notification settings, permission changes and operating system restrictions may delay or block them. Please do not rely solely on the App for time-sensitive obligations such as prayer.',
        'We aim to keep the Service reliable, but we do not guarantee uninterrupted or error-free operation.',
      ],
    },
    {
      id: 'suspension-termination',
      number: '12',
      title: 'Suspension & Termination',
      content: [
        'You may stop using the Service at any time. We may suspend or terminate your account if you seriously or repeatedly breach these Terms, abuse the Service, or put its security at risk, or if required by law.',
        'On termination, your right to use the account ends. Provisions that by their nature should survive, such as disclaimers, limitation of liability and governing law, will remain in effect.',
      ],
    },
    {
      id: 'disclaimer-warranties',
      number: '13',
      title: 'Disclaimer of Warranties',
      content: [
        'The Service is provided “as is” and “as available”, without warranties of any kind, whether express or implied, including merchantability, fitness for a particular purpose, accuracy and non-infringement, to the fullest extent permitted by law.',
      ],
    },
    {
      id: 'limitation-liability',
      number: '14',
      title: 'Limitation of Liability',
      content: [
        'To the fullest extent permitted by law, Amaal Tracker, its owners, contributors and affiliates are not liable for any indirect, incidental, special, consequential or punitive damages, or for loss of data, arising from your use of or inability to use the Service, including loss of locally stored records.',
        'Nothing in these Terms excludes or limits liability that cannot be excluded or limited under applicable law, including your statutory consumer rights.',
      ],
    },
    {
      id: 'governing-law',
      number: '15',
      title: 'Governing Law',
      content: [
        'These Terms are governed by the laws of [Country / State], without regard to conflict-of-law rules. Subject to any mandatory consumer protections in your country of residence, the courts of [Country / State] have jurisdiction over disputes arising from these Terms.',
      ],
    },
    {
      id: 'changes-contact',
      number: '16',
      title: 'Changes to Terms & Contact',
      content: [
        'We may update these Terms from time to time. We will update the “Last Updated” date above and, for material changes, notify you in the App or by email before they take effect. Continued use of the Service after an update means you accept the revised Terms.',
        'For questions about these Terms, contact us at:',
      ],
      contactEmail: 'amaal-tracker@neargrab.in',
      contactGithub: 'https://github.com/AbdulKadir-22/Amaal-Tracker',
    },
  ],
};