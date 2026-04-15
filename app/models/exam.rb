class Exam < ApplicationRecord
  belongs_to :course

  has_many :exam_topics, dependent: :destroy
  has_many :topics, through: :exam_topics

  enum :exam_type, { quiz: 0, midterm: 1, final: 2 }
  enum :status, { upcoming: 0, completed: 1 }

  validates :title, presence: true

  scope :ordered, -> { order(Arel.sql("due_date ASC NULLS LAST, created_at ASC")) }
end
