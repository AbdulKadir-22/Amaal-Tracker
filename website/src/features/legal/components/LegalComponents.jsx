import {
  ShieldCheck,
  HardDrive,
  Lock,
  UserCheck,
  Scale,
  BookOpen,
  Key,
  HeartHandshake,
  CheckCircle2,
  AlertCircle,
  FileText,
  Mail,
  ArrowRight,
} from 'lucide-react';

const ICON_MAP = {
  HardDrive,
  ShieldCheck,
  Lock,
  UserCheck,
  Scale,
  BookOpen,
  Key,
  HeartHandshake,
  FileText,
};

export function LegalHero({
  badge,
  title,
  highlight,
  description,
  lastUpdated,
  effectiveDate,
}) {
  return (
    <section className="relative pt-32 pb-16 md:pt-40 md:pb-20 overflow-hidden bg-gradient-to-b from-[#EBF5EF] via-[#F4F9F6] to-[#FAF9F5] border-b border-[#E3EDE6]">
      {/* Subtle Islamic Arch & Atmospheric Glow */}
      <div className="absolute inset-0 pointer-events-none">
        <div className="absolute top-0 left-1/2 -translate-x-1/2 w-[700px] h-[350px] bg-[#E5A93C]/15 rounded-full blur-[110px]" />
        <div className="absolute -top-28 right-10 w-96 h-96 bg-[#106A46]/10 rounded-full blur-[100px]" />
        <div className="absolute bottom-0 inset-x-0 h-px bg-gradient-to-r from-transparent via-[#E5A93C]/40 to-transparent" />
      </div>

      <div className="relative max-w-5xl mx-auto px-4 sm:px-6 lg:px-8 text-center">
        {/* Islamic Decorative Motif Badge */}
        <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-white/90 border border-[#D5E3DB] shadow-sm mb-6 backdrop-blur-md">
          <span className="w-2 h-2 rounded-full bg-[#E5A93C] animate-pulse" />
          <span className="text-xs font-bold tracking-wider text-[#0D4E33] uppercase">
            {badge}
          </span>
        </div>

        {/* Title */}
        <h1 className="font-serif-title text-3xl sm:text-4xl md:text-5xl lg:text-6xl font-bold text-[#08291B] tracking-tight leading-tight">
          {title} <span className="text-[#C58316] italic">{highlight}</span>
        </h1>

        <p className="mt-5 max-w-2xl mx-auto text-sm sm:text-base md:text-lg text-[#3E5C4E] leading-relaxed font-sans">
          {description}
        </p>

        {/* Timestamp metadata */}
        <div className="mt-8 inline-flex flex-wrap items-center justify-center gap-4 text-xs text-[#4F6C5E] border border-[#DCE8E0] bg-white/80 backdrop-blur-md px-5 py-2.5 rounded-2xl shadow-xs">
          <div className="flex items-center gap-1.5">
            <span className="text-[#0D4E33] font-semibold">Last Updated:</span>
            <span className="text-[#133324] font-medium">{lastUpdated}</span>
          </div>
          <span className="hidden sm:inline text-[#A2B8AC]">•</span>
          <div className="flex items-center gap-1.5">
            <span className="text-[#0D4E33] font-semibold">Effective Date:</span>
            <span className="text-[#133324] font-medium">{effectiveDate}</span>
          </div>
        </div>
      </div>
    </section>
  );
}

export function LegalSummaryCards({ items }) {
  return (
    <section className="relative -mt-8 z-10 max-w-5xl mx-auto px-4 sm:px-6 lg:px-8">
      <div className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        {items.map((item, idx) => {
          const IconComp = ICON_MAP[item.icon] || ShieldCheck;
          return (
            <div
              key={idx}
              className="group relative rounded-2xl p-5 bg-white border border-[#E3ECE6] hover:border-[#E5A93C]/70 shadow-sm hover:shadow-lg transition-all duration-300 flex flex-col justify-between"
            >
              <div>
                <div className="flex items-center justify-between mb-3">
                  <div className="w-10 h-10 rounded-xl bg-[#EAF5EF] border border-[#D2E4DA] flex items-center justify-center text-[#0D4E33] group-hover:bg-[#DEF0E5] group-hover:scale-105 transition-all">
                    <IconComp className="w-5 h-5 text-[#0D4E33]" />
                  </div>
                  <span className="text-[11px] font-bold text-[#A86E12] bg-[#FDF5E6] border border-[#F6CE74]/60 px-2.5 py-0.5 rounded-full">
                    {item.badge}
                  </span>
                </div>
                <h3 className="font-serif-title text-base font-bold text-[#0D3624] group-hover:text-[#0D4E33] transition-colors">
                  {item.title}
                </h3>
                <p className="mt-2 text-xs text-[#526F60] leading-relaxed font-sans">
                  {item.description}
                </p>
              </div>
            </div>
          );
        })}
      </div>
    </section>
  );
}

export function LegalTableOfContents({ sections, activeSection, onSelectSection }) {
  return (
    <div className="sticky top-28 rounded-2xl p-5 bg-white border border-[#E1ECE5] shadow-sm backdrop-blur-md">
      <div className="flex items-center gap-2 mb-4 pb-3 border-b border-[#E7EFEA]">
        <FileText className="w-4 h-4 text-[#C58316]" />
        <h3 className="font-serif-title text-xs font-bold text-[#0D3624] tracking-wider uppercase">
          Table of Contents
        </h3>
      </div>
      <nav className="space-y-1.5" aria-label="Table of Contents">
        {sections.map((section) => {
          const isActive = activeSection === section.id;
          return (
            <button
              key={section.id}
              type="button"
              onClick={() => onSelectSection(section.id)}
              className={`w-full text-left px-3 py-2.5 rounded-xl text-xs font-sans transition-all flex items-center justify-between cursor-pointer ${
                isActive
                  ? 'bg-[#EBF5EF] text-[#0D4E33] font-bold border-l-3 border-[#C58316] pl-2.5 shadow-xs'
                  : 'text-[#4A685B] hover:text-[#08291B] hover:bg-[#F4F9F6]'
              }`}
            >
              <div className="flex items-center gap-2 truncate">
                <span className="text-[10px] text-[#6E8F80] font-mono font-semibold">
                  {section.number}
                </span>
                <span className="truncate">{section.title}</span>
              </div>
              <ArrowRight
                className={`w-3 h-3 flex-shrink-0 transition-transform ${
                  isActive ? 'opacity-100 translate-x-0.5 text-[#C58316]' : 'opacity-0'
                }`}
              />
            </button>
          );
        })}
      </nav>
    </div>
  );
}

export function LegalSectionCard({ section }) {
  return (
    <section
      id={section.id}
      className="scroll-mt-28 rounded-3xl p-6 sm:p-8 bg-white border border-[#E3ECE6] hover:border-[#CCDED4] transition-all shadow-xs relative overflow-hidden"
    >
      <div className="flex items-center gap-3 mb-4">
        <span className="px-2.5 py-1 rounded-lg bg-[#EAF5EF] text-[#0D4E33] font-mono text-xs font-bold border border-[#D1E4D9]">
          {section.number}
        </span>
        <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#08291B] tracking-tight">
          {section.title}
        </h2>
      </div>

      {/* Main Paragraphs */}
      {section.content && section.content.length > 0 && (
        <div className="space-y-3.5 text-sm sm:text-[15px] text-[#2F4A3D] leading-relaxed font-sans">
          {section.content.map((p, idx) => (
            <p key={idx}>{p}</p>
          ))}
        </div>
      )}

      {/* Subsections if any */}
      {section.subsections && section.subsections.length > 0 && (
        <div className="mt-6 space-y-4">
          {section.subsections.map((sub, sIdx) => (
            <div
              key={sIdx}
              className="p-4 sm:p-5 rounded-2xl bg-[#F6FAF7] border border-[#E3EDE6]"
            >
              <h3 className="font-serif-title text-base font-bold text-[#0D4E33] mb-2">
                {sub.subtitle}
              </h3>
              <div className="space-y-2 text-xs sm:text-sm text-[#446254] leading-relaxed font-sans">
                {sub.paragraphs.map((p, pIdx) => (
                  <p key={pIdx}>{p}</p>
                ))}
              </div>
            </div>
          ))}
        </div>
      )}

      {/* Bullet points if any */}
      {section.bullets && section.bullets.length > 0 && (
        <div className="mt-5 space-y-2.5">
          {section.bullets.map((b, bIdx) => (
            <div
              key={bIdx}
              className="flex items-start gap-3 p-3.5 rounded-xl bg-[#F8FBF9] border border-[#E5EFE8]"
            >
              <CheckCircle2 className="w-4 h-4 text-[#C58316] flex-shrink-0 mt-0.5" />
              <span className="text-xs sm:text-sm text-[#2F4A3D] leading-relaxed font-sans">
                {b}
              </span>
            </div>
          ))}
        </div>
      )}

      {/* Special Callout Notice */}
      {section.notice && (
        <div className="mt-5 flex items-start gap-3 p-4 rounded-2xl bg-[#FFF9EC] border border-[#F6CE74] text-[#2F4A3D] text-xs sm:text-sm">
          <AlertCircle className="w-5 h-5 text-[#C58316] flex-shrink-0 mt-0.5" />
          <div className="leading-relaxed">
            <strong className="text-[#9A640F] font-bold">Important Principle: </strong>
            <span>{section.notice}</span>
          </div>
        </div>
      )}

      {/* Contact box for final section */}
      {(section.contactEmail || section.contactGithub) && (
        <div className="mt-6 flex flex-wrap items-center gap-3 pt-5 border-t border-[#EAEFEA]">
          {section.contactEmail && (
            <a
              href={`mailto:${section.contactEmail}`}
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-[#0D4E33] hover:bg-[#156644] text-white text-xs font-semibold shadow-sm transition-colors cursor-pointer"
            >
              <Mail className="w-3.5 h-3.5 text-[#F6CE74]" />
              <span>{section.contactEmail}</span>
            </a>
          )}
          {section.contactGithub && (
            <a
              href={section.contactGithub}
              target="_blank"
              rel="noopener noreferrer"
              className="inline-flex items-center gap-2 px-4 py-2 rounded-xl bg-[#EBF5EF] hover:bg-[#DEF0E5] text-[#0D4E33] text-xs font-bold border border-[#D1E4D9] transition-colors cursor-pointer"
            >
              <span>View GitHub Repository</span>
              <ArrowRight className="w-3 h-3 text-[#C58316]" />
            </a>
          )}
        </div>
      )}
    </section>
  );
}

export function LegalTabSwitcher({ activeTab, onSwitch }) {
  return (
    <div className="flex items-center justify-center my-8">
      <div className="inline-flex p-1.5 rounded-2xl bg-[#E8F0EB] border border-[#D5E3DB] shadow-xs">
        <button
          type="button"
          onClick={() => onSwitch('privacy')}
          className={`px-5 py-2.5 rounded-xl text-xs sm:text-sm font-semibold transition-all cursor-pointer ${
            activeTab === 'privacy'
              ? 'bg-white text-[#0D4E33] shadow-sm border border-[#CDE0D5] font-bold'
              : 'text-[#506F60] hover:text-[#08291B]'
          }`}
        >
          Privacy Policy
        </button>
        <button
          type="button"
          onClick={() => onSwitch('terms')}
          className={`px-5 py-2.5 rounded-xl text-xs sm:text-sm font-semibold transition-all cursor-pointer ${
            activeTab === 'terms'
              ? 'bg-white text-[#0D4E33] shadow-sm border border-[#CDE0D5] font-bold'
              : 'text-[#506F60] hover:text-[#08291B]'
          }`}
        >
          Terms of Service
        </button>
      </div>
    </div>
  );
}
