FactoryBot.define do
  factory :exam do
    course
    title { "#{%w[Quiz Midterm Final].sample} #{Faker::Number.number(digits: 1)}" }
    exam_type { :quiz }
    status { :upcoming }
  end
end
