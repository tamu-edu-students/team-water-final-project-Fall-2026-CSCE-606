module HomeHelper
  def calendar_period_title
    case @calendar_period
    when "day"
      if @calendar_date == Date.current
        "Today — #{@calendar_date.strftime('%B %-d, %Y')}"
      else
        @calendar_date.strftime("%A, %B %-d, %Y")
      end
    when "week"
      if @calendar_start.month == @calendar_end.month
        "#{@calendar_start.strftime('%B %-d')} – #{@calendar_end.strftime('%-d, %Y')}"
      elsif @calendar_start.year == @calendar_end.year
        "#{@calendar_start.strftime('%b %-d')} – #{@calendar_end.strftime('%b %-d, %Y')}"
      else
        "#{@calendar_start.strftime('%b %-d, %Y')} – #{@calendar_end.strftime('%b %-d, %Y')}"
      end
    else
      @calendar_month.strftime("%B %Y")
    end
  end

  def calendar_nav_prev_params
    case @calendar_period
    when "day"
      prev_d = @calendar_date - 1.day
      @calendar_params.merge(date: prev_d.iso8601, month: prev_d.strftime("%Y-%m"))
    when "week"
      prev_d = @calendar_date - 1.week
      @calendar_params.merge(date: prev_d.iso8601, month: prev_d.strftime("%Y-%m"))
    else
      prev_m = @calendar_month - 1.month
      @calendar_params.merge(date: prev_m.iso8601, month: prev_m.strftime("%Y-%m"))
    end
  end

  def calendar_nav_next_params
    case @calendar_period
    when "day"
      next_d = @calendar_date + 1.day
      @calendar_params.merge(date: next_d.iso8601, month: next_d.strftime("%Y-%m"))
    when "week"
      next_d = @calendar_date + 1.week
      @calendar_params.merge(date: next_d.iso8601, month: next_d.strftime("%Y-%m"))
    else
      next_m = @calendar_month + 1.month
      @calendar_params.merge(date: next_m.iso8601, month: next_m.strftime("%Y-%m"))
    end
  end

  def calendar_hour_label(hour)
    if hour == 0
      "12 AM"
    elsif hour < 12
      "#{hour} AM"
    elsif hour == 12
      "12 PM"
    else
      "#{hour - 12} PM"
    end
  end

  def timed_calendar_event?(event)
    return true if event.type == :class_schedule
    return false if event.respond_to?(:all_day) && event.all_day
    return false if event.type == :expense || event.type == :personal_event
    return false if event.start_timestamp.blank?

    start_t = event.start_timestamp
    end_t = event.end_timestamp
    start_t.hour != 0 || start_t.min != 0 || (end_t.present? && end_t > start_t)
  end

  def calendar_event_time_label(event)
    if event.type == :class_schedule && event.attributes&.dig(:time_range).present?
      event.attributes[:time_range]
    elsif event.start_timestamp.present?
      start_str = event.start_timestamp.strftime("%-I:%M %p")
      if event.end_timestamp.present? && event.end_timestamp != event.start_timestamp
        "#{start_str} – #{event.end_timestamp.strftime('%-I:%M %p')}"
      else
        start_str
      end
    end
  end

  def calendar_event_top_offset(event)
    start_t = event.start_timestamp
    (start_t.hour * 60) + start_t.min
  end

  def calendar_event_height(event)
    start_t = event.start_timestamp
    end_t = event.end_timestamp
    duration = if end_t.present? && end_t > start_t
      ((end_t - start_t) / 60.0).round
    else
      50
    end
    top = calendar_event_top_offset(event)
    height = [duration, 38].max
    [height, 1440 - top].min
  end

  def layout_timed_events(events)
    timed = events.select { |event, _| timed_calendar_event?(event) }
    return [] if timed.empty?

    sorted = timed.sort_by do |event, _|
      start_m = event.start_timestamp.hour * 60 + event.start_timestamp.min
      end_m = calendar_event_end_offset(event)
      [start_m, end_m]
    end

    clusters = []
    current_cluster = []
    current_cluster_end = nil

    sorted.each do |item|
      event = item.first
      event_start = event.start_timestamp.hour * 60 + event.start_timestamp.min
      event_end = calendar_event_end_offset(event)

      if current_cluster.empty? || event_start < current_cluster_end
        current_cluster << [item, event_start, event_end]
        current_cluster_end = [current_cluster_end || event_end, event_end].max
      else
        clusters << current_cluster
        current_cluster = [[item, event_start, event_end]]
        current_cluster_end = event_end
      end
    end
    clusters << current_cluster unless current_cluster.empty?

    results = []
    clusters.each do |cluster|
      total_cols = cluster.size
      cluster.each_with_index do |(item, _s, _e), idx|
        width_pct = (100.0 / total_cols).round(2)
        left_pct = (idx * width_pct).round(2)
        results << [item.first, item.second, left_pct, width_pct]
      end
    end
    results
  end

  def calendar_event_end_offset(event)
    if event.end_timestamp.present? && event.end_timestamp > event.start_timestamp
      return 1440 if event.end_timestamp.to_date > event.start_timestamp.to_date

      event.end_timestamp.hour * 60 + event.end_timestamp.min
    else
      calendar_event_top_offset(event) + 50
    end
  end
end
