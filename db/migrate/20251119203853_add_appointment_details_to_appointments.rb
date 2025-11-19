class AddAppointmentDetailsToAppointments < ActiveRecord::Migration[8.0]
  def change
    add_column :appointments, :appointment_type, :integer
    add_column :appointments, :appointment_for_first_name, :string
    add_column :appointments, :appointment_for_last_name, :string
    add_column :appointments, :appointment_for_phone, :string
    add_column :appointments, :appointment_for_email, :string
  end
end
