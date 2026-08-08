FactoryBot.define do
  factory :match do
    match_type { :singles }
    challenger_id { create(:player).id }
    defender_id { create(:player).id }
    challenger_won { true }
    challenger_rank_before { 5 }
    defender_rank_before { 3 }
    played_at { Time.current }
  end
end
