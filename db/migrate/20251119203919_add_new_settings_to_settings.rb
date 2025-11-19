class AddNewSettingsToSettings < ActiveRecord::Migration[8.0]
  def change
    add_column :settings, :require_validation, :boolean, default: false, null: false
  end
end
