class Appointment < ApplicationRecord
  belongs_to :user
  belongs_to :professional, class_name: "User", optional: true # Optional for now to support migration
  has_one :invoice, dependent: :destroy

  enum :status, { pending: 0, confirmed: 1, canceled: 2 }, default: :pending
  enum :category, { social_security: 0, liberal: 1 }
  enum :appointment_type, { in_practice: 0, visio: 1 }

  validates :start_time, :appointment_type, presence: true
  validates :appointment_for_first_name, :appointment_for_last_name, presence: true
  validates :appointment_for_email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :appointment_for_phone, format: { with: /\A[+]?[0-9\s\-().]+\z/ }, allow_blank: true

  validate :no_overlap, if: -> { start_time.present? }
  validate :not_on_holiday, if: -> { start_time.present? }
  validate :not_blocked, if: -> { start_time.present? }
  validate :appointment_type_allowed, if: -> { start_time.present? && appointment_type.present? }
  validate :user_approved, if: -> { user.present? }

  after_create :send_notifications
  after_create :check_auto_accept

  def end_time
    # Calculate end time dynamically based on settings if not set
    super || start_time + current_setting.appointment_duration.minutes
  end

  # Public: Export appointment as ICS for calendar import
  def to_ics
    # Generate ICS format for calendar export
    uid = "appointment-#{id}@medplanner.com"
    dtstamp = Time.current.utc.strftime("%Y%m%dT%H%M%SZ")
    dtstart = start_time.utc.strftime("%Y%m%dT%H%M%SZ")
    dtend = end_time.utc.strftime("%Y%m%dT%H%M%SZ")
    # Map internal statuses to ICS STATUS values; protect against nil
    status_mapping = {
      "pending" => "TENTATIVE",
      "confirmed" => "CONFIRMED",
      "canceled" => "CANCELLED"
    }

    ics_status = status_mapping[status.to_s] || "TENTATIVE"

    summary = "Appointment - #{category.to_s.humanize}"
    description = []
    description << "Type: #{appointment_type.to_s.humanize}" if appointment_type.present?
    if appointment_for_first_name.present? || appointment_for_last_name.present?
      description << "Patient: #{[ appointment_for_first_name, appointment_for_last_name ].compact.join(' ')}"
    end
    description << "Email: #{appointment_for_email}" if appointment_for_email.present?
    description << "Phone: #{appointment_for_phone}" if appointment_for_phone.present?
    description << "Notes: #{notes}" if notes.present?
    description << "Professional: #{professional.name}" if professional.present?

    ics = <<~ICS
      BEGIN:VCALENDAR
      VERSION:2.0
      PRODID:-//Med Planner//Appointment//EN
      CALSCALE:GREGORIAN
      METHOD:REQUEST
      BEGIN:VEVENT
      UID:#{uid}
      DTSTAMP:#{dtstamp}
      DTSTART:#{dtstart}
      DTEND:#{dtend}
      SUMMARY:#{summary}
      DESCRIPTION:#{description.join("\\n")}
      STATUS:#{ics_status}
      SEQUENCE:0
      END:VEVENT
      END:VCALENDAR
    ICS

    ics.gsub(/\n/, "\r\n")
  end

  private

  def current_setting
    Setting.instance(professional)
  end

  def no_overlap
    duration = current_setting.appointment_duration.minutes
    calculated_end = start_time + duration

    # Check overlap only for the same professional
    scope = Appointment.where.not(id: id)
                       .where(status: [ :pending, :confirmed ])
                       .where("start_time < ? AND end_time > ?", calculated_end, start_time)

    scope = scope.where(professional_id: professional_id) if professional_id.present?

    if scope.exists?
      errors.add(:start_time, "is already booked.")
    end
  end

  def not_on_holiday
    # Holidays are currently global, but could be per-professional later
    if Holiday.where("start_date <= ? AND end_date >= ?", start_time.to_date, start_time.to_date).exists?
      errors.add(:start_time, "falls on a holiday.")
    end
  end

  def not_blocked
    calculated_end = start_time + current_setting.appointment_duration.minutes
    # Blocked slots should ideally be per professional too, but assuming global for now or need update
    # For now, let's assume BlockedSlot is global or we need to add professional_id to it too.
    # To keep it simple, we'll check global blocked slots.
    if BlockedSlot.where("start_time < ? AND end_time > ?", calculated_end, start_time).exists?
      errors.add(:start_time, "is blocked by administrator.")
    end
  end

  def appointment_type_allowed
    setting = current_setting
    return unless setting.allowed_appointment_types.present?

    allowed_types = JSON.parse(setting.allowed_appointment_types) rescue []
    return if allowed_types.empty?

    unless allowed_types.include?(appointment_type)
      errors.add(:appointment_type, "is not allowed at this time.")
    end
  end

  def user_approved
    setting = current_setting
    if setting.require_validation && user.patient? && !user.approved?
      errors.add(:base, "Your account must be validated by the professional before booking appointments.")
    end
  end

  def check_auto_accept
    if current_setting.auto_accept?
      self.update(status: :confirmed, end_time: start_time + current_setting.appointment_duration.minutes)
      AppointmentMailer.with(appointment: self).confirmation_email.deliver_later
    end
  end

  def send_notifications
    # Send confirmation to the patient (or person booking)
    if appointment_for_email.present?
      AppointmentMailer.with(appointment: self).patient_confirmation_email.deliver_later
    end

    # Send notification to the professional
    if professional&.email.present?
      AppointmentMailer.with(appointment: self, admin: professional).admin_notification_email.deliver_later
    elsif !professional_id.present?
      # Fallback to first admin if no professional assigned (legacy)
      admin_user = User.where(role: :admin).first
      if admin_user&.email.present?
        AppointmentMailer.with(appointment: self, admin: admin_user).admin_notification_email.deliver_later
      end
    end
  end
end
