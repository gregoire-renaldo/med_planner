require 'rails_helper'

RSpec.describe AppointmentMailer, type: :mailer do
  let(:user) { create(:user, email: 'patient@example.com') }
  let(:admin) { create(:user, :admin, email: 'admin@example.com') }
  let(:appointment) do
    create(:appointment,
      user: user,
      appointment_for_email: 'john.doe@example.com',
      appointment_for_first_name: 'John',
      appointment_for_last_name: 'Doe',
      start_time: 2.days.from_now.change(hour: 14, min: 0)
    )
  end

  describe '#confirmation_email' do
    let(:mail) { described_class.with(appointment: appointment).confirmation_email }

    it 'renders the headers' do
      expect(mail.subject).to eq('Appointment Confirmed')
      expect(mail.to).to eq([ user.email ])
      expect(mail.from).to eq([ 'from@example.com' ])
    end

    it 'includes appointment details in the body' do
      expect(mail.body.encoded).to match(user.first_name)
    end
  end

  describe '#reminder_email' do
    let(:mail) { described_class.with(appointment: appointment).reminder_email }

    it 'renders the headers' do
      expect(mail.subject).to eq('Appointment Reminder')
      expect(mail.to).to eq([ user.email ])
      expect(mail.from).to eq([ 'from@example.com' ])
    end

    it 'includes appointment details in the body' do
      expect(mail.body.encoded).to match(user.first_name)
    end
  end

  describe '#patient_confirmation_email' do
    let(:mail) { described_class.with(appointment: appointment).patient_confirmation_email }

    it 'renders the headers' do
      expect(mail.subject).to eq('Appointment Confirmation')
      expect(mail.to).to eq([ appointment.appointment_for_email ])
      expect(mail.from).to eq([ 'from@example.com' ])
    end

    it 'includes patient name in the body' do
      expect(mail.body.encoded).to match('John')
      expect(mail.body.encoded).to match('Doe')
    end

    it 'includes appointment time' do
      expect(mail.body.encoded).to match(/\d{1,2}:\d{2}/)
    end
  end

  describe '#admin_notification_email' do
    let(:mail) { described_class.with(appointment: appointment, admin: admin).admin_notification_email }

    it 'renders the headers' do
      expect(mail.subject).to eq('New Appointment Request')
      expect(mail.to).to eq([ admin.email ])
      expect(mail.from).to eq([ 'from@example.com' ])
    end

    it 'includes patient information in the body' do
      expect(mail.body.encoded).to match('John')
      expect(mail.body.encoded).to match('Doe')
    end

    it 'includes appointment details' do
      expect(mail.body.encoded).to match(/\d{1,2}:\d{2}/)
    end
  end

  describe 'email delivery' do
    # Use build_stubbed to avoid triggering callbacks
    let(:test_appointment) { build_stubbed(:appointment, user: user) }
    let(:test_admin) { build_stubbed(:user, :admin, email: 'admin@example.com') }

    it 'sends confirmation email' do
      expect {
        described_class.with(appointment: test_appointment).confirmation_email.deliver_now
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it 'sends patient confirmation email' do
      expect {
        described_class.with(appointment: test_appointment).patient_confirmation_email.deliver_now
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end

    it 'sends admin notification email' do
      expect {
        described_class.with(appointment: test_appointment, admin: test_admin).admin_notification_email.deliver_now
      }.to change { ActionMailer::Base.deliveries.count }.by(1)
    end
  end
end
