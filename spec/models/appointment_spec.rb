require 'rails_helper'

RSpec.describe Appointment, type: :model do
  describe 'validations' do
    it 'is valid with valid attributes' do
      expect(build(:appointment)).to be_valid
    end

    it 'requires start_time' do
      expect(build(:appointment, start_time: nil)).not_to be_valid
    end

    it 'requires appointment_type' do
      expect(build(:appointment, appointment_type: nil)).not_to be_valid
    end

    it 'requires appointment_for_first_name' do
      expect(build(:appointment, appointment_for_first_name: nil)).not_to be_valid
    end

    it 'requires appointment_for_last_name' do
      expect(build(:appointment, appointment_for_last_name: nil)).not_to be_valid
    end

    it 'validates email format' do
      expect(build(:appointment, appointment_for_email: 'invalid')).not_to be_valid
    end
  end

  describe 'custom validations' do
    describe '#no_overlap' do
      let!(:existing_appointment) { create(:appointment, start_time: 1.day.from_now.change(hour: 10, min: 0)) }

      it 'prevents overlapping appointments' do
        new_appointment = build(:appointment, start_time: 1.day.from_now.change(hour: 10, min: 15))
        expect(new_appointment).not_to be_valid
        expect(new_appointment.errors[:start_time]).to include('is already booked.')
      end

      it 'allows non-overlapping appointments' do
        # Assuming 30 min duration (default)
        new_appointment = build(:appointment, start_time: 1.day.from_now.change(hour: 11, min: 0))
        expect(new_appointment).to be_valid
      end

      it 'allows overlapping appointments for different professionals' do
        other_professional = create(:user, :professional)
        new_appointment = build(:appointment,
          start_time: existing_appointment.start_time,
          professional: other_professional
        )
        expect(new_appointment).to be_valid
      end
    end
  end

  describe '#to_ics' do
    let(:appointment) { create(:appointment) }

    it 'generates a valid ICS string' do
      ics = appointment.to_ics
      expect(ics).to include('BEGIN:VCALENDAR')
      expect(ics).to include('BEGIN:VEVENT')
      expect(ics).to include("UID:appointment-#{appointment.id}@medplanner.com")
      expect(ics).to include('END:VCALENDAR')
    end
  end
end
