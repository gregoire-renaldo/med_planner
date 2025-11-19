class CreateScheduleRules < ActiveRecord::Migration[8.0]
  def change
    create_table :schedule_rules do |t|
      t.integer :day_of_week, null: false
      t.time :start_time, null: false
      t.time :end_time, null: false
      t.boolean :active, default: true, null: false

      t.timestamps
    end
    add_index :schedule_rules, :day_of_week
  end
end
