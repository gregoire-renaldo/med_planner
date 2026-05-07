require "rails_helper"

RSpec.describe AppointmentsController, type: :controller do
  render_views

  let(:user) { create(:user) }
  let(:professional) { create(:user, :professional) }

  before do
    allow(controller).to receive(:authenticate_user!).and_return(true)
    allow(controller).to receive(:current_user).and_return(user)
  end

  describe "GET #index" do
    it "loads only the signed-in user's appointments" do
      own_appointment = create(:appointment, user: user, professional: professional)
      other_appointment = create(
        :appointment,
        professional: professional,
        start_time: 1.day.from_now.change(hour: 11, min: 0),
        end_time: 1.day.from_now.change(hour: 11, min: 30)
      )

      process :index, method: :get

      appointments = controller.instance_variable_get(:@appointments)

      expect(response).to have_http_status(:success)
      expect(appointments).to contain_exactly(own_appointment)
      expect(appointments).not_to include(other_appointment)
    end
  end

  describe "GET #new" do
    it "redirects to professionals when no professional is selected" do
      get :new

      expect(response).to redirect_to(professionals_path)
      expect(flash[:notice]).to eq("Please select a professional to book an appointment.")
    end

    it "assigns the selected professional to the appointment" do
      get :new, params: { professional_id: professional.id }

      appointment = controller.instance_variable_get(:@appointment)

      expect(response).to have_http_status(:success)
      expect(controller.instance_variable_get(:@professional)).to eq(professional)
      expect(appointment.professional).to eq(professional)
    end
  end

  describe "POST #create" do
    let!(:setting) { Setting.instance(professional).tap { |s| s.update!(appointment_duration: 45) } }

    let(:valid_params) do
      {
        date: 1.day.from_now.to_date.to_s,
        time: "10:00",
        appointment: {
          professional_id: professional.id,
          appointment_type: "in_practice",
          category: "liberal",
          appointment_for_first_name: "John",
          appointment_for_last_name: "Doe",
          appointment_for_email: "john@example.com",
          appointment_for_phone: "+33 6 12 34 56 78",
          notes: "Follow-up visit"
        }
      }
    end

    it "creates an appointment for the signed-in user" do
      expect do
        post :create, params: valid_params
      end.to change(Appointment, :count).by(1)

      appointment = Appointment.last

      expect(appointment.user).to eq(user)
      expect(appointment.professional).to eq(professional)
      expect(appointment.start_time).to eq(DateTime.parse("#{valid_params[:date]} #{valid_params[:time]}"))
      expect(appointment.end_time).to eq(appointment.start_time + 45.minutes)
      expect(response).to redirect_to(appointments_path)
      expect(flash[:notice]).to eq("Appointment requested successfully!")
    end

    it "renders new when date or time is missing" do
      invalid_params = valid_params.merge(date: "")

      expect do
        post :create, params: invalid_params
      end.not_to change(Appointment, :count)

      expect(response).to have_http_status(:ok)
      expect(flash[:alert]).to eq("Please select a date and a time slot.")
      expect(controller.instance_variable_get(:@professional)).to eq(professional)
      expect(response.body).to include("Request an appointment")
    end

    it "returns unprocessable content when the appointment is invalid" do
      invalid_params = valid_params.deep_dup
      invalid_params[:appointment][:appointment_for_first_name] = ""

      expect do
        post :create, params: invalid_params
      end.not_to change(Appointment, :count)

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Request an appointment")
    end
  end

  describe "GET #show" do
    it "shows the signed-in user's appointment" do
      appointment = create(:appointment, user: user, professional: professional)

      get :show, params: { id: appointment.id }

      expect(response).to have_http_status(:success)
      expect(controller.instance_variable_get(:@appointment)).to eq(appointment)
    end

    it "raises not found for another user's appointment" do
      appointment = create(:appointment, professional: professional)

      expect do
        get :show, params: { id: appointment.id }
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end

  describe "GET #availabilities" do
    let(:slots) { [ Time.zone.parse("2026-05-08 09:00"), Time.zone.parse("2026-05-08 09:30") ] }
    let(:service) { instance_double(AvailabilityService, perform: slots) }

    before do
      allow(AvailabilityService).to receive(:new).and_return(service)
    end

    it "returns formatted availability slots as JSON" do
      get :availabilities, params: { date: "2026-05-08", professional_id: professional.id }, format: :json

      expect(response).to have_http_status(:success)
      expect(JSON.parse(response.body)).to eq("slots" => [ "09:00", "09:30" ])
      expect(AvailabilityService).to have_received(:new).with(Date.new(2026, 5, 8), professional)
    end

    it "falls back to today when the date is invalid" do
      allow(Date).to receive(:today).and_return(Date.new(2026, 5, 7))

      get :availabilities, params: { date: "not-a-date", professional_id: professional.id }, format: :json

      expect(response).to have_http_status(:success)
      expect(AvailabilityService).to have_received(:new).with(Date.new(2026, 5, 7), professional)
    end
  end

  describe "GET #export_ics" do
    it "returns an ICS file for the signed-in user's appointment" do
      appointment = create(:appointment, user: user, professional: professional)

      get :export_ics, params: { id: appointment.id }

      expect(response).to have_http_status(:success)
      expect(response.headers["Content-Type"]).to include("text/calendar")
      expect(response.headers["Content-Disposition"]).to include("appointment_#{appointment.id}.ics")
      expect(response.body).to include("BEGIN:VCALENDAR")
    end

    it "raises not found for another user's appointment" do
      appointment = create(:appointment, professional: professional)

      expect do
        get :export_ics, params: { id: appointment.id }
      end.to raise_error(ActiveRecord::RecordNotFound)
    end
  end
end
