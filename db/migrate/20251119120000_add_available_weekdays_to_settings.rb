class AddAvailableWeekdaysToSettings < ActiveRecord::Migration[8.0]
  def change
    add_column :settings, :available_weekdays, :jsonb, default: [1,2,3,4,5]
  end
end
