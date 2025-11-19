class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  
  enum :role, { patient: 0, admin: 1 }
  has_many :appointments
  
  def name
    "#{first_name} #{last_name}"
  end
end
