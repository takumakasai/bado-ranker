require "rails_helper"

RSpec.describe QuestSubmission, type: :model do
  it "is valid with valid attributes" do
    expect(build(:quest_submission)).to be_valid
  end

  it "does not allow duplicate pending submissions for the same quest" do
    quest = create(:quest)
    player = create(:player)
    create(:quest_submission, quest: quest, player: player, status: :pending)

    duplicate = build(:quest_submission, quest: quest, player: player, status: :pending)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:base]).to be_present
  end

  it "allows a new submission once the previous one was rejected" do
    quest = create(:quest)
    player = create(:player)
    create(:quest_submission, quest: quest, player: player, status: :rejected)

    resubmission = build(:quest_submission, quest: quest, player: player, status: :pending)

    expect(resubmission).to be_valid
  end

  it "is invalid when the player already owns the quest's badge" do
    badge = create(:badge)
    quest = create(:quest, badge: badge)
    player = create(:player)
    create(:player_badge, player: player, badge: badge)

    submission = build(:quest_submission, quest: quest, player: player)

    expect(submission).not_to be_valid
    expect(submission.errors[:base]).to be_present
  end
end
