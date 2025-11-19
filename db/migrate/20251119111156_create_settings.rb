class CreateSettings < ActiveRecord::Migration[8.0]
  def change
    create_table :settings do |t|
      t.boolean :auto_accept
      t.integer :appointment_duration
      t.integer :start_hour
      t.integer :end_hour
      t.jsonb :reminder_schedule
      t.decimal :hourly_rate

      t.timestamps
    end
  end
end
