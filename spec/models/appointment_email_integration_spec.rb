require 'rails_helper'

RSpec.describe "Appointment Email Integration", type: :model do
  let(:user) { create(:user, email: 'patient@example.com') }
  let(:admin) { create(:user, :admin, email: 'admin@example.com') }
  let(:professional) { create(:user, :professional, email: 'professional@example.com') }

  before do
    ActionMailer::Base.deliveries.clear
    # Ensure admin exists for notifications
    admin
  end

  describe 'when appointment is created' do
    context 'with auto_accept disabled' do
      before do
        Setting.instance(professional).update!(auto_accept: false)
      end

      it 'sends patient confirmation email' do
        create(:appointment,
          user: user,
          professional: professional,
          appointment_for_email: 'patient@example.com'
        )

        expect(ActionMailer::Base.deliveries.count).to eq(2)

        patient_email = ActionMailer::Base.deliveries.find { |mail| mail.to.include?('patient@example.com') }
        expect(patient_email.subject).to eq('Appointment Confirmation')
      end

      it 'sends admin notification email' do
        create(:appointment,
          user: user,
          professional: professional,
          appointment_for_email: 'patient@example.com'
        )

        admin_email = ActionMailer::Base.deliveries.find { |mail| mail.to.include?(professional.email) }
        expect(admin_email).to be_present
        expect(admin_email.subject).to eq('New Appointment Request')
      end
    end

    context 'with auto_accept enabled' do
      before do
        Setting.instance(professional).update!(auto_accept: true)
      end

      it 'sends confirmation email when auto-accepted' do
        create(:appointment,
          user: user,
          professional: professional,
          appointment_for_email: 'patient@example.com'
        )

        # Should send: patient_confirmation, admin_notification, AND confirmation (auto-accept)
        expect(ActionMailer::Base.deliveries.count).to eq(3)

        confirmation_email = ActionMailer::Base.deliveries.find { |mail|
          mail.subject == 'Appointment Confirmed'
        }
        expect(confirmation_email).to be_present
      end

      it 'auto-confirms the appointment' do
        appointment = create(:appointment, user: user, professional: professional)
        expect(appointment.reload.status).to eq('confirmed')
      end
    end

    context 'without patient email' do
      it 'only sends admin notification' do
        create(:appointment,
          user: user,
          professional: professional,
          appointment_for_email: nil
        )

        expect(ActionMailer::Base.deliveries.count).to eq(1)
        expect(ActionMailer::Base.deliveries.first.to).to include(professional.email)
      end
    end
  end

  describe 'email content validation' do
    let!(:appointment) do
      create(:appointment,
        user: user,
        professional: professional,
        appointment_for_email: 'john@example.com',
        appointment_for_first_name: 'John',
        appointment_for_last_name: 'Doe',
        appointment_for_phone: '555-1234',
        notes: 'First visit',
        category: :liberal,
        appointment_type: :in_practice
      )
    end

    it 'includes all appointment details in patient email' do
      patient_email = ActionMailer::Base.deliveries.find { |mail|
        mail.to.include?('john@example.com') && mail.subject.include?('Confirmation')
      }

      expect(patient_email).to be_present
      body = patient_email.body.encoded
      expect(body).to match(/John/)
      expect(body).to match(/Doe/)
    end

    it 'includes appointment type and category' do
      admin_email = ActionMailer::Base.deliveries.find { |mail|
        mail.to.include?(professional.email) && mail.subject.include?('New Appointment')
      }

      expect(admin_email).to be_present
      body = admin_email.body.encoded
      expect(body).to match(/Liberal|liberal/i)
      expect(body).to match(/In practice|in_practice/i)
    end
  end
end
