require "rails_helper"

RSpec.describe ProfessionalsController, type: :controller do
  render_views

  describe "GET #index" do
    let!(:pro1) do
      create(:user, :professional, first_name: "John", last_name: "Doe", profession: "Doctor", city: "Paris")
    end
    let!(:pro2) do
      create(:user, :professional, first_name: "Jane", last_name: "Smith", profession: "Nurse", city: "Lyon")
    end
    let!(:patient) { create(:user) }

    it "returns a success response" do
      get :index, params: {}

      expect(response).to have_http_status(:success)
    end

    it "loads only professionals" do
      get :index, params: {}

      professionals = controller.instance_variable_get(:@professionals)

      expect(professionals).to match_array([ pro1, pro2 ])
      expect(professionals).not_to include(patient)
    end

    it "displays the list of professionals" do
      get :index, params: {}

      expect(response.body).to include("John Doe")
      expect(response.body).to include("Jane Smith")
    end

    it "filters by query" do
      get :index, params: { query: "Paris" }

      professionals = controller.instance_variable_get(:@professionals)

      expect(professionals).to contain_exactly(pro1)
      expect(response.body).to include("John Doe")
      expect(response.body).not_to include("Jane Smith")
    end

    it "filters by profession" do
      get :index, params: { query: "Nurse" }

      professionals = controller.instance_variable_get(:@professionals)

      expect(professionals).to contain_exactly(pro2)
      expect(response.body).to include("Jane Smith")
      expect(response.body).not_to include("John Doe")
    end
  end

  describe "GET #show" do
    let!(:professional) { create(:user, :professional) }

    it "returns a success response" do
      get :show, params: { id: professional.id }

      expect(response).to have_http_status(:success)
    end

    it "assigns the requested professional" do
      get :show, params: { id: professional.id }

      expect(controller.instance_variable_get(:@professional)).to eq(professional)
    end

    it "displays professional details" do
      get :show, params: { id: professional.id }

      expect(response.body).to include(professional.name)
      expect(response.body).to include(professional.profession)
    end
  end
end
