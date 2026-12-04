class RulesController < ApplicationController
  before_action :require_login
  before_action :set_household
  before_action :check_membership
  before_action :set_rule, only: %i[show vote amend create_amendment history]
  before_action :require_approved_rule, only: %i[amend create_amendment]

  def index
    @approved_rules = @household.rules.active_agreements.order(approved_at: :desc)
    @open_proposals = @household.rules.proposed.includes(:created_by, :rule_votes).order(created_at: :desc)
    @past_proposals = @household.rules.where(status: %w[rejected archived]).order(updated_at: :desc)
  end

  def new
    @rule = @household.rules.build
  end

  def create
    @rule = @household.rules.build(rule_params)
    @rule.created_by = current_user

    saved = Rule.transaction do
      @rule.save.tap do |ok|
        if ok
          HouseholdActivityLogger.log(
            household: @household,
            actor: current_user,
            category: "rules",
            action: "proposed",
            subject_name: @rule.title,
            description: "Proposed household rule: #{@rule.title}"
          )
        end
      end
    end

    if saved
      if @rule.status == "proposed"
        HouseholdNotificationDispatcher.rule_proposed(
          rule: @rule,
          actor: current_user
        )
      end

      redirect_to household_rules_path(@household), notice: "Rule proposal was successfully submitted."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @revisions = @rule.rule_revisions.order(version: :desc)
  end

  def vote
    decision = params[:decision]

    if @rule.status != "proposed"
      redirect_to household_rules_path(@household), alert: "Voting on this proposal is already closed."
    elsif @rule.voted_by?(current_user)
      redirect_to household_rules_path(@household), alert: "You have already voted on this proposal."
    elsif %w[approve reject].exclude?(decision)
      redirect_to household_rules_path(@household), alert: "Invalid vote option."
    else
      recorded = @rule.with_lock do
        if @rule.voted_by?(current_user)
          false
        else
          @rule.cast_vote!(current_user, decision).tap do |ok|
            if ok
              HouseholdActivityLogger.log(
                household: @household,
                actor: current_user,
                category: "rules",
                action: "voted",
                subject_name: @rule.title,
                description: "Voted on rule proposal: #{@rule.title}"
              )
            end
          end
        end
      end

      if recorded
        redirect_to household_rules_path(@household), notice: "Your vote has been recorded."
      else
        redirect_to household_rules_path(@household), alert: "Unable to record your vote."
      end
    end
  end

  def amend
    @parent_rule = @rule
    @rule = @household.rules.build(
      parent_rule: @parent_rule,
      title: "Amendment: #{@parent_rule.title}",
      category: @parent_rule.category,
      description: @parent_rule.description
    )
  end

  def create_amendment
    @parent_rule = @rule
    @rule = @household.rules.build(amendment_params)
    @rule.created_by = current_user
    @rule.parent_rule = @parent_rule
    @rule.title = "Amendment: #{@parent_rule.title}" if @rule.title.blank?
    @rule.category = @parent_rule.category

    saved = Rule.transaction do
      @rule.save.tap do |ok|
        if ok
          HouseholdActivityLogger.log(
            household: @household,
            actor: current_user,
            category: "rules",
            action: "amended",
            subject_name: @parent_rule.title,
            description: "Proposed amendment to rule: #{@parent_rule.title}"
          )
        end
      end
    end

    if saved
      if @rule.status == "proposed"
        HouseholdNotificationDispatcher.rule_proposed(
          rule: @rule,
          actor: current_user
        )
      end

      redirect_to household_rules_path(@household), notice: "Amendment proposal was successfully submitted."
    else
      render :amend, status: :unprocessable_entity
    end
  end

  def history
    @revisions = @rule.rule_revisions.order(version: :desc)
  end

  def update_vault
    unless @household.admin?(current_user)
      redirect_to household_rules_path(@household), alert: "Only household admins can update household info and vault details."
      return
    end

    saved = @household.with_lock do
      @household.update(vault_params).tap do |ok|
        if ok
          changes = @household.saved_changes

          if changes.key?("name")
            old_name, new_name = changes["name"]

            HouseholdActivityLogger.log(
              household: @household,
              actor: current_user,
              category: "household",
              action: "updated",
              subject_name: new_name,
              description: "Renamed household from #{old_name} to #{new_name}"
            )
          end

          if changes.except("name", "updated_at").any?
            HouseholdActivityLogger.log(
              household: @household,
              actor: current_user,
              category: "household",
              action: "updated",
              subject_name: "Household vault",
              description: "Updated household information and vault details"
            )
          end
        end
      end
    end

    if saved
      redirect_to household_rules_path(@household), notice: "Household info & vault updated successfully."
    else
      redirect_to household_rules_path(@household), alert: @household.errors.full_messages.to_sentence
    end
  end

  private

  def vault_params
    params.require(:household).permit(
      :name,
      :wifi_ssid,
      :wifi_password,
      :trash_pickup,
      :landlord_hotline,
      :apartment_name,
      :mailing_address,
      :map_link
    )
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

  def set_rule
    @rule = @household.rules.find(params[:id])
  end

  def require_approved_rule
    unless @rule.status == "approved"
      redirect_to household_rules_path(@household), alert: "Only approved rules can be amended."
    end
  end

  def rule_params
    params.require(:rule).permit(:title, :category, :description)
  end

  def amendment_params
    params.require(:rule).permit(:title, :description, :amendment_reason)
  end
end
