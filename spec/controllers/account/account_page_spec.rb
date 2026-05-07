require "rails_helper"
require "cgi"

RSpec.describe "Account page", type: :request do
  describe "GET /users/edit" do
    it "redirects guests to the sign-in page" do
      get edit_user_registration_path

      expect(response).to redirect_to(new_user_session_path)
    end

    it "shows an Account link in the navigation for signed-in users" do
      user = create(:user)
      sign_in user

      get appointments_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Account")
      expect(response.body).to include(edit_user_registration_path)
    end

    it "shows personal information and security sections for patients" do
      user = create(:user)
      sign_in user

      get edit_user_registration_path
      decoded_body = CGI.unescapeHTML(response.body)

      expect(response).to have_http_status(:ok)
      expect(decoded_body).to include("My account")
      expect(decoded_body).to include("Personal information")
      expect(decoded_body).to include("Password & security")
      expect(decoded_body).not_to include("Professional details")
    end

    it "shows professional details for professionals" do
      user = create(:user, :professional)
      sign_in user

      get edit_user_registration_path

      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Professional details")
      expect(response.body).to include("Profession")
      expect(response.body).to include("Address")
      expect(response.body).to include("City")
      expect(response.body).to include("Zipcode")
    end
  end

  describe "PATCH /users" do
    it "updates shared profile information with the current password" do
      user = create(:user, password: "password123", password_confirmation: "password123")
      sign_in user

      patch user_registration_path, params: {
        user: {
          first_name: "Alice",
          last_name: "Martin",
          phone_number: "+33 6 00 00 00 00",
          age: 31,
          email: user.email,
          current_password: "password123"
        }
      }

      expect(response).to redirect_to(edit_user_registration_path)
      expect(user.reload.first_name).to eq("Alice")
      expect(user.last_name).to eq("Martin")
      expect(user.phone_number).to eq("+33 6 00 00 00 00")
      expect(user.age).to eq(31)
    end

    it "updates professional-specific information for professionals" do
      user = create(
        :user,
        :professional,
        password: "password123",
        password_confirmation: "password123"
      )
      sign_in user

      patch user_registration_path, params: {
        user: {
          first_name: user.first_name,
          last_name: user.last_name,
          phone_number: user.phone_number,
          age: 42,
          email: user.email,
          profession: "Physiotherapist",
          address: "42 Rue de la Sante",
          city: "Lille",
          zipcode: "59000",
          current_password: "password123"
        }
      }

      expect(response).to redirect_to(edit_user_registration_path)

      user.reload
      expect(user.profession).to eq("Physiotherapist")
      expect(user.address).to eq("42 Rue de la Sante")
      expect(user.city).to eq("Lille")
      expect(user.zipcode).to eq("59000")
    end

    it "does not update the password when the current password is wrong" do
      user = create(:user, password: "password123", password_confirmation: "password123")
      sign_in user

      patch user_registration_path, params: {
        user: {
          email: user.email,
          password: "newpassword123",
          password_confirmation: "newpassword123",
          current_password: "wrong-password"
        }
      }

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.body).to include("Current password")
      expect(user.reload.valid_password?("password123")).to be(true)
      expect(user.valid_password?("newpassword123")).to be(false)
    end
  end
end
