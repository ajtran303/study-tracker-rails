require "rails_helper"

RSpec.describe TimezoneService do
  describe ".to_noon_utc" do
    it "converts a Time to noon UTC on the same date" do
      time = Time.new(2026, 3, 15, 8, 30, 0, "-05:00")
      result = described_class.to_noon_utc(time)

      expect(result).to eq(Time.utc(2026, 3, 15, 12, 0, 0))
    end

    it "converts a Date to noon UTC" do
      date = Date.new(2026, 6, 1)
      result = described_class.to_noon_utc(date)

      expect(result).to eq(Time.utc(2026, 6, 1, 12, 0, 0))
    end

    it "always produces UTC" do
      result = described_class.to_noon_utc(Time.now)
      expect(result.utc?).to be true
    end
  end

  describe ".day_bounds_in_tz" do
    it "returns start and end of day in the given timezone as UTC" do
      time = Time.utc(2026, 3, 15, 20, 0, 0) # 8pm UTC = 4pm ET
      bounds = described_class.day_bounds_in_tz(time, "America/New_York")

      # March 15 in ET: midnight ET = 5am UTC (EDT), end of day = 4:59:59am UTC March 16
      expect(bounds[:start]).to eq(Time.utc(2026, 3, 15, 4, 0, 0))  # EDT offset
      expect(bounds[:end].day).to eq(16)
    end

    it "defaults to America/New_York" do
      time = Time.utc(2026, 1, 15, 12, 0, 0)
      bounds = described_class.day_bounds_in_tz(time)

      # January = EST (UTC-5)
      expect(bounds[:start]).to eq(Time.utc(2026, 1, 15, 5, 0, 0))
    end

    it "handles DST transitions" do
      # March 8 2026 — DST starts (spring forward) in US
      pre_dst = Time.utc(2026, 3, 7, 12, 0, 0)
      post_dst = Time.utc(2026, 3, 9, 12, 0, 0)

      pre_bounds = described_class.day_bounds_in_tz(pre_dst, "America/New_York")
      post_bounds = described_class.day_bounds_in_tz(post_dst, "America/New_York")

      # EST = UTC-5, EDT = UTC-4
      expect(pre_bounds[:start].hour).to eq(5)   # EST
      expect(post_bounds[:start].hour).to eq(4)   # EDT
    end
  end

  describe ".week_bounds_in_tz" do
    it "returns Monday-based week bounds" do
      # Wednesday March 18, 2026
      time = Time.utc(2026, 3, 18, 12, 0, 0)
      bounds = described_class.week_bounds_in_tz(time, "America/New_York")

      # Monday March 16 start, Sunday March 22 end (in ET)
      start_in_et = bounds[:start].in_time_zone("America/New_York")
      expect(start_in_et.wday).to eq(1) # Monday
    end
  end

  describe ".local_date_parts_in_tz" do
    it "returns year, month, day in the given timezone" do
      # 11pm UTC on Jan 15 = 6pm ET Jan 15
      time = Time.utc(2026, 1, 15, 23, 0, 0)
      parts = described_class.local_date_parts_in_tz(time, "America/New_York")

      expect(parts).to eq({ year: 2026, month: 1, day: 15 })
    end

    it "handles date rollover across timezone" do
      # 3am UTC on Jan 16 = 10pm ET Jan 15
      time = Time.utc(2026, 1, 16, 3, 0, 0)
      parts = described_class.local_date_parts_in_tz(time, "America/New_York")

      expect(parts).to eq({ year: 2026, month: 1, day: 15 })
    end
  end

  describe ".offset_seconds_in_tz" do
    it "returns EST offset in winter" do
      time = Time.utc(2026, 1, 15, 12, 0, 0)
      offset = described_class.offset_seconds_in_tz(time, "America/New_York")

      expect(offset).to eq(-5 * 3600) # EST = UTC-5
    end

    it "returns EDT offset in summer" do
      time = Time.utc(2026, 7, 15, 12, 0, 0)
      offset = described_class.offset_seconds_in_tz(time, "America/New_York")

      expect(offset).to eq(-4 * 3600) # EDT = UTC-4
    end
  end
end
