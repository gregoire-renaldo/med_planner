require "rails_helper"

RSpec.describe "Admin appointment invoice workflow", type: :request do
  let(:professional) { create(:user, :professional) }
  let(:patient) { create(:user) }
  let(:admin) { create(:user, :admin) }
  let(:appointment) do
    create(
      :appointment,
      :confirmed,
      professional: professional,
      user: patient,
      category: :liberal,
      start_time: Time.zone.parse("2026-05-12 10:00")
    )
  end

  before do
    Setting.instance(professional).update!(hourly_rate: 95.0)
  end

  describe "GET /admin/appointments/:appointment_id/invoice" do
    it "creates a draft invoice with the professional rate for admins" do
      sign_in admin

      expect {
        get admin_appointment_invoice_path(appointment)
      }.to change(Invoice, :count).by(1)

      expect(response).to have_http_status(:ok)
      expect(appointment.reload.invoice).to be_draft
      expect(appointment.invoice.amount.to_f).to eq(95.0)
      expect(response.body).to include("Invoice")
      expect(response.body).to match(/95(?:\.0+)?/)
    end

    it "reuses the existing invoice instead of creating a new one" do
      existing_invoice = Invoice.create!(appointment: appointment, amount: 120.0, status: :sent)
      sign_in admin

      expect {
        get admin_appointment_invoice_path(appointment)
      }.not_to change(Invoice, :count)

      expect(response).to have_http_status(:ok)
      expect(appointment.reload.invoice.id).to eq(existing_invoice.id)
      expect(response.body).to match(/120(?:\.0+)?/)
    end

    it "allows professionals to access their own appointment invoice" do
      sign_in professional

      get admin_appointment_invoice_path(appointment)

      expect(response).to have_http_status(:ok)
    end

    it "denies professionals from another professional's appointments" do
      outsider = create(:user, :professional)
      sign_in outsider

      get admin_appointment_invoice_path(appointment)

      expect(response).to redirect_to(admin_root_path)
      expect(flash[:alert]).to eq("Access Denied")
    end

    it "denies patients from the invoice workflow" do
      sign_in patient

      get admin_appointment_invoice_path(appointment)

      expect(response).to redirect_to(root_path)
      expect(flash[:alert]).to eq("Access Denied")
    end

    it "rejects appointments that are not billable" do
      non_billable = create(
        :appointment,
        :confirmed,
        professional: professional,
        user: patient,
        category: :social_security
      )
      sign_in admin

      expect {
        get admin_appointment_invoice_path(non_billable)
      }.not_to change(Invoice, :count)

      expect(response).to redirect_to(admin_root_path)
      expect(flash[:alert]).to eq("Invoices are only available for confirmed liberal appointments.")
    end
  end

  describe "PATCH /admin/appointments/:appointment_id/invoice" do
    it "updates the invoice amount and status" do
      invoice = Invoice.create!(appointment: appointment, amount: 95.0, status: :draft)
      sign_in admin

      patch admin_appointment_invoice_path(appointment), params: {
        invoice: {
          amount: 140.0,
          status: "paid"
        }
      }

      expect(response).to redirect_to(admin_appointment_invoice_path(appointment))
      expect(invoice.reload.amount.to_f).to eq(140.0)
      expect(invoice).to be_paid
    end

    it "renders the invoice page when the update is invalid" do
      Invoice.create!(appointment: appointment, amount: 95.0, status: :draft)
      sign_in admin

      patch admin_appointment_invoice_path(appointment), params: {
        invoice: {
          amount: -5,
          status: "paid"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Invoice")
    end
  end

  describe "GET /admin/appointments/:appointment_id/invoice/download" do
    it "downloads a PDF built from the saved invoice data" do
      invoice = Invoice.create!(appointment: appointment, amount: 87.5, status: :paid)
      Setting.instance(professional).update!(hourly_rate: 140.0)
      sign_in admin

      get download_admin_appointment_invoice_path(appointment)

      expect(response).to have_http_status(:ok)
      expect(response.media_type).to eq("application/pdf")
      expect(response.headers["Content-Disposition"]).to include(invoice.pdf_filename)
      expect(response.body).to include("416d6f756e743a2038372e3530")
      expect(response.body).to include("5374617475733a2070616964")
      expect(response.body).not_to include("3134302e30")
      expect(invoice.reload.file_path).to eq(invoice.pdf_filename)
    end
  end

  describe "GET /admin" do
    it "links confirmed liberal appointments to the invoice workflow" do
      sign_in admin

      get admin_root_path, params: { start_date: appointment.start_time.to_date.to_s }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Manage invoice")
      expect(response.body).to include(admin_appointment_invoice_path(appointment))
    end
  end
end
