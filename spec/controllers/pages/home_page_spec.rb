require "rails_helper"

RSpec.describe "Home page", type: :request do
  it "shows a button-style log in call to action for guests" do
    get root_path

    expect(response).to have_http_status(:ok)
    expect(response.body).to include(%(href="#{new_user_session_path}"))
    expect(response.body).to include("Log in")
    expect(response.body).to include("rounded-full bg-slate-900")
  end

  it "redirects signed-in patients to their appointments workspace" do
    user = create(:user)
    sign_in user

    get root_path

    expect(response).to redirect_to(appointments_path)
  end

  it "redirects signed-in professionals to the admin dashboard" do
    user = create(:user, :professional)
    sign_in user

    get root_path

    expect(response).to redirect_to(admin_root_path)
  end
end
