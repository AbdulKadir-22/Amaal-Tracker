import '../models/nafl_prayer_model.dart';

const int kNaflCatalogVersion = 1;

final List<NaflPrayerModel> kNaflCatalogSeed = [
  // 1. Tahajjud
  const NaflPrayerModel(
    id: 'tahajjud',
    name: 'Tahajjud',
    shortDescription:
        'Night prayer, a great opportunity for closeness to Allah.',
    iconKey: 'tahajjud',
    recommendationLabel: '★ Highly Recommended',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Last third of the night',
    bestTimeExample: 'e.g. 1:00 AM - before Fajr',
    rakatLabel: '2+',
    minRakat: 2,
    maxRakat: 20,
    defaultRakat: 4,
    rakatStep: 2,
    virtuesText: 'A means of closeness to Allah and high reward.',
    scholarlyNote:
        'Tahajjud is a voluntary night prayer. It is highly recommended and greatly loved by Allah. The exact number of rakats is flexible. You can pray 2, 4, 6, 8 or more, according to your ability.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Make intention (Niyyah)","subtitle":"In your heart, for Tahajjud prayer."},{"stepNumber":2,"title":"Pray in sets of 2 rakats","subtitle":"Just like regular rakats (Qiyam, Ruku, Sujood)."},{"stepNumber":3,"title":"You can pray as many rakats as you are able.","subtitle":"End with Witr if you wish (as per your school of thought)."},{"stepNumber":4,"title":"Make dua","subtitle":"This is a special time when dua is easily accepted."}]',
    fullGuide:
        'Tahajjud is prayed during the night after waking up from sleep. It is recommended to perform wudu carefully, start with two light rakats, and then pray in sets of two rakats according to one\'s stamina. Prolonging the recitation, bowing, and prostration is virtuous. Conclude the night with Witr prayer if not performed earlier.',
    sortOrder: 1,
  ),

  // 2. Duha (Chasht)
  const NaflPrayerModel(
    id: 'duha',
    name: 'Duha (Chasht)',
    shortDescription: 'Morning voluntary prayer.',
    iconKey: 'duha',
    recommendationLabel: 'Recommended',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'After sunrise (15-30 min)',
    bestTimeExample: 'Mid-morning until before Dhuhr',
    rakatLabel: '2-12',
    minRakat: 2,
    maxRakat: 12,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Serves as gratitude and charity for all joints of the body.',
    scholarlyNote:
        'Duha prayer begins approximately 15 to 20 minutes after sunrise when the sun has clearly risen and ends just before zenith (Zawal). The minimum is two rakats, and it can be prayed in sets of two up to 8 or 12 rakats.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Make intention","subtitle":"In your heart, intend voluntary Duha prayer."},{"stepNumber":2,"title":"Pray in sets of 2 rakats","subtitle":"Recite Surah Al-Fatihah and another portion of the Quran."},{"stepNumber":3,"title":"Perform Ruku and Sujood with serenity","subtitle":"Maintain tranquility in each position."},{"stepNumber":4,"title":"Make personal supplication","subtitle":"Ask Allah for barakah, guidance, and provision."}]',
    fullGuide:
        'Duha prayer is an emphasized voluntary prayer of the morning. It is praised in authentic narrations as fulfilling the daily charity due upon each joint of the body. Pray in sets of two rakats at any time from sunrise height until midday.',
    sortOrder: 2,
  ),

  // 3. Tahiyyat al-Masjid
  const NaflPrayerModel(
    id: 'tahiyyat_al_masjid',
    name: 'Tahiyyat al-Masjid',
    shortDescription: '2 Rakat when entering a mosque.',
    iconKey: 'tahiyyat_al_masjid',
    recommendationLabel: 'Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Upon entering the mosque',
    bestTimeExample: 'Before sitting down',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Honors the house of Allah upon arrival.',
    scholarlyNote:
        'It is an established Sunnah to pray two rakats upon entering the masjid before sitting down, showing reverence to the place dedicated to the worship of Allah.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Enter with the right foot","subtitle":"Recite the entrance supplication for the masjid."},{"stepNumber":2,"title":"Make intention for Tahiyyat al-Masjid","subtitle":"Intend two rakats greeting the mosque."},{"stepNumber":3,"title":"Pray 2 regular rakats","subtitle":"Perform standard recitation, ruku, and sujood."},{"stepNumber":4,"title":"Complete with Salam","subtitle":"You may now sit down for remembrance, study, or waiting for fard."}]',
    fullGuide:
        'Whenever one enters the mosque and wishes to sit, it is recommended to first pray two rakats. If the obligatory prayer congregation has already commenced, one joins the congregation directly.',
    sortOrder: 3,
  ),

  // 4. Istikhara
  const NaflPrayerModel(
    id: 'istikhara',
    name: 'Istikhara',
    shortDescription: 'Prayer for guidance in decisions.',
    iconKey: 'istikhara',
    recommendationLabel: 'Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Any time',
    bestTimeExample: '(except forbidden times)',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Seeking Allah\'s guidance and blessings in matters of choice.',
    scholarlyNote:
        'Istikhara is prayed when one is contemplating a permissible decision. Pray two voluntary rakats, then recite the specific Istikhara supplication asking Allah to facilitate the matter if it brings goodness or avert it if harmful.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Formulate your matter","subtitle":"Identify the permissible decision you seek guidance on."},{"stepNumber":2,"title":"Pray 2 rakats","subtitle":"Offer two voluntary rakats with sincere contemplation."},{"stepNumber":3,"title":"Recite Du\'a al-Istikhara","subtitle":"Recite the transmitted supplication with trust in Allah."},{"stepNumber":4,"title":"Proceed with your decision","subtitle":"Move forward with clarity and contentment with Allah\'s decree."}]',
    fullGuide:
        'Salat al-Istikhara teaches the believer to place trust in Allah regarding future affairs. After the two rakats and supplication, proceed with faith; Allah will open the way toward what is best for your religion and life.',
    sortOrder: 4,
  ),

  // 5. Tawbah
  const NaflPrayerModel(
    id: 'tawbah',
    name: 'Tawbah',
    shortDescription: 'Prayer seeking forgiveness.',
    iconKey: 'tawbah',
    recommendationLabel: 'Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Any time',
    bestTimeExample: '(except forbidden times)',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'A direct doorway to repentance and divine mercy.',
    scholarlyNote:
        'When a person commits a slip and regrets it, performing ritual purification, praying two rakats in devotion, and asking Allah for forgiveness is a noble Sunnah.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Perform thorough wudu","subtitle":"Purify yourself with consciousness of repentance."},{"stepNumber":2,"title":"Pray 2 rakats attentively","subtitle":"Focus your heart entirely on seeking Allah\'s pardon."},{"stepNumber":3,"title":"Conclude with Salam","subtitle":"Finish the prayer in humble devotion."},{"stepNumber":4,"title":"Sincere Istighfar","subtitle":"Repent from the heart, resolve not to return, and seek forgiveness."}]',
    fullGuide:
        'Salat al-Tawbah combines physical purification, prayer, and heart repentance. The conditions of repentance include regret, stopping the wrong, resolving not to repeat it, and restoring any violated rights of people.',
    sortOrder: 5,
  ),

  // 6. Salat al-Hajat
  const NaflPrayerModel(
    id: 'hajat',
    name: 'Salat al-Hajat',
    shortDescription: 'Prayer for a need or personal request.',
    iconKey: 'hajat',
    recommendationLabel: 'Recommended',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Any time',
    bestTimeExample: '(except forbidden times)',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Humbly petitioning Allah for relief and assistance.',
    scholarlyNote:
        'When in need of help in religious or worldly matters, performing ablution, praying two voluntary rakats, praising Allah, sending blessings upon the Prophet ﷺ, and asking for one\'s need is widely recommended by scholars.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Perform wudu properly","subtitle":"Prepare body and heart for petitioning the Creator."},{"stepNumber":2,"title":"Pray 2 rakats","subtitle":"Offer two voluntary rakats with reverence."},{"stepNumber":3,"title":"Praise Allah and send blessings","subtitle":"Praise Allah with exalted attributes and send peace upon the Messenger."},{"stepNumber":4,"title":"Present your need","subtitle":"Supplicate with humility, conviction, and patience."}]',
    fullGuide:
        'Turning to Allah through prayer during times of need reinforces reliance upon Him alone. Express your vulnerability and trust that Allah answers in the timing and manner most beneficial for your soul.',
    sortOrder: 6,
  ),

  // 7. Qiyam al-Layl
  const NaflPrayerModel(
    id: 'qiyam_al_layl',
    name: 'Qiyam al-Layl',
    shortDescription: 'Voluntary night prayer (broader than Tahajjud).',
    iconKey: 'qiyam_al_layl',
    recommendationLabel: 'Highly Recommended',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Night time',
    bestTimeExample: 'Between Isha and Fajr',
    rakatLabel: '2+',
    minRakat: 2,
    maxRakat: 20,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'The steadfast tradition of the righteous before us.',
    scholarlyNote:
        'Qiyam al-Layl refers to any voluntary prayer offered during the night between Isha and Fajr. While Tahajjud specifically involves waking up from sleep, Qiyam is broader and can be prayed before or after sleeping.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Set intention for night prayer","subtitle":"Intend Qiyam al-Layl for the pleasure of Allah."},{"stepNumber":2,"title":"Pray in sets of 2 rakats","subtitle":"Recite Quran reflectively, elongating standing and bowing."},{"stepNumber":3,"title":"Pace according to ability","subtitle":"Consistent smaller rakats are more beloved than burdensome excess."},{"stepNumber":4,"title":"Seal with Witr","subtitle":"Conclude the night worship with the odd Witr prayer."}]',
    fullGuide:
        'Night prayer brings peace to the heart and illuminates the path of spirituality. Recite what is easy of the Quran, maintain presence of mind, and savor the tranquility of the quiet hours.',
    sortOrder: 7,
  ),

  // 8. Salat al-Tasbih
  const NaflPrayerModel(
    id: 'tasbih',
    name: 'Salat al-Tasbih',
    shortDescription: 'Prayer of glorification.',
    iconKey: 'tasbih',
    recommendationLabel: 'Special Virtues',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'Any time',
    bestTimeExample: 'Day or night (except forbidden times)',
    rakatLabel: '4',
    minRakat: 4,
    maxRakat: 4,
    defaultRakat: 4,
    rakatStep: 4,
    virtuesText: 'Features 300 repetitions of the glorious tasbeeh.',
    scholarlyNote:
        'Salat al-Tasbih is a four-rakat voluntary prayer with a specialized sequence of 75 tasbeeh phrases per rakat. Scholars discuss its transmission; many consider it permissible and meritorious to practice occasionally.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"The Tasbeeh Formula","subtitle":"Subhanallah, walhamdulillah, wa la ilaha illallah, wallahu akbar."},{"stepNumber":2,"title":"First 15 tasbeehs","subtitle":"Recite 15 times after opening thowrah and recitation."},{"stepNumber":3,"title":"10 in each posture","subtitle":"Recite 10 in Ruku, 10 standing, 10 first Sujood, 10 sitting, 10 second Sujood, 10 before standing."},{"stepNumber":4,"title":"Repeat across 4 rakats","subtitle":"Complete 75 tasbeehs per rakat, totaling 300 for the prayer."}]',
    fullGuide:
        'Salat al-Tasbih can be prayed in 4 continuous rakats with one salam or two sets of two. The formula is recited in each position carefully, allowing one\'s tongue and heart to glorify Allah persistently.',
    sortOrder: 8,
  ),

  // 9. Salat al-Istisqa
  const NaflPrayerModel(
    id: 'istisqa',
    name: 'Salat al-Istisqa',
    shortDescription: 'Prayer for rain.',
    iconKey: 'istisqa',
    recommendationLabel: 'Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'During drought or when needed',
    bestTimeExample: 'Morning hours',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'A communal act of humility, repentance, and hope in rain.',
    scholarlyNote:
        'Salat al-Istisqa is an established Sunnah offered during water scarcity. It consists of two rakats prayed in humble demeanor, followed by a sermon and fervent prayer for rainfall.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Prepare in humility","subtitle":"Adopt modesty, engage in fasting, charity, and repentance."},{"stepNumber":2,"title":"Pray 2 rakats","subtitle":"Pray two rakats similar to the Eid prayer in congregation or individually."},{"stepNumber":3,"title":"Listen to the Khutbah / Dua","subtitle":"Follow the imam\'s supplication asking for beneficial rain."},{"stepNumber":4,"title":"Turn outer cloak / Hands raised","subtitle":"Turn mantle or hands upward as a symbol of transformation from hardship to relief."}]',
    fullGuide:
        'Istisqa emphasizes returning to Allah with sincere repentance, recognizing that blessings descend when hearts soften. Pray for beneficial rain that brings life to lands and people.',
    sortOrder: 9,
  ),

  // 10. Salat al-Kusuf
  const NaflPrayerModel(
    id: 'kusuf',
    name: 'Salat al-Kusuf',
    shortDescription: 'Prayer during solar eclipse.',
    iconKey: 'kusuf',
    recommendationLabel: 'Confirmed Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'During eclipse',
    bestTimeExample: 'From eclipse start until daylight clears',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Remembering Allah\'s supreme control over the cosmos.',
    scholarlyNote:
        'The Prophet ﷺ prayed during a solar eclipse with prolonged recitation, two bowings (ruku), and two prostrations in each of the two rakats. The eclipse is a cosmic sign prompting awe of Allah.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Commence at eclipse onset","subtitle":"Make intention as the solar eclipse begins."},{"stepNumber":2,"title":"Two ruku in first rakat","subtitle":"Recite, perform long ruku, rise and recite again, then perform second ruku."},{"stepNumber":3,"title":"Perform Sujood","subtitle":"Prostrate with lengthy glorification."},{"stepNumber":4,"title":"Repeat for second rakat","subtitle":"Continue until the eclipse passes, followed by remembrance and charity."}]',
    fullGuide:
        'Salat al-Kusuf reminds humanity that the sun and moon do not eclipse for anyone\'s life or death, but are signs among the signs of Allah. Spend the eclipse period in prayer, dua, and giving charity.',
    sortOrder: 10,
  ),

  // 11. Salat al-Khusuf
  const NaflPrayerModel(
    id: 'khusuf',
    name: 'Salat al-Khusuf',
    shortDescription: 'Prayer during lunar eclipse.',
    iconKey: 'khusuf',
    recommendationLabel: 'Sunnah',
    categoryLabel: 'Nafl Prayer',
    bestTimeTitle: 'During eclipse',
    bestTimeExample: 'From lunar eclipse start until clarity',
    rakatLabel: '2',
    minRakat: 2,
    maxRakat: 2,
    defaultRakat: 2,
    rakatStep: 2,
    virtuesText: 'Turning to prayer, takbir, and istighfar during lunar eclipses.',
    scholarlyNote:
        'Offered when the moon undergoes an eclipse. Scholars recommend praying two rakats in congregation or at home, supplicating until the moon emerges from the shadow.',
    howToPrayJson:
        '[{"stepNumber":1,"title":"Begin when eclipse is observed","subtitle":"Intend prayer for the lunar eclipse."},{"stepNumber":2,"title":"Pray 2 rakats","subtitle":"Perform with quiet or audible recitation as customary in voluntary prayers."},{"stepNumber":3,"title":"Lengthy bowings and prostrations","subtitle":"Extend worship in reverence of the Creator of the heavens."},{"stepNumber":4,"title":"Dua and charity","subtitle":"Supplicate for forgiveness and safety until the eclipse clears."}]',
    fullGuide:
        'When the moon is veiled in eclipse, believers turn to mosque and prayer mat, seeking Allah\'s protection and reflecting upon the ultimate day when celestial bodies are altered.',
    sortOrder: 11,
  ),
];
