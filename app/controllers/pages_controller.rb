class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :home ]

  def home
    return unless user_signed_in?

    redirect_to(authenticated_home_path)
  end

  private

  def authenticated_home_path
    if current_user.admin? || current_user.professional?
      admin_root_path
    else
      appointments_path
    end
  end
end
