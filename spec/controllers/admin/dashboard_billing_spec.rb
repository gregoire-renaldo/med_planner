require "rails_helper"

RSpec.describe "Admin dashboard billing", type: :request do
  let(:professional) do
    create(
      :user,
      :professional,
      first_name: "Sarah",
      last_name: "Johnson",
      profession: "General Practitioner",
      address: "123 Medical Street",
      city: "Paris",
      zipcode: "75001"
    )
  end
  let(:other_professional) { create(:user, :professional, first_name: "Marc", last_name: "Lopez") }

  def month_time(day, hour)
    Time.zone.local(Date.current.year, Date.current.month, day, hour, 0, 0)
  end

  describe "GET /admin as a professional" do
    it "shows a visible billing overview and queue for the professional's billable appointments" do
      Setting.instance(professional).update!(hourly_rate: 95.0)

      to_bill = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(5, 10),
        appointment_for_first_name: "Alice",
        appointment_for_last_name: "Martin",
        category: :liberal
      )

      draft_appointment = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(8, 11),
        appointment_for_first_name: "Bruno",
        appointment_for_last_name: "Petit",
        category: :liberal
      )
      Invoice.create!(appointment: draft_appointment, amount: 95.0, status: :draft)

      sent_appointment = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(12, 14),
        appointment_for_first_name: "Claire",
        appointment_for_last_name: "Durand",
        category: :liberal
      )
      Invoice.create!(appointment: sent_appointment, amount: 110.0, status: :sent)

      paid_appointment = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(15, 15),
        appointment_for_first_name: "David",
        appointment_for_last_name: "Moreau",
        category: :liberal
      )
      Invoice.create!(appointment: paid_appointment, amount: 120.0, status: :paid)

      pending_appointment = create(
        :appointment,
        professional: professional,
        start_time: month_time(19, 9),
        appointment_for_first_name: "Eva",
        appointment_for_last_name: "Leroy",
        category: :liberal
      )

      social_security_appointment = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(23, 13),
        appointment_for_first_name: "Fred",
        appointment_for_last_name: "Michel",
        category: :social_security
      )

      outsider_billable = create(
        :appointment,
        :confirmed,
        professional: other_professional,
        start_time: month_time(18, 10),
        appointment_for_first_name: "Gina",
        appointment_for_last_name: "Lopez",
        category: :liberal
      )

      sign_in professional

      get admin_root_path, params: { start_date: Date.current.beginning_of_month.to_s }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Billing overview")
      expect(response.body).to include("Billing queue")
      expect(response.body).to include("1 appointment ready to invoice")
      expect(response.body).to include("1 draft invoice")
      expect(response.body).to include("1 sent invoice")
      expect(response.body).to include("1 paid invoice")
      expect(response.body).to include("Alice Martin")
      expect(response.body).to include("Bruno Petit")
      expect(response.body).to include("Claire Durand")
      expect(response.body).to include("David Moreau")
      expect(response.body).to include("Create invoice")
      expect(response.body).to include("Open draft")
      expect(response.body).to include("View invoice")
      expect(response.body).to include(admin_appointment_invoice_path(to_bill))
      expect(response.body).to include(admin_appointment_invoice_path(draft_appointment))
      expect(response.body).to include(admin_appointment_invoice_path(sent_appointment))
      expect(response.body).to include(admin_appointment_invoice_path(paid_appointment))
      expect(response.body).not_to include(admin_appointment_invoice_path(pending_appointment))
      expect(response.body).not_to include(admin_appointment_invoice_path(social_security_appointment))
      expect(response.body).not_to include(admin_appointment_invoice_path(outsider_billable))
    end
  end

  describe "GET /admin as an admin" do
    it "shows billable appointments from every professional" do
      own_billable = create(
        :appointment,
        :confirmed,
        professional: professional,
        start_time: month_time(8, 10),
        appointment_for_first_name: "Helene",
        appointment_for_last_name: "Noel",
        category: :liberal
      )
      other_billable = create(
        :appointment,
        :confirmed,
        professional: other_professional,
        start_time: month_time(9, 11),
        appointment_for_first_name: "Ines",
        appointment_for_last_name: "Roux",
        category: :liberal
      )

      sign_in create(:user, :admin)

      get admin_root_path, params: { start_date: Date.current.beginning_of_month.to_s }

      expect(response).to have_http_status(:ok)
      expect(response.body).to include(admin_appointment_invoice_path(own_billable))
      expect(response.body).to include(admin_appointment_invoice_path(other_billable))
    end
  end
end
