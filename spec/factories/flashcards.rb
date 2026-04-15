FactoryBot.define do
  factory :flashcard do
    topic
    front { Faker::Lorem.question }
    back { Faker::Lorem.sentence }
    ease_factor { 2.5 }
    repetitions { 0 }
    review_interval { 0.0 }
    next_review_at { nil }
  end
end
