class ExamTopic < ApplicationRecord
  belongs_to :exam
  belongs_to :topic

  validates :topic_id, uniqueness: { scope: :exam_id, message: "is already linked to this exam" }
end
