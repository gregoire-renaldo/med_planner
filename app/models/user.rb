class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  
  enum :role, { patient: 0, admin: 1 }
  enum :validation_status, { pending: 0, approved: 1, rejected: 2 }, prefix: true
  
  has_many :appointments
  
  validates :first_name, :last_name, :phone_number, presence: true
  validates :age, numericality: { greater_than: 0, less_than: 150 }, allow_nil: true
  validates :phone_number, format: { with: /\A[+]?[0-9\s\-().]+\z/, message: "must be a valid phone number" }
  
  def name
    "#{first_name} #{last_name}"
  end
  
  def approved?
    admin? || validation_status_approved?
  end
end
