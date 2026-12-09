FactoryBot.define do
  factory :player do
    association :user
    name { Faker::Name.name }
    player_type { :allround }
    sequence(:rank_position) { |n| n }
    club { Faker::Company.name }
    handedness { :right }
    favorite_shot { "スマッシュ" }
    bio { Faker::Lorem.sentence }
    background_theme { "default" }
    stat_attack { 50 }
    stat_defense { 50 }
    stat_technique { 50 }
    stat_speed { 50 }
    stat_stamina { 50 }
    stat_mental { 50 }
  end
end
