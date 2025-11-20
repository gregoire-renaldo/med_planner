module Admin
  class BaseController < ApplicationController
    before_action :ensure_admin!

    private
    def ensure_admin!
      redirect_to root_path, alert: "Access Denied" unless current_user.admin? || current_user.professional?
    end
  end
end
