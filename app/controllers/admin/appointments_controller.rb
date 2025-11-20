module Admin
  class AppointmentsController < BaseController
    before_action :set_appointment, only: [ :confirm, :cancel, :generate_invoice ]
    before_action :authorize_appointment, only: [ :confirm, :cancel, :generate_invoice ]

    def confirm
      @appointment.update(status: :confirmed)
      AppointmentMailer.with(appointment: @appointment).confirmation_email.deliver_later
      redirect_to admin_root_path, notice: "Appointment confirmed"
    end

    def cancel
      @appointment.update(status: :canceled)
      redirect_to admin_root_path, notice: "Appointment canceled"
    end

    def generate_invoice
      return unless @appointment.liberal?

      pdf = Prawn::Document.new do
        text "INVOICE", size: 30, style: :bold
        move_down 20
        text "Patient: #{@appointment.user.name}"
        text "Date: #{@appointment.start_time}"
        text "Amount: #{Setting.instance(@appointment.professional).hourly_rate}"
      end

      send_data pdf.render, filename: "invoice_#{@appointment.id}.pdf", type: "application/pdf"
    end

    private

    def set_appointment
      @appointment = Appointment.find(params[:id])
    end

    def authorize_appointment
      # Professionals can only manage their own appointments
      if current_user.professional? && @appointment.professional_id != current_user.id
        redirect_to admin_root_path, alert: "Access Denied"
      end
    end
  end
end
