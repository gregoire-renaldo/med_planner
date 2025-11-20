require 'rails_helper'
require Rails.root.join('lib/email_interceptor')

RSpec.describe EmailInterceptor do
  let(:message) { Mail.new }

  before do
    message.to = [ 'original@example.com', 'another@example.com' ]
    message.cc = [ 'cc@example.com' ]
    message.bcc = [ 'bcc@example.com' ]
    message.subject = 'Test Email'
    message.body = 'Original email body'
  end

  describe '.delivering_email' do
    context 'with EMAIL_INTERCEPTOR_ADDRESS set' do
      before do
        allow(ENV).to receive(:fetch).with("EMAIL_INTERCEPTOR_ADDRESS", "test@example.com")
          .and_return("interceptor@example.com")
      end

      it 'redirects email to interceptor address' do
        described_class.delivering_email(message)
        expect(message.to).to eq([ 'interceptor@example.com' ])
      end

      it 'clears CC recipients' do
        described_class.delivering_email(message)
        expect(message.cc).to eq([])
      end

      it 'clears BCC recipients' do
        described_class.delivering_email(message)
        expect(message.bcc).to eq([])
      end

      it 'adds original recipients to subject' do
        described_class.delivering_email(message)
        expect(message.subject).to include('[TO: original@example.com, another@example.com]')
        expect(message.subject).to include('Test Email')
      end

      it 'prepends original recipients to body' do
        described_class.delivering_email(message)
        expect(message.body.to_s).to include('INTERCEPTED EMAIL')
        expect(message.body.to_s).to include('To: original@example.com, another@example.com')
        expect(message.body.to_s).to include('CC: cc@example.com')
        expect(message.body.to_s).to include('BCC: bcc@example.com')
        expect(message.body.to_s).to include('Original email body')
      end
    end

    context 'with default interceptor address' do
      before do
        allow(ENV).to receive(:fetch).with("EMAIL_INTERCEPTOR_ADDRESS", "test@example.com")
          .and_return("test@example.com")
      end

      it 'uses default test@example.com' do
        described_class.delivering_email(message)
        expect(message.to).to eq([ 'test@example.com' ])
      end
    end

    context 'with only TO recipients' do
      before do
        message.cc = nil
        message.bcc = nil
        allow(ENV).to receive(:fetch).with("EMAIL_INTERCEPTOR_ADDRESS", "test@example.com")
          .and_return("interceptor@example.com")
      end

      it 'only shows TO in the prepended info' do
        described_class.delivering_email(message)
        expect(message.body.to_s).to include('To: original@example.com, another@example.com')
        expect(message.body.to_s).not_to include('CC:')
        expect(message.body.to_s).not_to include('BCC:')
      end
    end
  end
end
