# app/controllers/expenses_controller.rb
class ExpensesController < ApplicationController
  before_action :require_login
  before_action :set_household
  before_action :check_membership
  before_action :generate_recurring, only: [ :index, :show ]
  before_action :set_expense, only: [ :edit, :update, :destroy ]
  before_action :require_creator, only: [ :edit, :update, :destroy ]

  def index
    @expenses = @household.expenses
                          .includes(:created_by, :expense_participants)
                          .order(expense_date: :desc, created_at: :desc)
    @expense = @household.expenses.build
    @analytics = ExpenseAnalytics.new(@household, current_user, months: params[:months])
  end

  def new
    date = calendar_date
    @expense = @household.expenses.build(expense_date: date, due_date: date)
  end

  def create
    @expense = @household.expenses.build(expense_params)
    @expense.created_by = current_user

    success = false
    Expense.transaction do
      success = @expense.save && apply_split
      raise ActiveRecord::Rollback unless success

      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "expenses",
        action: "created",
        subject_name: @expense.title,
        description: "Created expense: #{@expense.title}"
      )
    end

    if success
      HouseholdNotificationDispatcher.expense_created(
        expense: @expense,
        actor: current_user
      )
      redirect_to household_expense_path(@household, @expense), notice: "Expense was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @expense = @household.expenses
                        .includes(:created_by, expense_participants: :user)
                        .find(params[:id])
  end

  def edit
  end

  def update
    @expense.assign_attributes(expense_params)

    success = false
    Expense.transaction do
      success = @expense.valid? && update_shares && @expense.save
      raise ActiveRecord::Rollback unless success

      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "expenses",
        action: "updated",
        subject_name: @expense.title,
        description: "Updated expense: #{@expense.title}"
      )
    end

    if success
      redirect_to household_expense_path(@household, @expense), notice: "Expense was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    Expense.transaction do
      title = @expense.title
      @expense.destroy!

      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "expenses",
        action: "deleted",
        subject_name: title,
        description: "Deleted expense: #{title}"
      )
    end
    redirect_to household_expenses_path(@household), notice: "Expense was deleted."
  end

  def mark_paid
    @expense = @household.expenses.find(params[:id])
    @participant = @expense.expense_participants.find(params[:participant_id])

    if @participant.user == current_user
      @participant.with_lock do
        unless @participant.payment_status == "paid"
          @participant.mark_as_paid!

          HouseholdActivityLogger.log(
            household: @household,
            actor: current_user,
            category: "expenses",
            action: "paid",
            subject_name: @expense.title,
            description: "Marked own payment as paid: #{@expense.title}"
          )
        end
      end
      redirect_back(fallback_location: household_expenses_path(@household),
                    notice: "Payment marked as complete.")
    else
      redirect_back(fallback_location: household_expenses_path(@household),
                    alert: "You can only mark your own payments.")
    end
  end

  helper_method :selected_member_ids, :split_type, :custom_split_value

  private

  def generate_recurring
    Expense.generate_recurring(@household.expenses)
  end

  def update_shares
    if split_type == "keep"
      !@expense.amount_changed? || @expense.rescale_shares
    else
      @expense.replace_split { apply_split }
    end
  end

  def set_expense
    @expense = @household.expenses.find(params[:id])
  end

  def require_creator
    unless @expense.created_by == current_user
      redirect_to household_expense_path(@household, @expense),
                  alert: "Only the person who created this expense can change it."
    end
  end

  def set_household
    @household = Household.find(params[:household_id])
  end

  def check_membership
    unless @household.users.include?(current_user)
      redirect_to root_path, alert: "You are not a member of this household"
      return
    end

    session[:current_household_id] = @household.id if @household.persisted?
  end

  def expense_params
    params.require(:expense).permit(:title, :description, :amount, :expense_date, :due_date, :recurrence)
  end

  def calendar_date
    return if params[:calendar_date].blank?

    Date.iso8601(params[:calendar_date])
  rescue Date::Error
    raise ActionController::BadRequest, "calendar_date must be an ISO 8601 date"
  end

  def selected_member_ids
    @selected_member_ids ||=
      if params.key?(:selected_members)
        Array(params[:selected_members]).reject(&:blank?).map(&:to_s)
      elsif action_name.in?(%w[edit update])
        @expense.expense_participants.pluck(:user_id).map(&:to_s)   # edit: current members
      else
        @household.users.pluck(:id).map(&:to_s)                     # new/create: everyone
      end
  end

  def split_type
    @split_type ||= begin
      default = action_name.in?(%w[edit update]) ? "keep" : "equal"
      params[:split_type].presence_in(%w[keep equal custom]) || default
    end
  end

  def custom_split_value(user_id)
    submitted = params.dig(:custom_splits, user_id.to_s).presence
    return submitted if submitted
    return 0 unless action_name.in?(%w[edit update])

    share = @expense.expense_participants.find { |p| p.user_id == user_id }
    return 0 unless share && @expense.amount.to_d.positive?

    (share.amount_owed * 100 / @expense.amount).round(2)   # current share as a percentage
  end

  def apply_split
    if split_type == "custom"
      splits = params[:custom_splits]&.to_unsafe_h || {}
      @expense.split_custom(splits, selected_member_ids)
    else
      @expense.split_equally(selected_member_ids)
    end
  end
end
