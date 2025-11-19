module Admin
  class DashboardsController < BaseController
    def index
      start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : Date.today
      @appointments = Appointment.where(start_time: start_date.beginning_of_month.beginning_of_week..start_date.end_of_month.end_of_week)
    end
    
    def settings
      @setting = Setting.instance
    end
    
    def update_settings
      @setting = Setting.instance
      if @setting.update(setting_params)
        redirect_to admin_root_path, notice: "Settings updated"
      else
        render :settings
      end
    end

    private
    def setting_params
      params.require(:setting).permit(:auto_accept, :appointment_duration, :start_hour, :end_hour, :hourly_rate, available_weekdays: [])
    end
  end
end
