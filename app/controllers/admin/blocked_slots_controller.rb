class Admin::BlockedSlotsController < ApplicationController
  before_action :authorize_admin
  before_action :set_blocked_slot, only: [:edit, :update, :destroy]

  def index
    @blocked_slots = BlockedSlot.where("end_time >= ?", Time.current).order(:start_time)
    @past_blocked_slots = BlockedSlot.where("end_time < ?", Time.current).order(start_time: :desc).limit(10)
  end

  def new
    @blocked_slot = BlockedSlot.new
  end

  def create
    @blocked_slot = BlockedSlot.new(blocked_slot_params)
    
    if @blocked_slot.save
      redirect_to admin_blocked_slots_path, notice: 'Time slot blocked successfully.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @blocked_slot.update(blocked_slot_params)
      redirect_to admin_blocked_slots_path, notice: 'Blocked slot updated successfully.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @blocked_slot.destroy
    redirect_to admin_blocked_slots_path, notice: 'Blocked slot removed successfully.'
  end

  private

  def set_blocked_slot
    @blocked_slot = BlockedSlot.find(params[:id])
  end

  def blocked_slot_params
    params.require(:blocked_slot).permit(:start_time, :end_time, :reason)
  end

  def authorize_admin
    unless current_user&.admin?
      flash[:alert] = "You are not authorized to access this page."
      redirect_to root_path
    end
  end
end
