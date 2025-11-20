class AddUserToSettings < ActiveRecord::Migration[8.0]
  def change
    add_reference :settings, :user, null: true, foreign_key: true
  end
end
