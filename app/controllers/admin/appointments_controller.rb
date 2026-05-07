module Admin
  class AppointmentsController < BaseController
    before_action :set_appointment, only: [ :confirm, :cancel ]
    before_action :authorize_appointment, only: [ :confirm, :cancel ]

    def confirm
      @appointment.update(status: :confirmed)
      AppointmentMailer.with(appointment: @appointment).confirmation_email.deliver_later
      redirect_to admin_root_path, notice: "Appointment confirmed"
    end

    def cancel
      @appointment.update(status: :canceled)
      redirect_to admin_root_path, notice: "Appointment canceled"
    end

    private

    def set_appointment
      @appointment = Appointment.find(params[:id])
    end

    def authorize_appointment
      if current_user.professional? && @appointment.professional_id != current_user.id
        redirect_to admin_root_path, alert: "Access Denied"
      end
    end
  end
end
