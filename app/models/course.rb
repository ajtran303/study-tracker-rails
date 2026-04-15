class Course < ApplicationRecord
  belongs_to :user

  has_many :topics, dependent: :destroy
  has_many :assignments, dependent: :destroy
  has_many :exams, dependent: :destroy
  has_many :study_sessions, dependent: :nullify

  enum :status, { active: 0, archived: 1 }

  validates :code, presence: true
  validates :title, presence: true
  validates :color, format: { with: /\A#[0-9a-fA-F]{6}\z/, message: "must be a valid hex color (e.g., #ff0000)" }, allow_nil: true

  scope :ordered, -> { order(code: :asc, created_at: :asc) }
end
