class ScheduleRule < ApplicationRecord
  enum :day_of_week, { 
    sunday: 0, 
    monday: 1, 
    tuesday: 2, 
    wednesday: 3, 
    thursday: 4, 
    friday: 5, 
    saturday: 6 
  }

  validates :day_of_week, presence: true
  validates :start_time, :end_time, presence: true
  validate :end_time_after_start_time

  scope :active, -> { where(active: true) }
  scope :for_day, ->(day) { where(day_of_week: day) }

  private

  def end_time_after_start_time
    return if start_time.blank? || end_time.blank?
    
    if end_time <= start_time
      errors.add(:end_time, "must be after start time")
    end
  end
end
