class ProfessionalsController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :index, :show ]

  def index
    @professionals = User.professionals

    if params[:query].present?
      sql_query = "first_name ILIKE :query OR last_name ILIKE :query OR profession ILIKE :query OR city ILIKE :query"
      @professionals = @professionals.where(sql_query, query: "%#{params[:query]}%")
    end
  end

  def show
    @professional = User.professionals.find(params[:id])
  end
end
