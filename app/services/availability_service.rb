class AvailabilityService
  def initialize(date, professional = nil)
    @date = date.to_date
    @professional = professional
    @settings = Setting.instance(@professional)
  end

  def perform
    return [] if is_holiday?
    return [] unless weekday_available?

    slots = []
    current_time = @date.to_time.change(hour: @settings.start_hour)
    end_time = @date.to_time.change(hour: @settings.end_hour)
    step = @settings.appointment_duration.minutes

    while current_time < end_time
      slot_end = current_time + step

      unless booked?(current_time, slot_end)
        slots << current_time
      end

      current_time = slot_end
    end
    slots
  end

  private

  def is_holiday?
    Holiday.where("start_date <= ? AND end_date >= ?", @date, @date).exists?
  end

  def booked?(start_t, end_t)
    scope = Appointment.where(status: [ :pending, :confirmed ])
                       .where("start_time < ? AND end_time > ?", end_t, start_t)

    scope = scope.where(professional_id: @professional.id) if @professional
    scope.exists?
  end

  def weekday_available?
    available = @settings.available_weekdays || [ 1, 2, 3, 4, 5 ]
    available.map(&:to_i).include?(@date.wday)
  end
end
