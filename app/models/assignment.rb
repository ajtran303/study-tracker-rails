class Assignment < ApplicationRecord
  belongs_to :course

  enum :assignment_type, { lab: 0, project: 1, discussion: 2, homework: 3 }
  enum :status, { pending: 0, done: 1 }

  validates :title, presence: true

  scope :ordered, -> { order(Arel.sql("due_date ASC NULLS LAST, created_at ASC")) }
end
