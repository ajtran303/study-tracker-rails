class StudySession < ApplicationRecord
  belongs_to :user
  belongs_to :course, optional: true

  validates :started_at, presence: true
  validates :duration_minutes, numericality: { only_integer: true, in: 1..1440 }, allow_nil: true

  before_save :compute_duration, if: -> { ended_at.present? && !duration_minutes_changed? }

  scope :ordered, -> { order(started_at: :desc) }
  scope :for_date_range, ->(start_time, end_time) { where(started_at: start_time..end_time) }

  private

  def compute_duration
    return unless started_at.present? && ended_at.present?
    self.duration_minutes = ((ended_at - started_at) / 60.0).round
  end
end
