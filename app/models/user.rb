class User < ApplicationRecord
  has_secure_password

  has_many :courses, dependent: :destroy
  has_many :study_sessions, dependent: :destroy

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :name, presence: true
  validates :password, length: { minimum: 8 }, if: :password_digest_changed?
end
