class AddFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :age, :integer unless column_exists?(:users, :age)
    add_column :users, :phone_number, :string unless column_exists?(:users, :phone_number)
  end
end
