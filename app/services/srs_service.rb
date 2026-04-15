# SM-2 spaced repetition algorithm.
# Pure computation — no database dependencies.
class SrsService
  Result = Data.define(:next_interval, :next_ease_factor, :next_repetitions, :next_review_at)

  # quality: 0-5 rating
  # current_interval: days since last review
  # current_ease_factor: difficulty multiplier (minimum 1.3)
  # current_repetitions: number of consecutive successful reviews
  def self.compute(quality:, current_interval:, current_ease_factor:, current_repetitions:)
    raise ArgumentError, "quality must be between 0 and 5" unless (0..5).include?(quality)

    if quality < 3
      # Failure: reset interval and repetitions
      next_interval = 1
      next_repetitions = 0
    else
      # Success
      next_repetitions = current_repetitions + 1
      next_interval = case current_repetitions
                      when 0 then 1
                      when 1 then 6
                      else (current_interval * current_ease_factor).round
                      end
    end

    # Ease factor adjustment (applied regardless of success/failure)
    next_ease_factor = current_ease_factor + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02))
    next_ease_factor = [next_ease_factor, 1.3].max

    # Next review date at noon UTC
    next_review_at = TimezoneService.to_noon_utc(Date.current + next_interval.days)

    Result.new(
      next_interval: next_interval,
      next_ease_factor: next_ease_factor.round(2),
      next_repetitions: next_repetitions,
      next_review_at: next_review_at
    )
  end
end
