# Timezone-aware date utilities.
# Default timezone: America/New_York
class TimezoneService
  DEFAULT_TZ = "America/New_York".freeze

  # Normalize any datetime to noon UTC on the same calendar date.
  # Prevents off-by-one day errors across timezones.
  def self.to_noon_utc(date)
    date = date.to_date if date.respond_to?(:to_date) && !date.is_a?(Date)
    Time.utc(date.year, date.month, date.day, 12, 0, 0)
  end

  # Returns { start:, end: } representing midnight-to-midnight in the given timezone.
  def self.day_bounds_in_tz(date = Time.current, tz = DEFAULT_TZ)
    zone = ActiveSupport::TimeZone[tz]
    time_in_zone = date.in_time_zone(zone)
    day_start = time_in_zone.beginning_of_day
    day_end = time_in_zone.end_of_day
    { start: day_start.utc, end: day_end.utc }
  end

  # Returns { start:, end: } for the week (Monday-based) containing the date.
  def self.week_bounds_in_tz(date = Time.current, tz = DEFAULT_TZ)
    zone = ActiveSupport::TimeZone[tz]
    time_in_zone = date.in_time_zone(zone)
    week_start = time_in_zone.beginning_of_week(:monday).beginning_of_day
    week_end = time_in_zone.end_of_week(:monday).end_of_day
    { start: week_start.utc, end: week_end.utc }
  end

  # Returns { year:, month:, day: } for the given date in the specified timezone.
  def self.local_date_parts_in_tz(date = Time.current, tz = DEFAULT_TZ)
    zone = ActiveSupport::TimeZone[tz]
    time_in_zone = date.in_time_zone(zone)
    { year: time_in_zone.year, month: time_in_zone.month, day: time_in_zone.day }
  end

  # Returns the timezone offset in seconds for the given date/timezone.
  def self.offset_seconds_in_tz(date = Time.current, tz = DEFAULT_TZ)
    zone = ActiveSupport::TimeZone[tz]
    date.in_time_zone(zone).utc_offset
  end
end
