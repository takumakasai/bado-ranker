FactoryBot.define do
  factory :player do
    association :user
    name { Faker::Name.name }
    player_type { :allround }
    sequence(:rank_position) { |n| n }
    club { Faker::Company.name }
    handedness { :right }
    gender { :male }
    smash_speed { 5 }
    favorite_shot { "スマッシュ" }
    bio { Faker::Lorem.sentence }
    background_theme { "default" }
    stat_attack { 3 }
    stat_defense { 3 }
    stat_technique { 3 }
    stat_speed { 3 }
    stat_stamina { 3 }
    stat_mental { 3 }
  end
end
