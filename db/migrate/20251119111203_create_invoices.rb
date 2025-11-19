class CreateInvoices < ActiveRecord::Migration[8.0]
  def change
    create_table :invoices do |t|
      t.references :appointment, null: false, foreign_key: true
      t.decimal :amount
      t.integer :status
      t.string :file_path

      t.timestamps
    end
  end
end
