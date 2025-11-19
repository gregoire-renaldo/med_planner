class Setting < ApplicationRecord
  # We ensure there is only one row
  def self.instance
    first_or_create!(
      auto_accept: false,
      appointment_duration: 30,
      start_hour: 9,
      end_hour: 18,
      available_weekdays: [1,2,3,4,5], # Monday - Friday
      reminder_schedule: [1, 3], # Days before
      hourly_rate: 50.0
    )
  end
end
