/**
 * Sponsorship Inquiry Email Service
 * Uses Web3Forms (free tier: 250 submissions/mo, no backend or credit card required).
 * Emails will be routed directly to amaal-tracker@neargrab.in
 */

export async function sendSponsorshipInquiry({
  name,
  organization,
  email,
  sponsorshipType,
  message,
}) {
  const accessKey = import.meta.env.VITE_WEB3FORMS_ACCESS_KEY;

  if (!accessKey) {
    console.warn(
      '[sponsorshipService] VITE_WEB3FORMS_ACCESS_KEY is not defined in .env. Falling back or simulating.'
    );
  }

  const payload = {
    access_key: accessKey || 'YOUR_ACCESS_KEY_HERE',
    subject: `New Sponsorship Inquiry: ${name} (${sponsorshipType})`,
    from_name: 'Amaal Tracker Website',
    name: name.trim(),
    organization: organization?.trim() || 'Individual / Not specified',
    email: email.trim(),
    sponsorship_type: sponsorshipType,
    message: message.trim(),
    replyto: email.trim(),
    botcheck: '', // Honeypot anti-spam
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
      data.message || 'Unable to submit your inquiry at this moment. Please try again.'
    );
  }

  return data;
}
