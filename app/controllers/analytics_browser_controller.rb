class AnalyticsBrowserController < ApplicationController
  def show
    tz = TimezoneService::DEFAULT_TZ
    today_bounds = TimezoneService.day_bounds_in_tz(Time.current, tz)
    week_bounds = TimezoneService.week_bounds_in_tz(Time.current, tz)

    sessions = current_user.study_sessions

    @by_course = sessions
      .where.not(course_id: nil)
      .joins(:course)
      .group("courses.id", "courses.title", "courses.color")
      .sum(:duration_minutes)
      .map { |(id, name, color), mins| { name: name, color: color, minutes: mins } }

    @total_hours = (sessions.sum(:duration_minutes) / 60.0).round(1)

    # Day of week averages — divide each day's total by how many times that day has occurred
    ninety_days_ago = 90.days.ago.beginning_of_day
    day_names = %w[Mon Tue Wed Thu Fri Sat Sun]
    dow_totals = Hash.new(0)
    dow_occurrences = Hash.new(0)

    # Count how many of each weekday exist in the 90-day window
    (0..89).each do |offset|
      d = (Date.current - 89.days) + offset.days
      dow_occurrences[d.strftime("%a")] += 1
    end

    sessions.where("started_at >= ?", ninety_days_ago).find_each do |s|
      dow = s.started_at.in_time_zone(tz).strftime("%a")
      dow_totals[dow] += (s.duration_minutes || 0)
    end

    @by_day_of_week = day_names.map { |d| { day: d, minutes: dow_occurrences[d] > 0 ? (dow_totals[d].to_f / dow_occurrences[d]).round : 0 } }

    # Heatmap
    heatmap_start = Date.current - 89.days
    daily = sessions.where("started_at >= ?", heatmap_start.beginning_of_day)
      .group_by { |s| s.started_at.in_time_zone(tz).to_date }
      .transform_values { |ss| ss.sum(&:duration_minutes).to_i }

    @heatmap = (0..89).map do |offset|
      date = heatmap_start + offset.days
      { date: date, minutes: daily[date] || 0 }
    end

    @max_minutes = [@heatmap.map { |d| d[:minutes] }.max || 1, 1].max

    # Stats
    @today_minutes = sessions.where(started_at: today_bounds[:start]..today_bounds[:end]).sum(:duration_minutes)
    @week_minutes = sessions.where(started_at: week_bounds[:start]..week_bounds[:end]).sum(:duration_minutes)

    month_start = Time.current.in_time_zone(tz).beginning_of_month.utc
    month_end = Time.current.in_time_zone(tz).end_of_month.utc
    @month_minutes = sessions.where(started_at: month_start..month_end).sum(:duration_minutes)
  end
end
