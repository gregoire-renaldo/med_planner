require "rails_helper"

RSpec.describe Invoice, type: :model do
  describe "defaults" do
    it "defaults the amount from the professional hourly rate" do
      professional = create(:user, :professional)
      appointment = create(:appointment, :confirmed, professional: professional)
      Setting.instance(professional).update!(hourly_rate: 95.0)

      invoice = described_class.create!(appointment: appointment)

      expect(invoice).to be_draft
      expect(invoice.amount.to_f).to eq(95.0)
    end

    it "keeps an explicitly provided amount" do
      professional = create(:user, :professional)
      appointment = create(:appointment, :confirmed, professional: professional)
      Setting.instance(professional).update!(hourly_rate: 95.0)

      invoice = described_class.create!(appointment: appointment, amount: 120.0, status: :sent)

      expect(invoice.amount.to_f).to eq(120.0)
      expect(invoice).to be_sent
    end
  end

  describe "#pdf_filename" do
    it "returns a stable filename for downloads" do
      appointment = create(:appointment, :confirmed)
      invoice = described_class.create!(appointment: appointment)

      expect(invoice.pdf_filename).to eq("invoice_appointment_#{appointment.id}.pdf")
    end
  end
end
