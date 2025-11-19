class CreateBlockedSlots < ActiveRecord::Migration[8.0]
  def change
    create_table :blocked_slots do |t|
      t.datetime :start_time
      t.datetime :end_time
      t.string :reason

      t.timestamps
    end
  end
end
