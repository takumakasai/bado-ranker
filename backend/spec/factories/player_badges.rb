FactoryBot.define do
  factory :player_badge do
    association :player
    association :badge
    featured_position { nil }
  end
end
