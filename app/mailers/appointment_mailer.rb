class AppointmentMailer < ApplicationMailer
  def confirmation_email
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Appointment Confirmed')
  end

  def reminder_email
    @appointment = params[:appointment]
    mail(to: @appointment.user.email, subject: 'Appointment Reminder')
  end

  def patient_confirmation_email
    @appointment = params[:appointment]
    mail(to: @appointment.appointment_for_email, subject: 'Appointment Confirmation')
  end

  def admin_notification_email
    @appointment = params[:appointment]
    @admin = params[:admin]
    mail(to: @admin.email, subject: 'New Appointment Request')
  end
end
