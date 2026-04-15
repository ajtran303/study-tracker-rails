FactoryBot.define do
  factory :topic do
    course
    title { Faker::Educator.subject }
    chapter { Faker::Number.unique.number(digits: 2).to_s }
    status { :not_started }
  end
end
