class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable

  enum :role, { patient: 0, professional: 1, admin: 2 }
  enum :validation_status, { pending: 0, approved: 1, rejected: 2 }, prefix: true

  has_many :appointments
  has_many :appointments_as_professional, class_name: "Appointment", foreign_key: "professional_id"
  has_one :setting, dependent: :destroy

  validates :first_name, :last_name, :phone_number, presence: true
  validates :age, numericality: { greater_than: 0, less_than: 150 }, allow_nil: true
  validates :phone_number, format: { with: /\A[+]?[0-9\s\-().]+\z/, message: "must be a valid phone number" }

  # Validations for professionals
  validates :profession, :address, :city, :zipcode, presence: true, if: :professional?

  scope :professionals, -> { where(role: :professional) }

  def name
    "#{first_name} #{last_name}"
  end

  def approved?
    admin? || professional? || validation_status_approved?
  end
end
