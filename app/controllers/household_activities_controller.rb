class HouseholdActivitiesController < ApplicationController
  before_action :require_login
  before_action :set_household

  def index
    category = params[:category].to_s

    if category.present? &&
        HouseholdActivityQuery::CATEGORIES.exclude?(category)
      return render json: {
        error: "Invalid activity category."
      }, status: :bad_request
    end

    result = HouseholdActivityQuery.new(
      household: @household,
      category: category,
      search: params[:search],
      page: params[:page]
    ).call

    render json: result
  end

  private

  def set_household
    @household = current_user.households.find(params[:household_id])
  end
end
