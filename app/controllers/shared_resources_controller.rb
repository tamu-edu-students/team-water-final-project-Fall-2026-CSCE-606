class SharedResourcesController < ReservationsController
  before_action :require_household_admin

  def create
    @shared_resource = @household.shared_resources.build(params.require(:shared_resource).permit(:name, :description))
    if SharedResource.transaction(requires_new: true) { @shared_resource.save }
      redirect_to household_reservations_path(@household, anchor: "booking-form"), notice: "Shared resource added. It is ready to book."
    else
      render_resource_errors
    end
  rescue ActiveRecord::RecordNotUnique
    @shared_resource.errors.add(:name, "has already been taken")
    render_resource_errors
  end

  private

  def require_household_admin
    head :forbidden unless @household.admin?(current_user)
  end

  def render_resource_errors
    @reservation = Reservation.new
    load_page
    render "reservations/index", status: :unprocessable_entity
  end
end
