FactoryBot.define do
  factory :pair do
    sequence(:rank_position) { |n| n }
    compatibility_score { 80 }
    wins { 0 }
    losses { 0 }
  end
end
