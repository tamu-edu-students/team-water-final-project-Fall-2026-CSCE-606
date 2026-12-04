class HouseholdsController < ApplicationController
  before_action :require_login
  before_action :set_household, only: %i[show regenerate_invite_code leave]

  def index
    redirect_to root_path
  end

  def new
    @household = Household.new
  end

  def create
    @household = Household.new(household_params)
    @household.creator = current_user

    ActiveRecord::Base.transaction do
      @household.save!

      @household.household_memberships.create!(
        user: current_user,
        role: "admin"
      )

      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "membership",
        action: "created",
        subject_name: @household.name,
        description: "Created the household"
      )
    end

    redirect_to household_rules_path(@household), notice: "Household created successfully!"
  rescue ActiveRecord::RecordInvalid
    render :new, status: :unprocessable_content
  end

  def show
    redirect_to household_rules_path(@household)
  end

  def regenerate_invite_code
   unless @household.admin?(current_user)
     return redirect_to household_rules_path(@household),
                        alert: "Only an admin can regenerate invitation codes."
   end

   @household.with_lock do
     @household.regenerate_invite_code

     HouseholdActivityLogger.log(
       household: @household,
       actor: current_user,
       category: "membership",
       action: "regenerated",
       subject_name: "Invitation code",
       description: "Regenerated the household invitation code"
     )
   end

   redirect_to household_rules_path(@household),
               notice: "Old invitation code revoked. A new code has been generated."
  end

  def leave
  result = nil

  @household.with_lock do
    membership = @household.household_memberships.find_by!(
      user: current_user
    )

    remaining = @household.household_memberships
                          .where.not(id: membership.id)

    if remaining.none?
      result = :last_member

    elsif membership.role == "admin" && !remaining.exists?(role: "admin")
      # The last admin must choose a successor before leaving.
      successor = remaining.find_by(
        user_id: params[:successor_user_id]
      )

      if successor.nil?
        result = :invalid_successor
      else
        successor.update!(role: "admin")

        HouseholdActivityLogger.log(
          household: @household,
          actor: current_user,
          category: "membership",
          action: "promoted",
          subject_name: successor.user.name,
          description: "Appointed #{successor.user.name} as household admin"
        )
        membership.destroy!
        result = :left
      end

    else
      # Ordinary members, or admins when another admin remains.
      membership.destroy!
      result = :left
    end

    if result == :left
      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "membership",
        action: "left",
        subject_name: current_user.name,
        description: "Left the household"
      )
    end
  end

  case result
  when :last_member
    redirect_to household_rules_path(@household),
                alert: "You cannot leave as the last household member."

  when :invalid_successor
    redirect_to household_rules_path(@household),
                alert: "Please select a valid roommate as the next admin."

  when :left
    redirect_to root_path,
                notice: "You have successfully left the household."
  end
end

  private

  def household_params
    params.require(:household).permit(:name)
  end

  def set_household
    @household = current_user.households.find(params[:id])
    session[:current_household_id] = @household.id if @household.persisted?
  end
end
