/**
 * Account Deletion Appeal Service
 * Uses Web3Forms (same setup as sponsorshipService.js).
 */
export async function submitDeleteAccountAppeal({
    name,
    email,
    reason,
    details,
}) {
    const accessKey = import.meta.env.VITE_WEB3FORMS_ACCESS_KEY;

    if (!accessKey) {
        throw new Error(
            'Form service is not configured (VITE_WEB3FORMS_ACCESS_KEY missing).'
        );
    }

    const appealDate = new Date();
    const scheduledDeletionDate = new Date(
        appealDate.getTime() + 14 * 24 * 60 * 60 * 1000
    );

    const payload = {
        access_key: accessKey,
        subject: `Account Deletion Appeal: ${email.trim()}`,
        from_name: 'Amaal Tracker - Account Deletion',
        name: name.trim(),
        email: email.trim(),
        reason: reason || 'Not specified',
        details: details?.trim() || 'None provided',
        appealed_at: appealDate.toISOString(),
        scheduled_deletion_at: scheduledDeletionDate.toISOString(),
        retention_policy: '14 days from appeal date',
        replyto: email.trim(),
        botcheck: '',
    };

    const response = await fetch('https://api.web3forms.com/submit', {
        method: 'POST',
        headers: {
            'Content-Type': 'application/json',
            Accept: 'application/json',
        },
        body: JSON.stringify(payload),
    });

    const data = await response.json();

    if (!response.ok || !data.success) {
        throw new Error(
            data.message || 'Unable to submit your deletion appeal. Please try again.'
        );
    }

    return {
        ...data,
        appealDate: appealDate.toISOString(),
        scheduledDeletionDate: scheduledDeletionDate.toISOString(),
    };
}