class Appointment < ApplicationRecord
  belongs_to :user
  has_one :invoice, dependent: :destroy
  
  enum :status, { pending: 0, confirmed: 1, canceled: 2 }
  enum :category, { social_security: 0, liberal: 1 }

  validates :start_time, presence: true
  validate :no_overlap, if: -> { start_time.present? }
  validate :not_on_holiday, if: -> { start_time.present? }
  
  after_create :check_auto_accept

  def end_time
    # Calculate end time dynamically based on settings if not set
    super || start_time + Setting.instance.appointment_duration.minutes
  end

  private

  def no_overlap
    duration = Setting.instance.appointment_duration.minutes
    calculated_end = start_time + duration
    
    if Appointment.where.not(id: id)
                  .where(status: [:pending, :confirmed])
                  .where("start_time < ? AND end_time > ?", calculated_end, start_time)
                  .exists?
      errors.add(:start_time, "is already booked.")
    end
  end

  def not_on_holiday
    if Holiday.where("start_date <= ? AND end_date >= ?", start_time.to_date, start_time.to_date).exists?
      errors.add(:start_time, "falls on a holiday.")
    end
  end

  def check_auto_accept
    if Setting.instance.auto_accept?
      self.update(status: :confirmed, end_time: start_time + Setting.instance.appointment_duration.minutes)
      AppointmentMailer.with(appointment: self).confirmation_email.deliver_later
    end
  end
end
