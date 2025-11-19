class AppointmentsController < ApplicationController
  def index
    @appointments = current_user.appointments.order(start_time: :asc)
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

  private

  def appointment_params
    params.require(:appointment).permit(:category, :notes)
  end
end
