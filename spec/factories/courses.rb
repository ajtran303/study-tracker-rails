FactoryBot.define do
  factory :course do
    user
    code { "CIST #{Faker::Number.unique.number(digits: 4)}" }
    title { Faker::Educator.course_name }
    color { "#6366f1" }
    status { :active }
  end
end
