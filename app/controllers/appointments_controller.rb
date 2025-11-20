class AppointmentsController < ApplicationController
  before_action :set_appointment, only: [ :show, :export_ics ]

  def index
    @appointments = current_user.appointments.order(start_time: :asc)
  end

  def show
  end

  def new
    @appointment = Appointment.new
  end

  def create
    # Convert date and time slot to datetime
    if params[:date].blank? || params[:time].blank?
      redirect_to new_appointment_path, alert: "Please select a date and a time slot." and return
    end

    start_dt = DateTime.parse("#{params[:date]} #{params[:time]}")
    @appointment = current_user.appointments.new(appointment_params)
    @appointment.start_time = start_dt
    @appointment.end_time = start_dt + Setting.instance.appointment_duration.minutes

    if @appointment.save
      redirect_to appointments_path, notice: "Appointment requested."
    else
      redirect_to new_appointment_path, alert: @appointment.errors.full_messages.to_sentence
    end
  end

  def availabilities
    date = Date.parse(params[:date]) rescue Date.today
    @slots = AvailabilityService.new(date).perform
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
      :appointment_for_phone
    )
  end
end
