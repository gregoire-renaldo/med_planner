class BlockedSlot < ApplicationRecord
  validates :start_time, :end_time, presence: true
  validate :end_time_after_start_time

  scope :active, -> { where("end_time > ?", Time.current) }
  scope :overlapping, ->(start_t, end_t) { 
    where("start_time < ? AND end_time > ?", end_t, start_t) 
  }

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?
    
    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
