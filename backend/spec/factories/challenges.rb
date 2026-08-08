FactoryBot.define do
  factory :challenge do
    match_type { :singles }
    challenger_id { create(:player).id }
    defender_id { create(:player).id }
    status { :invited }
    challenger_acknowledged { false }
  end
end
