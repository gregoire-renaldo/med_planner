require "rails_helper"

RSpec.describe AppointmentsController, type: :routing do
  describe "routing" do
    it "routes to #index" do
      expect(get: "/appointments").to route_to("appointments#index")
    end

    it "routes to #new" do
      expect(get: "/appointments/new").to route_to("appointments#new")
    end

    it "routes to #create" do
      expect(post: "/appointments").to route_to("appointments#create")
    end

    it "routes to #availabilities" do
      expect(get: "/appointments/availabilities").to route_to("appointments#availabilities")
    end

    it "routes to #export_ics" do
      expect(get: "/appointments/1/export_ics").to route_to("appointments#export_ics", id: "1")
    end
  end
end
