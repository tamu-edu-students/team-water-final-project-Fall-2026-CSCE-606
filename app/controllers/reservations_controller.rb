class ReservationsController < ApplicationController
  before_action :require_login
  before_action :set_household
  before_action :set_reservation, only: %i[show edit update destroy]
  before_action :require_booking_owner_or_admin, only: %i[edit update destroy]
  rescue_from ActiveRecord::RecordNotFound, with: -> { head :not_found }

  def index
    @reservation = Reservation.new
    load_page
  end

  def new
    @reservation = Reservation.new
    if params[:date].present?
      date = Date.iso8601(params[:date]) rescue Date.current
      @reservation.starts_at = date.in_time_zone.change(hour: 9)
      @reservation.ends_at = @reservation.starts_at + 1.hour
    end
    load_page
    render :index
  end

  def show
    @focused_booking = @reservation
    @reservation = Reservation.new
    load_page
    @reservations = [ @focused_booking ]
    @page = 1
    @has_next_page = false
    render :index
  end

  def create
    @reservation = Reservation.new(booking_attributes.merge(user: current_user))
    persist_booking("Reservation booked.")
  end

  def edit
    load_page
    render :index
  end

  def update
    @reservation.assign_attributes(booking_attributes)
    persist_booking("Reservation updated.")
  end

  def destroy
    @reservation.destroy!
    redirect_to household_reservations_path(@household), notice: "Reservation cancelled. The slot is available again.", status: :see_other
  end

  private

  def set_household
    @household = current_user.households.find(params[:household_id])
    session[:current_household_id] = @household.id
  end

  def set_reservation
    @reservation = @household.reservations.find(params[:id])
  end

  def require_booking_owner_or_admin
    head :forbidden unless @reservation.manageable_by?(current_user)
  end

  def booking_attributes
    attributes = params.require(:reservation).permit(:shared_resource_id, :starts_at, :ends_at, :purpose).to_h
    resource_id = attributes.delete("shared_resource_id")
    resource = @household.shared_resources.find(resource_id) if resource_id.present?
    attributes.merge(shared_resource: resource)
  end

  def persist_booking(message)
    if @reservation.save_booking
      redirect_to household_reservation_path(@household, @reservation), notice: message
    else
      load_page
      render :index, status: :unprocessable_entity
    end
  end

  def load_page
    @resources = @household.shared_resources.order(:name, :id)
    @shared_resource ||= SharedResource.new
    @selected_resource = @resources.find(params[:resource_id]) if params[:resource_id].present?
    @period = params[:period] == "past" ? "past" : "upcoming"
    scope = @household.reservations.includes(:user, :shared_resource)
    scope = scope.where(shared_resource: @selected_resource) if @selected_resource
    scope = @period == "past" ? scope.where("ends_at <= ?", Time.current).order(starts_at: :desc) : scope.where("ends_at > ?", Time.current).order(:starts_at)
    @page = [ params[:page].to_i, 1 ].max
    @reservations = scope.order(:id).limit(26).offset((@page - 1) * 25).to_a
    @has_next_page = @reservations.size > 25
    @reservations = @reservations.first(25)
    @resource_admin = @household.admin?(current_user)
  end
end
