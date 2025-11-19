# Create Admin
User.find_or_create_by!(email: 'admin@example.com') do |u|
  u.password = 'password'
  u.password_confirmation = 'password'
  u.role = :admin
  u.first_name = "Dr."
  u.last_name = "Admin"
end

# Create Patient
User.find_or_create_by!(email: 'patient@example.com') do |u|
  u.password = 'password'
  u.password_confirmation = 'password'
  u.role = :patient
  u.first_name = "John"
  u.last_name = "Doe"
end

Setting.instance
puts "Seeding done."
