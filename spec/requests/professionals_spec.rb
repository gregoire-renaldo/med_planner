require 'rails_helper'

RSpec.describe "Professionals", type: :request do
  describe "GET /professionals" do
    let!(:pro1) { create(:user, :professional, first_name: "John", last_name: "Doe", profession: "Doctor", city: "Paris") }
    let!(:pro2) { create(:user, :professional, first_name: "Jane", last_name: "Smith", profession: "Nurse", city: "Lyon") }
    let!(:patient) { create(:user) }

    it "returns http success" do
      get professionals_path
      expect(response).to have_http_status(:success)
    end

    it "displays list of professionals" do
      get professionals_path
      expect(response.body).to include("John Doe")
      expect(response.body).to include("Jane Smith")
    end

    it "filters by query" do
      get professionals_path, params: { query: "Paris" }
      expect(response.body).to include("John Doe")
      expect(response.body).not_to include("Jane Smith")
    end

    it "filters by profession" do
      get professionals_path, params: { query: "Nurse" }
      expect(response.body).to include("Jane Smith")
      expect(response.body).not_to include("John Doe")
    end
  end

  describe "GET /professionals/:id" do
    let!(:pro) { create(:user, :professional) }

    it "returns http success" do
      get professional_path(pro)
      expect(response).to have_http_status(:success)
    end

    it "displays professional details" do
      get professional_path(pro)
      expect(response.body).to include(pro.name)
      expect(response.body).to include(pro.profession)
    end
  end
end
