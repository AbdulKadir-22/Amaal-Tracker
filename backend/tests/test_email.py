import resend

resend.api_key = "api_key"

resend.Emails.send({
    "from": "Amaal <no-reply@amaal.neargrab.in>",
    "to": ["[EMAIL_ADDRESS]"],
    "subject": "Hello from Amaal",
    "html": "<h1>It works 🎉, if you are recieving this email then i would need a template for emails, 1. congratulating on onboarding 2. for OTP verification</h1>"
})