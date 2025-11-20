class Admin::ScheduleRulesController < ApplicationController
  before_action :authorize_admin
  before_action :set_schedule_rule, only: [:edit, :update, :destroy, :toggle_active]

  def index
    @schedule_rules = ScheduleRule.order(:day_of_week, :start_time)
  end

  def new
    @schedule_rule = ScheduleRule.new
  end

  def create
    @schedule_rule = ScheduleRule.new(schedule_rule_params)
    
    if @schedule_rule.save
      redirect_to admin_schedule_rules_path, notice: 'Schedule rule created successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @schedule_rule.update(schedule_rule_params)
      redirect_to admin_schedule_rules_path, notice: 'Schedule rule updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @schedule_rule.destroy
    redirect_to admin_schedule_rules_path, notice: 'Schedule rule deleted successfully.'
  end

  def toggle_active
    @schedule_rule.update(active: !@schedule_rule.active)
    redirect_to admin_schedule_rules_path, notice: "Schedule rule #{@schedule_rule.active? ? 'activated' : 'deactivated'}."
  end

  private

  def set_schedule_rule
    @schedule_rule = ScheduleRule.find(params[:id])
  end

  def schedule_rule_params
    params.require(:schedule_rule).permit(:day_of_week, :start_time, :end_time, :active)
  end

  def authorize_admin
    unless current_user&.admin?
      flash[:alert] = "You are not authorized to access this page."
      redirect_to root_path
    end
  end
end
