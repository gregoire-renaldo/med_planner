class AppointmentsController < ApplicationController
  before_action :set_appointment, only: [ :show, :export_ics ]

  def index
    @appointments = current_user.appointments.order(start_time: :asc)
  end

  def show
  end

  def new
    if params[:professional_id].blank?
      redirect_to professionals_path, notice: "Please select a professional to book an appointment." and return
    end

    @appointment = Appointment.new
    @professional = User.professionals.find_by(id: params[:professional_id])
    @appointment.professional = @professional
  end

  def create
    # Convert date and time slot to datetime
    if params[:date].blank? || params[:time].blank?
      flash.now[:alert] = "Please select a date and a time slot."
      @appointment = current_user.appointments.new(appointment_params)
      @professional = User.professionals.find_by(id: appointment_params[:professional_id])
      @appointment.professional = @professional
      render :new and return
    end

    start_dt = DateTime.parse("#{params[:date]} #{params[:time]}")
    @appointment = current_user.appointments.new(appointment_params)
    @appointment.start_time = start_dt

    # Set professional explicitly if passed (though should be in params)
    if appointment_params[:professional_id].present?
      @professional = User.professionals.find_by(id: appointment_params[:professional_id])
      @appointment.professional = @professional
    end

    # Use professional's settings for duration
    setting = Setting.instance(@appointment.professional)
    @appointment.end_time = start_dt + setting.appointment_duration.minutes

    if @appointment.save
      redirect_to appointments_path, notice: "Appointment requested successfully!"
    else
      # Render the form again with errors, preserving all user input
      render :new, status: :unprocessable_entity
    end
  end

  def availabilities
    date = Date.parse(params[:date]) rescue Date.today
    professional = User.professionals.find_by(id: params[:professional_id])
    @slots = AvailabilityService.new(date, professional).perform
    render json: { slots: @slots.map { |s| s.strftime("%H:%M") } }
  end

  def export_ics
    ics = @appointment.to_ics
    send_data ics,
      filename: "appointment_#{@appointment.id}.ics",
      type: "text/calendar",
      disposition: "attachment"
  end

  private

  def set_appointment
    @appointment = current_user.appointments.find(params[:id])
  end

  def appointment_params
    params.require(:appointment).permit(
      :category,
      :notes,
      :appointment_type,
      :appointment_for_first_name,
      :appointment_for_last_name,
      :appointment_for_email,
      :appointment_for_phone,
      :professional_id
    )
  end
end
