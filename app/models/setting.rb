class Setting < ApplicationRecord
  belongs_to :user, optional: true # Optional for backward compatibility during migration
  serialize :allowed_appointment_types, coder: JSON

  # We ensure there is only one row
  def self.instance(user = nil)
    if user
      if user.persisted?
        user.setting || user.create_setting!(default_attributes)
      else
        Setting.new(default_attributes.merge(user: user))
      end
    else
      # Fallback for legacy calls: use the first admin's setting or create a global one
      admin = User.where(role: :admin).first
      if admin
        admin.setting || admin.create_setting!(default_attributes)
      else
        # If no admin exists yet, we might be in a test or early setup.
        # We return a non-persisted setting or the first one found.
        first || new(default_attributes)
      end
    end
  end

  def self.default_attributes
    {
      auto_accept: false,
      appointment_duration: 30,
      start_hour: 9,
      end_hour: 18,
      available_weekdays: [ 1, 2, 3, 4, 5 ], # Monday - Friday
      reminder_schedule: [ 1, 3 ], # Days before
      hourly_rate: 50.0,
      require_validation: false,
      allowed_appointment_types: []
    }
  end

  def appointment_types_restricted?
    allowed_appointment_types.present? && allowed_appointment_types.any?
  end

  def appointment_type_allowed?(type)
    return true unless appointment_types_restricted?
    allowed_appointment_types.include?(type.to_s)
  end
end
