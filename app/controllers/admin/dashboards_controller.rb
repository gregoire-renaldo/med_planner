module Admin
  class DashboardsController < BaseController
    def index
      start_date = params[:start_date].present? ? Date.parse(params[:start_date]) : Date.today
      view_mode = params[:view_mode] || "month"

      @start_date = start_date
      @view_mode = view_mode

      if view_mode == "week"
        week_start = start_date.beginning_of_week
        range_start = week_start
        range_end = week_start.end_of_week
      else
        range_start = start_date.beginning_of_month
        range_end = start_date.end_of_month
      end

      appointments_scope = Appointment.where(start_time: range_start.beginning_of_day..range_end.end_of_day)

      if current_user.professional?
        appointments_scope = appointments_scope.where(professional_id: current_user.id)
      end

      @appointments = appointments_scope.includes(:user, :professional, :invoice).order(:start_time)
      @billing_rows = build_billing_rows(@appointments)
      @billing_counts = {
        to_bill: @billing_rows.count { |row| row[:state] == :to_bill },
        draft: @billing_rows.count { |row| row[:state] == :draft },
        sent: @billing_rows.count { |row| row[:state] == :sent },
        paid: @billing_rows.count { |row| row[:state] == :paid }
      }
    end

    def settings
      @setting = Setting.instance(current_user.professional? ? current_user : nil)
    end

    def update_settings
      @setting = Setting.instance(current_user.professional? ? current_user : nil)
      if @setting.update(setting_params)
        redirect_to admin_root_path, notice: "Settings updated"
      else
        render :settings
      end
    end

    private

    def build_billing_rows(appointments)
      appointments.filter_map do |appointment|
        next unless appointment.confirmed? && appointment.liberal?

        invoice = appointment.invoice
        state = invoice&.status&.to_sym || :to_bill

        {
          appointment: appointment,
          invoice: invoice,
          state: state,
          amount: invoice&.amount || Setting.instance(appointment.professional).hourly_rate
        }
      end.sort_by { |row| row[:appointment].start_time }
    end

    def setting_params
      params.require(:setting).permit(:auto_accept, :appointment_duration, :start_hour, :end_hour, :hourly_rate, available_weekdays: [])
    end
  end
end
