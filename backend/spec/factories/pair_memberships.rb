FactoryBot.define do
  factory :pair_membership do
    association :pair
    association :player
  end
end
