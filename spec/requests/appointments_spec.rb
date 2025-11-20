require 'rails_helper'

RSpec.describe "Appointments", type: :request do
  let(:user) { create(:user) }

  before do
    sign_in user, scope: :user
  end

  describe "GET /appointments" do
    it "returns http success" do
      get appointments_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /appointments" do
    let(:valid_attributes) do
      {
        date: 1.day.from_now.to_date.to_s,
        time: "10:00",
        appointment: {
          appointment_type: "in_practice",
          category: "liberal",
          appointment_for_first_name: "John",
          appointment_for_last_name: "Doe",
          appointment_for_email: "john@example.com",
          appointment_for_phone: "1234567890"
        }
      }
    end

    it "creates a new Appointment" do
      expect {
        post appointments_path, params: valid_attributes
      }.to change(Appointment, :count).by(1)
    end

    it "redirects to the appointments list" do
      post appointments_path, params: valid_attributes
      expect(response).to redirect_to(appointments_path)
    end
  end

  describe "GET /appointments/availabilities" do
    it "returns http success" do
      get availabilities_appointments_path, params: { date: Date.today.to_s }
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /appointments/:id/export_ics" do
    let(:appointment) { create(:appointment, user: user) }

    it "returns http success" do
      get export_ics_appointment_path(appointment)
      expect(response).to have_http_status(:success)
      expect(response.header['Content-Type']).to include('text/calendar')
    end
  end
end
