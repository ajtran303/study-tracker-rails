FactoryBot.define do
  factory :study_session do
    user
    started_at { 1.hour.ago }
    duration_minutes { 60 }
  end
end
