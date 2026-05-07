if Rails.env.development?
  # Create local demo admin
  User.find_or_create_by!(email: "admin@example.com") do |u|
    u.password = "password"
    u.password_confirmation = "password"
    u.role = :admin
    u.first_name = "Super"
    u.last_name = "Admin"
    u.phone_number = "+33 6 12 34 56 78"
  end

  # Create local demo professional
  User.find_or_create_by!(email: "professional@example.com") do |u|
    u.password = "password"
    u.password_confirmation = "password"
    u.role = :professional
    u.first_name = "Dr. Sarah"
    u.last_name = "Johnson"
    u.phone_number = "+33 6 23 45 67 89"
    u.profession = "General Practitioner"
    u.address = "123 Medical Street"
    u.city = "Paris"
    u.zipcode = "75001"
  end

  # Create local demo patient
  User.find_or_create_by!(email: "patient@example.com") do |u|
    u.password = "password"
    u.password_confirmation = "password"
    u.role = :patient
    u.first_name = "John"
    u.last_name = "Doe"
    u.phone_number = "+33 6 34 56 78 90"
  end

  Setting.instance

  professional = User.find_by(email: "professional@example.com")
  patient = User.find_by(email: "patient@example.com")

  if professional && patient
    [
      { days_from_now: 2, hour: 10, status: :pending },
      { days_from_now: 5, hour: 14, status: :confirmed },
      { days_from_now: 7, hour: 11, status: :pending },
      { days_from_now: 10, hour: 15, status: :confirmed }
    ].each do |apt_data|
      start_time = apt_data[:days_from_now].days.from_now.change(hour: apt_data[:hour], min: 0)

      Appointment.find_or_create_by!(
        user: patient,
        professional: professional,
        start_time: start_time
      ) do |a|
        a.end_time = start_time + 45.minutes
        a.appointment_type = :in_practice
        a.category = :liberal
        a.status = apt_data[:status]
        a.appointment_for_first_name = patient.first_name
        a.appointment_for_last_name = patient.last_name
        a.appointment_for_email = patient.email
        a.appointment_for_phone = patient.phone_number
        a.notes = "Sample appointment"
      end
    end

    puts "Created #{Appointment.count} sample appointments"
  end

  puts "Seeding done."
else
  puts "Skipping demo seeds outside development."
end
