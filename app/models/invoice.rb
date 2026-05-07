class Invoice < ApplicationRecord
  belongs_to :appointment
  enum :status, { draft: 0, sent: 1, paid: 2 }

  validates :amount, presence: true, numericality: { greater_than_or_equal_to: 0 }

  before_validation :apply_defaults, on: :create

  def pdf_filename
    "invoice_appointment_#{appointment_id}.pdf"
  end

  private

  def apply_defaults
    self.status = :draft if status.blank?
    self.amount = default_amount if amount.blank?
  end

  def default_amount
    return 0 unless appointment&.professional

    Setting.instance(appointment.professional).hourly_rate
  end
end
