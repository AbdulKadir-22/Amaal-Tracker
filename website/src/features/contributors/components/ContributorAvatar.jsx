export function ContributorAvatar({ id, className = 'w-16 h-16' }) {
  // Renders authentic vector portraits matching Screenshot 3
  switch (id) {
    case 'alfisha':
      // Sister with dark hijab
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#E8F1EC" />
          <path d="M22 45 C22 22, 78 22, 78 45 C78 72, 74 88, 50 96 C26 88, 22 72, 22 45 Z" fill="#1C382B" />
          <ellipse cx="50" cy="54" rx="16" ry="19" fill="#FADBC8" />
          <circle cx="44" cy="52" r="2" fill="#203328" />
          <circle cx="56" cy="52" r="2" fill="#203328" />
          <path d="M41 48 Q44 46 47 48" stroke="#203328" strokeWidth="1.2" fill="none" />
          <path d="M53 48 Q56 46 59 48" stroke="#203328" strokeWidth="1.2" fill="none" />
          <path d="M34 58 C34 58, 50 63, 66 58 C66 76, 50 86, 34 82 Z" fill="#152B21" />
          <path d="M15 100 C15 78, 85 78, 85 100 Z" fill="#1C382B" />
        </svg>
      );

    case 'main-dev':
      // Male App Developer with dark hair & beard
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#EBF2ED" />
          <path d="M18 100 C18 75, 82 75, 82 100 Z" fill="#106A46" />
          <rect x="44" y="65" width="12" height="15" fill="#E8BFA8" />
          <ellipse cx="50" cy="48" rx="18" ry="20" fill="#F5CFB8" />
          <path d="M30 42 C30 22, 70 22, 70 42 C70 32, 60 26, 50 26 C40 26, 30 32, 30 42 Z" fill="#1B1C1E" />
          <path d="M34 48 C34 66, 66 66, 66 48 C66 68, 50 74, 34 48 Z" fill="#1B1C1E" />
          <circle cx="43" cy="45" r="2.2" fill="#1B1C1E" />
          <circle cx="57" cy="45" r="2.2" fill="#1B1C1E" />
          <path d="M46 56 Q50 58 54 56" stroke="#C98B6D" strokeWidth="1.5" fill="none" />
        </svg>
      );

    case 'scholar':
      // Islamic scholar with white prayer cap (kufi) & gray-tinted beard
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#F4EFE6" />
          <path d="M18 100 C18 76, 82 76, 82 100 Z" fill="#244535" />
          <rect x="44" y="65" width="12" height="15" fill="#E5BEA6" />
          <ellipse cx="50" cy="50" rx="18" ry="19" fill="#F2CBB3" />
          <path d="M32 40 C32 20, 68 20, 68 40 Z" fill="#FFFFFF" stroke="#D3DAD5" strokeWidth="1.5" />
          <path d="M32 48 C32 74, 68 74, 68 48 C68 78, 50 82, 32 48 Z" fill="#424744" />
          <circle cx="43" cy="45" r="2" fill="#222" />
          <circle cx="57" cy="45" r="2" fill="#222" />
          <path d="M41 41 Q44 39 47 41" stroke="#333" strokeWidth="1.2" fill="none" />
          <path d="M53 41 Q56 39 59 41" stroke="#333" strokeWidth="1.2" fill="none" />
        </svg>
      );

    case 'researcher':
      // Sister with warm terracotta/brown hijab
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#F9EFE7" />
          <path d="M22 45 C22 20, 78 20, 78 45 C78 72, 72 88, 50 96 C28 88, 22 72, 22 45 Z" fill="#C27A52" />
          <ellipse cx="50" cy="52" rx="16" ry="18" fill="#FBD8C3" />
          <path d="M32 66 C32 66, 50 72, 68 66 C68 90, 50 95, 32 90 Z" fill="#A8613A" />
          <circle cx="44" cy="49" r="2" fill="#2E1C14" />
          <circle cx="56" cy="49" r="2" fill="#2E1C14" />
          <path d="M46 58 Q50 61 54 58" stroke="#A8613A" strokeWidth="1.5" fill="none" />
          <path d="M15 100 C15 80, 85 80, 85 100 Z" fill="#A8613A" />
        </svg>
      );

    case 'backend-dev':
      // Male Backend Dev with glasses
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#E8EEF5" />
          <path d="M18 100 C18 76, 82 76, 82 100 Z" fill="#1C3F5E" />
          <rect x="44" y="65" width="12" height="15" fill="#F7D0BA" />
          <ellipse cx="50" cy="48" rx="18" ry="20" fill="#F7D0BA" />
          <path d="M31 38 C31 22, 69 22, 69 38 C69 26, 58 22, 50 22 C42 22, 31 26, 31 38 Z" fill="#2B2625" />
          <rect x="38" y="42" width="10" height="8" rx="2" fill="none" stroke="#222" strokeWidth="1.8" />
          <rect x="52" y="42" width="10" height="8" rx="2" fill="none" stroke="#222" strokeWidth="1.8" />
          <line x1="48" y1="46" x2="52" y2="46" stroke="#222" strokeWidth="1.8" />
          <circle cx="43" cy="46" r="1.8" fill="#222" />
          <circle cx="57" cy="46" r="1.8" fill="#222" />
          <path d="M46 56 Q50 59 54 56" stroke="#B87A5B" strokeWidth="1.5" fill="none" />
        </svg>
      );

    case 'qa-tester':
      // Sister with dark teal hijab
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#E6F2F0" />
          <path d="M22 44 C22 21, 78 21, 78 44 C78 72, 72 88, 50 96 C28 88, 22 72, 22 44 Z" fill="#154A47" />
          <ellipse cx="50" cy="52" rx="16" ry="18" fill="#FADBC7" />
          <circle cx="44" cy="50" r="2" fill="#132B29" />
          <circle cx="56" cy="50" r="2" fill="#132B29" />
          <path d="M46 58 Q50 61 54 58" stroke="#B87A5B" strokeWidth="1.5" fill="none" />
          <path d="M15 100 C15 80, 85 80, 85 100 Z" fill="#103B38" />
        </svg>
      );

    case 'community':
      // Sister with dark green hijab
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#EAF3EE" />
          <path d="M22 45 C22 22, 78 22, 78 45 C78 72, 72 88, 50 96 C28 88, 22 72, 22 45 Z" fill="#173B2C" />
          <ellipse cx="50" cy="52" rx="16" ry="18" fill="#F8D3BD" />
          <circle cx="44" cy="50" r="2" fill="#132B20" />
          <circle cx="56" cy="50" r="2" fill="#132B20" />
          <path d="M45 58 Q50 62 55 58" stroke="#B87A5B" strokeWidth="1.5" fill="none" />
          <path d="M15 100 C15 80, 85 80, 85 100 Z" fill="#112C21" />
        </svg>
      );

    case 'advisor':
    default:
      // Advisor brother with dark hair & collar
      return (
        <svg viewBox="0 0 100 100" className={`rounded-full overflow-hidden ${className}`}>
          <circle cx="50" cy="50" r="50" fill="#EDEFF2" />
          <path d="M18 100 C18 76, 82 76, 82 100 Z" fill="#202A36" />
          <ellipse cx="50" cy="48" rx="18" ry="20" fill="#F4CCA8" />
          <path d="M30 40 C30 20, 70 20, 70 40 C70 28, 60 22, 50 22 C40 22, 30 28, 30 40 Z" fill="#1F2326" />
          <circle cx="43" cy="46" r="2" fill="#1F2326" />
          <circle cx="57" cy="46" r="2" fill="#1F2326" />
          <path d="M46 56 Q50 59 54 56" stroke="#9E6E50" strokeWidth="1.5" fill="none" />
        </svg>
      );
  }
}

export default ContributorAvatar;
