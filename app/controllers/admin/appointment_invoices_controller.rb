module Admin
  class AppointmentInvoicesController < BaseController
    before_action :set_appointment
    before_action :authorize_appointment
    before_action :ensure_billable_appointment!
    before_action :set_invoice

    def show
    end

    def update
      if @invoice.update(invoice_params)
        redirect_to admin_appointment_invoice_path(@appointment), notice: "Invoice updated."
      else
        render :show, status: :unprocessable_content
      end
    end

    def download
      @invoice.update!(file_path: @invoice.pdf_filename)

      send_data(
        InvoicePdf.new(@invoice).render,
        filename: @invoice.pdf_filename,
        type: "application/pdf",
        disposition: "attachment"
      )
    end

    private

    def set_appointment
      @appointment = Appointment.find(params[:appointment_id])
    end

    def set_invoice
      @invoice = @appointment.invoice || @appointment.create_invoice!
    end

    def authorize_appointment
      return unless current_user.professional? && @appointment.professional_id != current_user.id

      redirect_to admin_root_path, alert: "Access Denied"
    end

    def ensure_billable_appointment!
      return if @appointment.confirmed? && @appointment.liberal?

      redirect_to admin_root_path, alert: "Invoices are only available for confirmed liberal appointments."
    end

    def invoice_params
      params.require(:invoice).permit(:amount, :status)
    end
  end
end
