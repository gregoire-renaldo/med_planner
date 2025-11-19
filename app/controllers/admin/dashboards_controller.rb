module Admin
  class DashboardsController < BaseController
    def index
      start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : Date.today
      view_mode = params[:view_mode] || 'month'
      
      @start_date = start_date
      @view_mode = view_mode
      
      # Calculate date range based on view mode
      if view_mode == 'week'
        week_start = start_date.beginning_of_week
        range_start = week_start
        range_end = week_start.end_of_week
      else # month view
        range_start = start_date.beginning_of_month
        range_end = start_date.end_of_month
      end
      
      @appointments = Appointment.where(start_time: range_start.beginning_of_day..range_end.end_of_day)
                                 .includes(:user)
                                 .order(:start_time)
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
