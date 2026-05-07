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

  professional = User.find_by(email: "professional@example.com")
  patient = User.find_by(email: "patient@example.com")

  if professional && patient
    Setting.instance(professional).update!(hourly_rate: 75.0)

    sample_appointments = [
      { day: 5, hour: 10, status: :confirmed, category: :liberal, notes: "To invoice", invoice_status: nil, invoice_amount: nil },
      { day: 8, hour: 11, status: :confirmed, category: :liberal, notes: "Draft invoice", invoice_status: :draft, invoice_amount: 75.0 },
      { day: 12, hour: 14, status: :confirmed, category: :liberal, notes: "Invoice sent", invoice_status: :sent, invoice_amount: 82.0 },
      { day: 15, hour: 15, status: :confirmed, category: :liberal, notes: "Invoice paid", invoice_status: :paid, invoice_amount: 90.0 },
      { day: 19, hour: 9, status: :pending, category: :liberal, notes: "Pending appointment", invoice_status: nil, invoice_amount: nil },
      { day: 23, hour: 13, status: :confirmed, category: :social_security, notes: "Not billable", invoice_status: nil, invoice_amount: nil }
    ]

    sample_appointments.each do |apt_data|
      start_time = Time.zone.local(Date.current.year, Date.current.month, apt_data[:day], apt_data[:hour], 0, 0)

      appointment = Appointment.find_or_create_by!(
        user: patient,
        professional: professional,
        start_time: start_time
      ) do |a|
        a.end_time = start_time + 45.minutes
        a.appointment_type = :in_practice
        a.category = apt_data[:category]
        a.status = apt_data[:status]
        a.appointment_for_first_name = patient.first_name
        a.appointment_for_last_name = patient.last_name
        a.appointment_for_email = patient.email
        a.appointment_for_phone = patient.phone_number
        a.notes = apt_data[:notes]
      end

      next unless apt_data[:invoice_status]

      Invoice.find_or_create_by!(appointment: appointment) do |invoice|
        invoice.amount = apt_data[:invoice_amount]
        invoice.status = apt_data[:invoice_status]
        invoice.file_path = "seed_#{apt_data[:invoice_status]}_invoice_#{appointment.id}.pdf"
      end
    end

    puts "Created #{Appointment.count} sample appointments"
  end

  puts "Seeding done."
else
  puts "Skipping demo seeds outside development."
end
