class HomeController < ApplicationController
  before_action :require_login

  CALENDAR_CATEGORIES = {
    "bill" => "Bills", "chore" => "Chores", "event" => "Events",
    "guest_visit" => "Guest visits", "reservation" => "Reservations"
  }.freeze

  def index
    session[:current_household_id] = nil
    @households = current_user.households.includes(:household_memberships).order(:name, :id)
  end

  def calendar
    @households = current_user.households.order(:name, :id)
    @calendar_view = params[:view] == "household" ? "household" : "personal"
    @calendar_period = requested_calendar_period
    @calendar_date = requested_calendar_date
    @selected_household = selected_calendar_household
    @calendar_households = @selected_household ? [ @selected_household ] : @households
    @show_classes = params[:show_classes] != "0"
    target_id = params[:household_id].presence || session[:current_household_id]
    @household = @households.find_by(id: target_id) if target_id.present?
    load_calendar
    @calendar_params = {
      view: @calendar_view,
      household_id: @selected_household&.id || "all",
      period: @calendar_period,
      date: @calendar_date.iso8601,
      month: @calendar_month.strftime("%Y-%m"),
      show_classes: @show_classes ? "1" : "0",
      categories: @selected_categories.presence || [ "" ]
    }
  end

  private

  def requested_calendar_period
    case params[:period]
    when "day", "today"
      "day"
    when "week"
      "week"
    else
      "month"
    end
  end

  def requested_calendar_date
    if params[:date].present?
      Date.parse(params[:date])
    elsif params[:month].present?
      Date.strptime(params[:month], "%Y-%m").beginning_of_month
    else
      Date.current
    end
  rescue Date::Error
    Date.current
  end

  def selected_calendar_household
    return if params[:household_id].blank? || params[:household_id] == "all"

    @households.find(params[:household_id])
  end

  def load_calendar
    @calendar_categories = CALENDAR_CATEGORIES
    @selected_categories = params.key?(:categories) ? Array(params[:categories]) & CALENDAR_CATEGORIES.keys : CALENDAR_CATEGORIES.keys
    @calendar_month = @calendar_date.beginning_of_month
    case @calendar_period
    when "day"
      @calendar_start = @calendar_date
      @calendar_end = @calendar_date
    when "week"
      @calendar_start = @calendar_date.beginning_of_week(:sunday)
      @calendar_end = @calendar_date.end_of_week(:sunday)
    else
      @calendar_start = @calendar_month.beginning_of_week(:sunday)
      @calendar_end = @calendar_month.end_of_month.end_of_week(:sunday)
    end

    from = @calendar_start.in_time_zone.beginning_of_day
    to = @calendar_end.in_time_zone.end_of_day
    household_names = @households.index_by(&:id).transform_values(&:name)
    calendar_service = CalendarService.new
    calendar_user_id = @calendar_view == "personal" ? current_user.id : nil
    events = @calendar_households.flat_map do |household|
      calendar_service.calendar_items_for(household, from:, to:, user_id: calendar_user_id, include_classes: false)
    end
    if @calendar_view == "personal"
      personal_events = calendar_service.personal_events_for(current_user, from:, to:)
      events.concat(personal_events.select do |event|
        @selected_household.nil? || event.household_id.nil? || event.household_id == @selected_household.id
      end)
      events.concat(calendar_service.personal_class_schedules_for(current_user, from:, to:))
    elsif @calendar_view == "household"
      events.concat(calendar_service.household_class_schedules_for(@calendar_households, from:, to:))
    end
    events = events.select do |event|
      category = { "expense" => "bill", "personal_event" => "event" }.fetch(event.type.to_s, event.type.to_s)
      # Imported schedules have their own visibility toggle.
      event.type == :class_schedule || @selected_categories.include?(category)
    end
    events_by_date = Hash.new { |hash, date| hash[date] = [] }
    events.each do |event|
      dates = if event.type == :reservation
        # A booking ending at midnight does not occupy the following day.
        first = [ event.start_timestamp.to_date, @calendar_start ].max
        last = [ (event.end_timestamp - Rational(1, 1_000_000)).to_date, @calendar_end ].min
        first..last
      else
        [ event.start_timestamp.to_date ]
      end
      dates.each do |date|
        daily_event = event
        if event.type == :reservation && @calendar_period != "month"
          daily_event = event.dup
          daily_event.start_timestamp = [ event.start_timestamp, date.in_time_zone.beginning_of_day ].max
          daily_event.end_timestamp = [ event.end_timestamp, (date + 1.day).in_time_zone.beginning_of_day ].min
        end
        events_by_date[date] << daily_event
      end
    end

    @calendar_days = (@calendar_start..@calendar_end).map do |date|
      {
        date: date,
        events: events_by_date.fetch(date, [])
                             .map { |event| [ event, household_names.fetch(event.household_id, "Personal") ] }
      }
    end
  end
end
