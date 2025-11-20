class EmailInterceptor
  def self.delivering_email(message)
    # Store original recipients for reference
    original_to = message.to
    original_cc = message.cc
    original_bcc = message.bcc

    # Redirect all emails to the test email
    message.to = ENV.fetch("EMAIL_INTERCEPTOR_ADDRESS", "test@example.com")
    message.cc = []
    message.bcc = []

    # Add original recipients to subject for debugging
    message.subject = "[TO: #{original_to.join(', ')}] #{message.subject}"

    # Optionally add original recipients to body
    original_recipients = []
    original_recipients << "To: #{original_to.join(', ')}" if original_to.present?
    original_recipients << "CC: #{original_cc.join(', ')}" if original_cc.present?
    original_recipients << "BCC: #{original_bcc.join(', ')}" if original_bcc.present?

    if original_recipients.any?
      prepend_text = "=" * 50 + "\n"
      prepend_text += "INTERCEPTED EMAIL\n"
      prepend_text += "Original Recipients:\n"
      prepend_text += original_recipients.join("\n")
      prepend_text += "\n" + "=" * 50 + "\n\n"

      # Prepend to body - handle different message types
      if message.multipart?
        # For multipart messages, prepend to text part
        if message.text_part
          message.text_part.body = prepend_text + message.text_part.body.to_s
        end
      else
        # For simple messages, just prepend to body
        current_body = message.body.to_s
        message.body = prepend_text + current_body
      end
    end
  end
end
