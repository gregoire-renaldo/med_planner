# Preview all emails at http://localhost:3000/rails/mailers/appointment_mailer
class AppointmentMailerPreview < ActionMailer::Preview
  def confirmation_email
    appointment = Appointment.new(
      user: User.new(email: "patient@example.com", first_name: "John", last_name: "Doe", phone_number: "1234567890"),
      start_time: Time.current + 1.day,
      appointment_for_first_name: "John",
      appointment_for_last_name: "Doe",
      status: :confirmed,
      appointment_type: :in_practice,
      category: :social_security
    )
    AppointmentMailer.with(appointment: appointment).confirmation_email
  end

  def reminder_email
    appointment = Appointment.new(
      user: User.new(email: "patient@example.com", first_name: "John", last_name: "Doe", phone_number: "1234567890"),
      start_time: Time.current + 1.day,
      appointment_for_first_name: "John",
      appointment_for_last_name: "Doe",
      status: :confirmed,
      appointment_type: :in_practice,
      category: :social_security
    )
    AppointmentMailer.with(appointment: appointment).reminder_email
  end

  def patient_confirmation_email
    appointment = Appointment.new(
      user: User.new(email: "patient@example.com", first_name: "John", last_name: "Doe", phone_number: "1234567890"),
      start_time: Time.current + 1.day,
      appointment_for_first_name: "Jane",
      appointment_for_last_name: "Doe",
      appointment_for_email: "jane.doe@example.com",
      status: :confirmed,
      appointment_type: :in_practice,
      category: :social_security
    )
    AppointmentMailer.with(appointment: appointment).patient_confirmation_email
  end

  def admin_notification_email
    appointment = Appointment.new(
      user: User.new(email: "patient@example.com", first_name: "John", last_name: "Doe", phone_number: "1234567890"),
      start_time: Time.current + 1.day,
      appointment_for_first_name: "John",
      appointment_for_last_name: "Doe",
      status: :pending,
      appointment_type: :in_practice,
      category: :social_security
    )
    admin = User.new(email: "admin@medplanner.com", role: :admin, first_name: "Admin", last_name: "User", phone_number: "0987654321")
    AppointmentMailer.with(appointment: appointment, admin: admin).admin_notification_email
  end
end
