class SendRemindersJob < ApplicationJob
  queue_as :default

  def perform
    settings = Setting.instance
    # Get days from settings array (e.g., [1, 3])
    # We assume settings.reminder_schedule stores integers
    
    settings.reminder_schedule.each do |days_before|
      target_date = Date.today + days_before.days
      
      appointments = Appointment.confirmed.where(start_time: target_date.all_day)
      
      appointments.each do |appt|
        AppointmentMailer.with(appointment: appt).reminder_email.deliver_later
      end
    end
  end
end
