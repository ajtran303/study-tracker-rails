class Flashcard < ApplicationRecord
  belongs_to :topic

  validates :front, presence: true
  validates :back, presence: true
  validates :ease_factor, numericality: { greater_than_or_equal_to: 1.3 }
  validates :repetitions, numericality: { greater_than_or_equal_to: 0 }

  scope :due_for_review, -> {
    where("next_review_at IS NULL OR next_review_at <= ?", Time.current)
  }

  scope :ordered, -> { order(created_at: :asc) }
end
