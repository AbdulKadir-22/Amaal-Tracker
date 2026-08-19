from unittest.mock import patch
import resend


@patch("resend.Emails.send")
def test_send_email_format(mock_send):
    mock_send.return_value = {"id": "test_id"}
    resend.api_key = "api_key"
    response = resend.Emails.send({
        "from": "Amaal <no-reply@amaal.neargrab.in>",
        "to": ["test@example.com"],
        "subject": "Hello from Amaal",
        "html": "<h1>It works 🎉</h1>"
    })
    assert response == {"id": "test_id"}
    mock_send.assert_called_once()