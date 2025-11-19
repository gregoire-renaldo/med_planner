module Admin
  class DashboardsController < BaseController
    def index
      @appointments = Appointment.where(start_time: params.fetch(:start_date, Date.today).beginning_of_month.beginning_of_week..params.fetch(:start_date, Date.today).end_of_month.end_of_week)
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
