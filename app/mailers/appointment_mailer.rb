class AppointmentMailer < ApplicationMailer
  def confirmation_email
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Appointment Confirmed')
  end

  def reminder_email
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Appointment Reminder')
  end
end
