FactoryBot.define do
  factory :assignment do
    course
    title { "#{Faker::Hacker.ingverb.capitalize} #{Faker::Hacker.noun}" }
    assignment_type { :homework }
    status { :pending }
  end
end
