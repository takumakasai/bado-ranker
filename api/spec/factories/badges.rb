FactoryBot.define do
  factory :badge do
    sequence(:name) { |n| "バッジ#{n}" }
    icon { "🏆" }
    description { Faker::Lorem.sentence }
  end
end
