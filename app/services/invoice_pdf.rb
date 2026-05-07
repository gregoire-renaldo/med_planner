class InvoicePdf
  def initialize(invoice)
    @invoice = invoice
  end

  def render
    Prawn::Document.new(compress: false) do |pdf|
      pdf.text "INVOICE", size: 26, style: :bold
      pdf.move_down 18
      pdf.text "Invoice file: #{@invoice.pdf_filename}"
      pdf.text "Appointment ID: #{@invoice.appointment.id}"
      pdf.text "Patient: #{@invoice.appointment.user.name}"
      pdf.text "Professional: #{@invoice.appointment.professional.name}"
      pdf.text "Date: #{@invoice.appointment.start_time.strftime("%Y-%m-%d %H:%M")}"
      pdf.text "Status: #{@invoice.status}"
      pdf.text format("Amount: %.2f", @invoice.amount.to_f)
    end.render
  end
end
