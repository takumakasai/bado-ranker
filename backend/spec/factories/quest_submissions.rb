FactoryBot.define do
  factory :quest_submission do
    association :quest
    association :player
    evidence_url { "https://example.com/evidence.jpg" }
    status { :pending }
  end
end
