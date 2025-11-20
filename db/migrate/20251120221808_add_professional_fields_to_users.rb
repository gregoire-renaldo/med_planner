class AddProfessionalFieldsToUsers < ActiveRecord::Migration[8.0]
  def change
    add_column :users, :profession, :string
    add_column :users, :address, :string
    add_column :users, :city, :string
    add_column :users, :zipcode, :string
  end
end
