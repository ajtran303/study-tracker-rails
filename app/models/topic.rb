class Topic < ApplicationRecord
  belongs_to :course

  has_many :flashcards, dependent: :destroy
  has_many :exam_topics, dependent: :destroy
  has_many :exams, through: :exam_topics

  enum :status, { not_started: 0, started: 1, done: 2 }

  validates :title, presence: true
  validates :chapter, presence: true, uniqueness: { scope: :course_id, message: "must be unique within a course" }

  scope :ordered, -> { order(Arel.sql("assigned_date ASC NULLS LAST, created_at ASC")) }
end
