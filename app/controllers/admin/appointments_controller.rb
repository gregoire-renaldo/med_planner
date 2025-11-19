module Admin
  class AppointmentsController < BaseController
    def confirm
      @appointment = Appointment.find(params[:id])
      @appointment.update(status: :confirmed)
      AppointmentMailer.with(appointment: @appointment).confirmation_email.deliver_later
      redirect_to admin_root_path, notice: "Appointment confirmed"
    end

    def cancel
      @appointment = Appointment.find(params[:id])
      @appointment.update(status: :canceled)
      redirect_to admin_root_path, notice: "Appointment canceled"
    end

    def generate_invoice
      @appointment = Appointment.find(params[:id])
      return unless @appointment.liberal?

      pdf = Prawn::Document.new do
        text "INVOICE", size: 30, style: :bold
        move_down 20
        text "Patient: #{@appointment.user.name}"
        text "Date: #{@appointment.start_time}"
        text "Amount: 0{Setting.instance.hourly_rate}"
      end

      send_data pdf.render, filename: "invoice_#{@appointment.id}.pdf", type: "application/pdf"
    end
  end
end
