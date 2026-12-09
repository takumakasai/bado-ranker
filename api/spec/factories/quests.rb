FactoryBot.define do
  factory :quest do
    association :badge
    sequence(:title) { |n| "クエスト#{n}" }
    description { Faker::Lorem.sentence }
  end
end
