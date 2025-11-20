# Email Testing Guide

This application supports multiple methods for testing emails in different environments.

## Development Environment

### Letter Opener Web (Recommended for Development)

In development, all emails are captured and displayed in your browser instead of being sent.

**Setup:**
- Already configured in `config/environments/development.rb`
- The gem `letter_opener_web` is already in your Gemfile

**Usage:**
1. Start your Rails server: `rails s`
2. Trigger an email (e.g., create an appointment)
3. Visit http://localhost:3000/letter_opener to see all sent emails
4. Click on any email to view its content

**Benefits:**
- No external email service needed
- See exactly what users will receive
- Test HTML and plain text versions
- No risk of accidentally sending test emails to real users

---

## Staging/Production Testing

### Email Interceptor

For staging or production testing, use the email interceptor to redirect all emails to a test address.

**Setup:**

1. Set environment variables:
```bash
# In your .env or server environment
EMAIL_INTERCEPTOR_ENABLED=true
EMAIL_INTERCEPTOR_ADDRESS=your-test-email@example.com
```

2. Deploy with Kamal:
```bash
# Add to .kamal/secrets
BREVO_SMTP_USERNAME=your-brevo-username
BREVO_SMTP_PASSWORD=your-brevo-api-key
EMAIL_INTERCEPTOR_ADDRESS=your-test-email@example.com
```

**How it works:**
- All emails are redirected to `EMAIL_INTERCEPTOR_ADDRESS`
- Original recipient is added to the subject line: `[TO: patient@example.com] Appointment Confirmation`
- Original recipients are listed at the top of the email body
- Useful for testing in staging without sending emails to real users

**To disable:**
- Set `EMAIL_INTERCEPTOR_ENABLED=false` or remove the variable

---

## Brevo Configuration

### Required Environment Variables

```bash
# Brevo SMTP credentials (required for production)
BREVO_SMTP_USERNAME=your-brevo-login-email
BREVO_SMTP_PASSWORD=your-brevo-smtp-api-key

# Optional: Email interceptor for testing
EMAIL_INTERCEPTOR_ENABLED=true  # Set to 'true' to enable
EMAIL_INTERCEPTOR_ADDRESS=test@example.com

# Host for email links
HOST=yourdomain.com
```

### Getting Brevo Credentials

1. Sign up at https://www.brevo.com
2. Go to **SMTP & API** → **SMTP**
3. Create a new SMTP key
4. Use your login email as `BREVO_SMTP_USERNAME`
5. Use the generated SMTP key as `BREVO_SMTP_PASSWORD`

---

## Testing Emails in RSpec

### Example: Testing Email Delivery

```ruby
require 'rails_helper'

RSpec.describe "Appointment Emails", type: :mailer do
  describe "when appointment is created" do
    let(:appointment) { create(:appointment) }

    it "sends confirmation email to patient" do
      expect {
        appointment.send_notifications
      }.to change { ActionMailer::Base.deliveries.count }.by(2)
    end

    it "includes appointment details" do
      appointment.send_notifications
      email = ActionMailer::Base.deliveries.last
      
      expect(email.to).to include(appointment.appointment_for_email)
      expect(email.subject).to match(/appointment/i)
    end
  end
end
```

### Clearing Email Queue in Tests

```ruby
# In spec/rails_helper.rb (already configured)
RSpec.configure do |config|
  config.before(:each) do
    ActionMailer::Base.deliveries.clear
  end
end
```

---

## Quick Reference

| Environment | Method | URL/Config |
|-------------|--------|------------|
| Development | Letter Opener Web | http://localhost:3000/letter_opener |
| Staging | Email Interceptor | Set `EMAIL_INTERCEPTOR_ENABLED=true` |
| Production | Brevo SMTP | Configure `BREVO_SMTP_*` variables |
| Tests | RSpec | `ActionMailer::Base.deliveries` |

---

## Troubleshooting

### Emails not appearing in Letter Opener
- Restart your Rails server
- Check that `config.action_mailer.delivery_method = :letter_opener_web` is set in development.rb
- Verify the email is actually being triggered (check logs)

### Interceptor not working
- Verify `EMAIL_INTERCEPTOR_ENABLED=true` is set
- Check that `EMAIL_INTERCEPTOR_ADDRESS` is set to a valid email
- Restart your application after changing environment variables

### Brevo emails not sending
- Verify your SMTP credentials are correct
- Check Brevo dashboard for sending limits
- Look for errors in application logs
- Ensure `HOST` environment variable is set correctly
