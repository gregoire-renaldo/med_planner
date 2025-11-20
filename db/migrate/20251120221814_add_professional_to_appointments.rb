class AddProfessionalToAppointments < ActiveRecord::Migration[8.0]
  def change
    add_reference :appointments, :professional, null: true, foreign_key: { to_table: :users }
  end
end
