import { useState } from 'react';
import {
    AlertCircle,
    CheckCircle2,
    Clock,
    Loader2,
    ShieldAlert,
    Trash2,
} from 'lucide-react';
import Footer from '../../landing/components/Footer';
import { submitDeleteAccountAppeal } from '../../contributors/services/deleteAccountService';

const DELETION_REASONS = [
    'I no longer use the app',
    'Privacy or data concerns',
    'Created a duplicate account',
    'Missing features I need',
    'Other',
];

export function DeleteAccountPage() {
    const [formData, setFormData] = useState({
        name: '',
        email: '',
        reason: '',
        details: '',
        confirmRetention: false,
    });
    const [errors, setErrors] = useState({});
    const [isSubmitting, setIsSubmitting] = useState(false);
    const [submitError, setSubmitError] = useState(null);
    const [submissionResult, setSubmissionResult] = useState(null);

    const handleChange = (e) => {
        const { name, value, type, checked } = e.target;
        if (name === 'details' && value.length > 500) return;

        setFormData((prev) => ({
            ...prev,
            [name]: type === 'checkbox' ? checked : value,
        }));

        if (errors[name]) {
            setErrors((prev) => ({ ...prev, [name]: '' }));
        }
        if (submitError) setSubmitError(null);
    };

    const validate = () => {
        const nextErrors = {};
        if (!formData.name.trim()) {
            nextErrors.name = 'Your full name is required';
        }
        if (!formData.email.trim()) {
            nextErrors.email = 'Registered email address is required';
        } else if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(formData.email.trim())) {
            nextErrors.email = 'Please enter a valid email address';
        }
        if (!formData.confirmRetention) {
            nextErrors.confirmRetention =
                'Please acknowledge the 14-day retention and permanent deletion policy';
        }
        setErrors(nextErrors);
        return Object.keys(nextErrors).length === 0;
    };

    const handleSubmit = async (e) => {
        e.preventDefault();
        if (!validate()) return;

        setIsSubmitting(true);
        setSubmitError(null);

        try {
            const result = await submitDeleteAccountAppeal(formData);
            setSubmissionResult(result);
        } catch (err) {
            setSubmitError(
                err.message || 'Unable to submit your request. Please try again.'
            );
        } finally {
            setIsSubmitting(false);
        }
    };

    const formatDate = (iso) =>
        new Date(iso).toLocaleDateString('en-US', {
            year: 'numeric',
            month: 'long',
            day: 'numeric',
        });

    return (
        <div className="flex-1 flex flex-col bg-[#FAF9F5] text-[#1A382B] min-h-screen">
            {/* Header Section */}
            <section className="pt-28 pb-12 px-4 sm:px-6 lg:px-8 border-b border-[#E3ECE6] bg-gradient-to-b from-[#F2F7F4] to-[#FAF9F5]">
                <div className="max-w-3xl mx-auto text-center">
                    <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full bg-red-50 border border-red-200 text-red-700 text-xs font-semibold mb-4">
                        <ShieldAlert className="w-3.5 h-3.5" />
                        <span>Account & Data Deletion Appeal</span>
                    </div>
                    <h1 className="font-serif-title text-3xl sm:text-4xl md:text-5xl font-bold text-[#103020] tracking-tight">
                        Delete Your <span className="text-[#106A46]">Account</span>
                    </h1>
                    <p className="mt-4 text-sm sm:text-base text-[#526F60] max-w-2xl mx-auto leading-relaxed">
                        Submit an account deletion appeal below. Once received, your account
                        will enter a 14-day grace period before permanent removal.
                    </p>
                </div>
            </section>

            {/* Main Content */}
            <main className="flex-1 max-w-3xl mx-auto px-4 sm:px-6 lg:px-8 py-12 w-full space-y-6">
                {/* 14-Day Retention Policy Notice */}
                <div className="bg-amber-50/80 border border-[#E5A93C]/50 rounded-2xl p-5 sm:p-6 flex items-start gap-4">
                    <div className="w-10 h-10 rounded-xl bg-[#FAF3E3] border border-[#E5A93C]/40 flex items-center justify-center text-[#91620E] flex-shrink-0">
                        <Clock className="w-5 h-5" />
                    </div>
                    <div>
                        <h2 className="font-serif-title text-base font-bold text-[#103020]">
                            14-Day Data Retention Policy
                        </h2>
                        <p className="mt-1 text-xs sm:text-sm text-[#4A6858] leading-relaxed">
                            We will keep your account and associated data for up to{' '}
                            <strong className="text-[#103020]">14 days</strong> from the day
                            you submit this deletion appeal. After 14 days, your account and
                            all synced personal data (prayer logs, Qur&apos;an progress,
                            habits, and journal entries) will be{' '}
                            <strong className="text-red-700">permanently deleted</strong> and
                            cannot be recovered.
                        </p>
                    </div>
                </div>

                {/* Form Card */}
                <div className="bg-white rounded-3xl p-6 sm:p-8 border border-[#E4ECE7] shadow-sm">
                    {submissionResult ? (
                        <div className="py-10 text-center">
                            <div className="w-14 h-14 rounded-full bg-[#EBF5EF] text-[#106A46] flex items-center justify-center mx-auto mb-4">
                                <CheckCircle2 className="w-8 h-8" />
                            </div>
                            <h3 className="font-serif-title text-2xl font-bold text-[#103020]">
                                Deletion Appeal Received
                            </h3>
                            <p className="mt-3 text-sm text-[#556E5F] max-w-md mx-auto leading-relaxed">
                                We have logged your account deletion appeal for{' '}
                                <strong className="text-[#103020]">{formData.email}</strong>.
                                Your data will be kept for up to 14 days (until{' '}
                                <strong className="text-[#103020]">
                                    {formatDate(submissionResult.scheduledDeletionDate)}
                                </strong>
                                ), after which your account will be permanently deleted.
                            </p>
                            <button
                                type="button"
                                onClick={() => {
                                    setSubmissionResult(null);
                                    setFormData({
                                        name: '',
                                        email: '',
                                        reason: '',
                                        details: '',
                                        confirmRetention: false,
                                    });
                                }}
                                className="mt-6 inline-flex items-center gap-2 px-5 py-2.5 rounded-full text-xs font-semibold text-[#106A46] bg-[#EBF5EF] hover:bg-[#DEF0E5] transition-colors cursor-pointer"
                            >
                                Submit Another Request
                            </button>
                        </div>
                    ) : (
                        <form onSubmit={handleSubmit} noValidate className="space-y-5">
                            {/* Name */}
                            <div>
                                <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                                    Full Name <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="text"
                                    name="name"
                                    value={formData.name}
                                    onChange={handleChange}
                                    placeholder="Enter your full name"
                                    className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 ${errors.name ? 'border-red-400' : 'border-[#D9E4DD]'
                                        }`}
                                />
                                {errors.name && (
                                    <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                                        <AlertCircle className="w-3 h-3" />
                                        <span>{errors.name}</span>
                                    </p>
                                )}
                            </div>

                            {/* Email */}
                            <div>
                                <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                                    Registered Email Address{' '}
                                    <span className="text-red-500">*</span>
                                </label>
                                <input
                                    type="email"
                                    name="email"
                                    value={formData.email}
                                    onChange={handleChange}
                                    placeholder="Enter the email linked to your account"
                                    className={`w-full px-4 py-2.5 rounded-xl border text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 ${errors.email ? 'border-red-400' : 'border-[#D9E4DD]'
                                        }`}
                                />
                                {errors.email && (
                                    <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                                        <AlertCircle className="w-3 h-3" />
                                        <span>{errors.email}</span>
                                    </p>
                                )}
                            </div>

                            {/* Reason (Optional) */}
                            <div>
                                <label className="block text-xs font-semibold text-[#123321] mb-1.5">
                                    Reason for Deletion (Optional)
                                </label>
                                <select
                                    name="reason"
                                    value={formData.reason}
                                    onChange={handleChange}
                                    className="w-full px-4 py-2.5 rounded-xl border border-[#D9E4DD] text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30"
                                >
                                    <option value="">Select a reason</option>
                                    {DELETION_REASONS.map((r) => (
                                        <option key={r} value={r}>
                                            {r}
                                        </option>
                                    ))}
                                </select>
                            </div>

                            {/* Additional Details */}
                            <div>
                                <div className="flex items-center justify-between mb-1.5">
                                    <label className="block text-xs font-semibold text-[#123321]">
                                        Additional Details (Optional)
                                    </label>
                                    <span className="text-[11px] text-gray-400">
                                        {formData.details.length}/500
                                    </span>
                                </div>
                                <textarea
                                    rows="4"
                                    name="details"
                                    value={formData.details}
                                    onChange={handleChange}
                                    placeholder="Share any additional information or feedback..."
                                    className="w-full px-4 py-2.5 rounded-xl border border-[#D9E4DD] text-xs sm:text-sm bg-[#FCFDFD] focus:outline-none focus:ring-2 focus:ring-[#106A46]/30 resize-none"
                                />
                            </div>

                            {/* Confirmation Checkbox */}
                            <div>
                                <label className="flex items-start gap-3 cursor-pointer">
                                    <input
                                        type="checkbox"
                                        name="confirmRetention"
                                        checked={formData.confirmRetention}
                                        onChange={handleChange}
                                        className="mt-0.5 h-4 w-4 rounded border-[#D9E4DD] text-[#106A46] focus:ring-[#106A46]"
                                    />
                                    <span className="text-xs text-[#4A6858] leading-relaxed">
                                        I understand that my data will be retained for up to{' '}
                                        <strong className="text-[#103020]">14 days</strong> from
                                        today&apos;s appeal date, after which my Amaal Tracker
                                        account and all associated data will be permanently deleted.{' '}
                                        <span className="text-red-500">*</span>
                                    </span>
                                </label>
                                {errors.confirmRetention && (
                                    <p className="mt-1 text-[11px] text-red-500 flex items-center gap-1">
                                        <AlertCircle className="w-3 h-3" />
                                        <span>{errors.confirmRetention}</span>
                                    </p>
                                )}
                            </div>

                            {submitError && (
                                <div className="p-3.5 rounded-xl bg-red-50 border border-red-200 text-red-700 text-xs flex items-start gap-2.5">
                                    <AlertCircle className="w-4 h-4 text-red-500 flex-shrink-0 mt-0.5" />
                                    <p>{submitError}</p>
                                </div>
                            )}

                            <div className="pt-2">
                                <button
                                    type="submit"
                                    disabled={isSubmitting}
                                    className="inline-flex items-center justify-center gap-2 px-7 py-3 rounded-full text-sm font-semibold text-white bg-red-600 hover:bg-red-700 disabled:opacity-70 disabled:cursor-not-allowed shadow-md transition-all active:scale-95 cursor-pointer"
                                >
                                    {isSubmitting ? (
                                        <>
                                            <Loader2 className="w-4 h-4 animate-spin" />
                                            <span>Submitting Appeal...</span>
                                        </>
                                    ) : (
                                        <>
                                            <Trash2 className="w-4 h-4" />
                                            <span>Submit Delete Account Appeal</span>
                                        </>
                                    )}
                                </button>
                            </div>
                        </form>
                    )}
                </div>
            </main>

            <Footer variant="detailed" />
        </div>
    );
}

export default DeleteAccountPage;