class ChoresController < ApplicationController
  PENDING_LIMIT = 20
  UPCOMING_DAYS = 14
  UPCOMING_LIMIT = 10

  before_action :require_login
  before_action :set_household
  before_action :set_chore, only: %i[edit update destroy complete]
  before_action :authorize_chore_edit, only: %i[edit update destroy]

  def index
    @chores = @household.chores.includes(:assignees, :creator, :chore_completions).order(:due_at, :title)
    @category_counts = @chores.map(&:category).tally
    @active_category = Chore::CATEGORIES.include?(params[:category]) ? params[:category] : nil
    @members = @household.users.order(:name, :id)
    @saved_templates = @household.chore_templates.includes(:creator).order(:title)
    @templates = Chore::TEMPLATES + @saved_templates.map(&:to_template)
    @new_chore = build_new_chore
    @existing_titles = @chores.map { |chore| chore.title.downcase }.to_set
    load_schedule

    @completion_history_mode = params[:show_completed] == "1"

    if @completion_history_mode
      @completions = ChoreCompletion
                     .joins(:chore)
                     .where(chores: { household_id: @household.id })
                     .includes(:completed_by, :chore)
                     .order(completed_at: :desc)
    end
    cutoff = 7.days.ago

    @display_chores = @chores.select do |chore|
      if chore.frequency != "NONE"
        !@completion_history_mode
      else
        completion = chore.chore_completions.first

        if @completion_history_mode
          completion.present?
        else
          completion.nil? || completion.completed_at >= cutoff
        end
      end
    end

    # Active chores first; completed occurrences at the end.
    # Preserve the original ordering within each group.
    @display_chores = @display_chores.each_with_index.sort_by do |chore, index|
      completed = chore.chore_completions.any? do |record|
        record.occurrence_on == chore.completion_occurrence_on
      end

      [ completed ? 1 : 0, index ]
    end.map(&:first)

    @category_counts = @display_chores.map(&:category).tally
  end

  def edit
    @members = @household.users.order(:name, :id)
  end

  def create
    assignee_ids = parsed_assignee_ids
    unless assignee_ids.any? && (assignee_ids - @household.user_ids).empty?
      return redirect_to household_chores_path(@household),
                         alert: "Choose one or more members of this household."
    end

    chore = @household.chores.new(chore_params)
    chore.creator = current_user
    template = apply_selected_template(chore) || apply_matching_template(chore)

    if (existing = find_similar_active_chore(chore.title))
      return redirect_to household_chores_path(@household, anchor: "all-chores"),
                         alert: "“#{existing.title}” is already on your chore list, so a new one wasn't created."
    end

    Chore.transaction do
      chore.save!
      assignee_ids.each { |user_id| chore.chore_assignments.create!(user_id:) }
      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "chores",
        action: "created",
        subject_name: chore.title,
        description: "Created chore: #{chore.title}"
      )
    end
    HouseholdNotificationDispatcher.chore_created(
      chore: chore,
      actor: current_user
    )
    InAppNotificationDispatcher.chore_assigned(
      chore: chore,
      actor: current_user
    )
    redirect_to household_chores_path(@household), notice: create_notice(chore, template)
  rescue ActiveRecord::RecordInvalid => error
    redirect_to household_chores_path(@household),
                alert: error.record.errors.full_messages.to_sentence
  end

  def update
    assignee_ids = parsed_assignee_ids
    unless assignee_ids.any? && (assignee_ids - @household.user_ids).empty?
      return redirect_to edit_household_chore_path(@household, @chore),
                         alert: "Choose one or more members of this household."
    end

    previous_assignee_ids = @chore.assignee_ids

    Chore.transaction do
      @chore.update!(chore_params)
      @chore.chore_assignments.delete_all
      assignee_ids.each { |user_id| @chore.chore_assignments.create!(user_id:) }
      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "chores",
        action: "updated",
        subject_name: @chore.title,
        description: "Updated chore: #{@chore.title}"
      )
    end

    newly_assigned_ids = assignee_ids - previous_assignee_ids

    InAppNotificationDispatcher.chore_assigned(
      chore: @chore,
      actor: current_user,
      recipient_ids: newly_assigned_ids
    ) if newly_assigned_ids.any?

    redirect_to household_chores_path(@household), notice: "Chore updated."
  rescue ActiveRecord::RecordNotFound
    render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
  rescue ActiveRecord::RecordInvalid => error
    redirect_to edit_household_chore_path(@household, @chore),
                alert: error.record.errors.full_messages.to_sentence
  end

  def destroy
    Chore.transaction do
      title = @chore.title
      @chore.destroy!

      HouseholdActivityLogger.log(
        household: @household,
        actor: current_user,
        category: "chores",
        action: "deleted",
        subject_name: title,
        description: "Deleted chore: #{title}"
      )
    end
    redirect_to household_chores_path(@household), notice: "Chore deleted."
  end

  def complete
    unless @chore.assignees.exists?(id: current_user.id)
      return head :forbidden
    end

    already_completed = false

    @chore.with_lock do
      occurrence_on = @chore.completion_occurrence_on

      if @chore.chore_completions.exists?(occurrence_on: occurrence_on)
        already_completed = true
      else
        @chore.chore_completions.create!(
          completed_by: current_user,
          occurrence_on: occurrence_on,
          completed_at: Time.current
        )

        HouseholdActivityLogger.log(
          household: @household,
          actor: current_user,
          category: "chores",
          action: "completed",
          subject_name: @chore.title,
          description: "Completed chore: #{@chore.title} (#{occurrence_on})"
        )
      end
    end

    redirect_to household_chores_path(@household, anchor: "all-chores"),
                notice: already_completed ? "This chore is already complete." : "Chore completed! ✓"
  end


  private

  def set_household
    @household = current_user.households.find(params[:household_id])
    session[:current_household_id] = @household.id
  rescue ActiveRecord::RecordNotFound
    render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
  end

  def set_chore
    @chore = @household.chores.find(params[:id])
  rescue ActiveRecord::RecordNotFound
    render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
  end

  def authorize_chore_edit
    return if @household.admin?(current_user) || @chore.created_by_id == current_user.id

    redirect_to household_chores_path(@household),
                alert: authorization_message
  end

  def authorization_message
    action_name == "destroy" ?
      "Only the household admin or chore creator can delete this chore." :
      "Only the household admin or chore creator can edit this chore."
  end

  def chore_params
    params.require(:chore).permit(:title, :description, :due_at, :frequency, :category)
  end

  def parsed_assignee_ids
    raw_ids = params.require(:chore).permit(assignee_ids: [])[:assignee_ids] || []
    raw_ids.map { |id| Integer(id) }.uniq
  rescue ArgumentError, TypeError
    []
  end

  def build_new_chore
    template = find_template(params[:template])
    attributes = { due_at: calendar_due_at }
    attributes.merge!(template.slice(:title, :description, :category, :frequency)) if template
    @active_template = template&.dig(:key)
    @household.chores.build(attributes)
  end

  def find_template(key)
    return if key.blank?

    Chore.template(key) || @saved_templates.find { |saved| saved.id.to_s == ChoreTemplate.id_from_key(key) }&.to_template
  end

  # A selected common chore fixes the name and category (those fields are
  # locked in the form), and fills in its description when none was given.
  def apply_selected_template(chore)
    @saved_templates = @household.chore_templates
    template = find_template(params[:template])
    return unless template

    chore.title = template[:title]
    chore.category = template[:category]
    chore.description = template[:description] if chore.description.blank?
    template
  end

  # A typed title that is similar to a built-in or saved common chore reuses
  # that common chore: its exact name and category, and its description when
  # none was given.
  def apply_matching_template(chore)
    templates = Chore::TEMPLATES + @household.chore_templates.map(&:to_template)
    template = ChoreTitleMatcher.find(chore.title, templates) { |candidate| candidate[:title] }
    return unless template

    chore.title = template[:title]
    chore.category = template[:category]
    chore.description = template[:description] if chore.description.blank?
    template
  end

  def find_similar_active_chore(title)
    chores = @household.chores.includes(:chore_completions).order(:created_at).select(&:active?)
    ChoreTitleMatcher.find(title, chores, &:title)
  end

  def create_notice(chore, template)
    return "Chore created." unless params[:save_as_template] == "1"
    return "Chore created using the existing common chore “#{template[:title]}”." if template

    saved = @household.chore_templates.new(
      chore.slice(:title, :description, :category, :frequency).merge(creator: current_user)
    ).save
    saved ? "Chore created and saved to your common chores." : "Chore created."
  end

  # Pending: chores due today plus one-off chores whose due date has passed.
  # Upcoming: each chore's next date from tomorrow through the next two weeks.
  def load_schedule
    now = Time.current
    chores_by_id = @chores.index_by(&:id)
    completed_dates = @chores.to_h do |chore|
      [ chore.id, chore.chore_completions.map(&:occurrence_on).to_set ]
    end
    calendar = CalendarService.new
    overdue = @chores.select { |chore| chore.due_status(now) == :overdue }
                     .map { |chore| { chore: chore, at: chore.due_at, overdue: true } }
    today = calendar.chores_for(@household, from: now.beginning_of_day, to: now.end_of_day)
                    .map { |item| { chore: chores_by_id[item.chore_id], at: item.start_timestamp, overdue: false } }
    @pending = (overdue + today)
               .select { |item| item[:chore] }
               .reject { |item| completed_dates[item[:chore].id].include?(item[:at].to_date) }
               .sort_by { |item| item[:at] }
               .first(PENDING_LIMIT)

    # One entry per chore at its next date, so daily chores don't crowd out everything else.
    upcoming = calendar.chores_for(@household, from: now.tomorrow.beginning_of_day,
                                               to: (now + UPCOMING_DAYS.days).end_of_day)
                       .reject do |item|
                         completed_dates[item.chore_id]&.include?(item.start_timestamp.to_date)
                       end
                       .group_by(&:chore_id)
                       .filter_map do |chore_id, items|
      chore = chores_by_id[chore_id]
      { chore: chore, at: items.min_by(&:start_timestamp).start_timestamp } if chore
    end
    upcoming.sort_by! { |item| [ item[:at], item[:chore].title ] }
    @upcoming_total = upcoming.size
    @upcoming_by_day = upcoming.first(UPCOMING_LIMIT).group_by { |item| item[:at].to_date }
    @upcoming_until = (now + UPCOMING_DAYS.days).to_date
  end

  def calendar_due_at
    return if params[:due_on].blank?

    Date.iso8601(params[:due_on]).in_time_zone.beginning_of_day
  rescue Date::Error
    raise ActionController::BadRequest, "due_on must be an ISO 8601 date"
  end
end
