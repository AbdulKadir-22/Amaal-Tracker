import { Link } from 'react-router-dom';
import { Shield, ArrowLeft, Lock, Database, EyeOff, Mail } from 'lucide-react';
import Footer from '../../landing/components/Footer';

export function PrivacyPage() {
  return (
    <div className="flex-1 flex flex-col bg-[#FAF9F5] text-[#1E2923]">
      <main className="flex-1 max-w-4xl mx-auto px-4 sm:px-6 lg:px-8 py-24 sm:py-28">
        {/* Back Link */}
        <Link
          to="/"
          className="inline-flex items-center gap-2 text-xs sm:text-sm font-semibold text-[#106A46] hover:text-[#0A3E29] transition-colors mb-8 group"
        >
          <ArrowLeft className="w-4 h-4 transition-transform group-hover:-translate-x-1" />
          <span>Back to Home</span>
        </Link>

        {/* Title Header */}
        <div className="border-b border-[#E2EBE5] pb-8 mb-10">
          <div className="inline-flex items-center gap-2 px-3.5 py-1.5 rounded-full bg-[#E5F2EB] text-[#106A46] text-xs font-semibold uppercase tracking-wider mb-4">
            <Shield className="w-3.5 h-3.5" />
            <span>Trust & Privacy</span>
          </div>
          <h1 className="font-serif-title text-3xl sm:text-4xl md:text-5xl font-bold text-[#103020] tracking-tight">
            Privacy Policy
          </h1>
          <p className="mt-3 text-sm sm:text-base text-[#556E5F]">
            Last updated: October 13, 2026 • Effective Date: October 13, 2026
          </p>
        </div>

        {/* Policy Content */}
        <div className="prose prose-emerald max-w-none space-y-8 text-sm sm:text-base text-[#354F3F] leading-relaxed">
          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3 flex items-center gap-2.5">
              <Lock className="w-5 h-5 text-[#106A46]" />
              <span>1. Our Commitment to Your Spiritual Privacy</span>
            </h2>
            <p>
              At <strong>Amaal Tracker</strong>, we believe that your worship, prayers, personal supplications, and reflections are deeply personal between you and Allah. We are committed to protecting your privacy with the utmost honesty (Amanah). We do not sell your personal data, and we do not monetize your spiritual practice logs.
            </p>
          </section>

          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3 flex items-center gap-2.5">
              <Database className="w-5 h-5 text-[#106A46]" />
              <span>2. Information We Collect</span>
            </h2>
            <p>
              When you use the Amaal Tracker mobile application, the following types of information may be handled:
            </p>
            <ul className="list-disc pl-5 mt-2 space-y-1.5">
              <li><strong>Local Practice Logs:</strong> Daily Salah tracking, prayer streaks, Qur'an reading progress, tasbeeh counters, and journal entries are primarily stored directly on your mobile device.</li>
              <li><strong>Account Credentials:</strong> If you choose to register an account for cloud synchronization, we collect your name and email address to authenticate your session.</li>
              <li><strong>App Performance & Diagnostics:</strong> Anonymized crash reports and app performance metrics to help our developers fix bugs and optimize battery usage.</li>
            </ul>
          </section>

          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3 flex items-center gap-2.5">
              <EyeOff className="w-5 h-5 text-[#106A46]" />
              <span>3. How We Use Your Information</span>
            </h2>
            <p>
              Your data is exclusively used to:
            </p>
            <ul className="list-disc pl-5 mt-2 space-y-1.5">
              <li>Display your daily worship dashboard, habit streaks, and monthly practice calendar.</li>
              <li>Deliver gentle, user-configured prayer and practice reminders on your device.</li>
              <li>Maintain and improve app reliability across Android devices.</li>
            </ul>
            <p className="mt-3">
              We never use your practice data or reflections for advertising profiling or targeted promotional campaigns.
            </p>
          </section>

          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3">
              4. Data Retention and Deletion
            </h2>
            <p>
              You maintain full sovereignty over your data. You can delete individual practice logs, journal entries, or clear all application data at any time from your device settings. If you created a synchronized account, you may request complete account and data deletion by contacting our support team.
            </p>
          </section>

          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3">
              5. Children's Privacy
            </h2>
            <p>
              Amaal Tracker is designed for Muslims of all ages striving to build positive spiritual habits. We do not knowingly collect personal identifying information from children under 13 without parental consent.
            </p>
          </section>

          <section>
            <h2 className="font-serif-title text-xl sm:text-2xl font-bold text-[#103020] mb-3 flex items-center gap-2.5">
              <Mail className="w-5 h-5 text-[#106A46]" />
              <span>6. Contact Us</span>
            </h2>
            <p>
              If you have any questions, concerns, or privacy inquiries regarding Amaal Tracker, please contact us:
            </p>
            <p className="mt-2 font-medium text-[#103020]">
              Email: <a href="mailto:contact@amaaltracker.app" className="text-[#106A46] underline hover:text-[#0A3E29]">contact@amaaltracker.app</a>
            </p>
          </section>
        </div>
      </main>

      <Footer variant="detailed" />
    </div>
  );
}

export default PrivacyPage;
