module Api
  module V1
    class AnalyticsController < BaseController
      # GET /api/v1/analytics
      def show
        tz = TimezoneService::DEFAULT_TZ
        today_bounds = TimezoneService.day_bounds_in_tz(Time.current, tz)
        week_bounds = TimezoneService.week_bounds_in_tz(Time.current, tz)

        sessions = current_user.study_sessions

        # By course
        by_course = sessions
          .where.not(course_id: nil)
          .joins(:course)
          .group("courses.id", "courses.title", "courses.color")
          .sum(:duration_minutes)
          .map do |(course_id, name, color), minutes|
            { course_id: course_id, course_name: name, course_color: color, total_minutes: minutes }
          end

        # By day of week (average per occurrence in 90-day window)
        day_names = %w[Mon Tue Wed Thu Fri Sat Sun]
        ninety_days_ago = 90.days.ago.beginning_of_day

        by_dow_totals = Hash.new(0)
        dow_occurrences = Hash.new(0)

        (0..89).each do |offset|
          d = (Date.current - 89.days) + offset.days
          dow_occurrences[d.strftime("%a")] += 1
        end

        sessions.where("started_at >= ?", ninety_days_ago).find_each do |s|
          dow = s.started_at.in_time_zone(tz).strftime("%a")
          by_dow_totals[dow] += (s.duration_minutes || 0)
        end

        by_day_of_week = day_names.map do |day|
          { day: day, minutes: dow_occurrences[day] > 0 ? (by_dow_totals[day].to_f / dow_occurrences[day]).round : 0 }
        end

        # Heatmap (last 90 days)
        heatmap_start = (Date.current - 89.days)
        daily_totals = sessions
          .where("started_at >= ?", heatmap_start.beginning_of_day)
          .group_by { |s| s.started_at.in_time_zone(tz).to_date }
          .transform_values { |ss| ss.sum(&:duration_minutes).to_i }

        heat_map = (0..89).map do |offset|
          date = heatmap_start + offset.days
          { date: date.strftime("%Y-%m-%d"), minutes: daily_totals[date] || 0 }
        end

        # Stats
        today_minutes = sessions.where(started_at: today_bounds[:start]..today_bounds[:end]).sum(:duration_minutes)
        week_minutes = sessions.where(started_at: week_bounds[:start]..week_bounds[:end]).sum(:duration_minutes)

        month_start = Time.current.in_time_zone(tz).beginning_of_month.utc
        month_end = Time.current.in_time_zone(tz).end_of_month.utc
        month_minutes = sessions.where(started_at: month_start..month_end).sum(:duration_minutes)

        render_success({
          by_course: by_course,
          by_day_of_week: by_day_of_week,
          heat_map: heat_map,
          stats: {
            today_minutes: today_minutes,
            week_minutes: week_minutes,
            month_minutes: month_minutes
          }
        })
      end
    end
  end
end
