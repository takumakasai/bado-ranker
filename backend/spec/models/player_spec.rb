require "rails_helper"

RSpec.describe Player, type: :model do
  it "is valid with valid attributes" do
    expect(build(:player)).to be_valid
  end

  it "is invalid without a name" do
    player = build(:player, name: nil)
    expect(player).not_to be_valid
    expect(player.errors[:name]).to be_present
  end

  it "requires a unique rank_position" do
    create(:player, rank_position: 1)
    duplicate = build(:player, rank_position: 1)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:rank_position]).to be_present
  end

  it "rejects stats outside of 1..100" do
    expect(build(:player, stat_attack: 0)).not_to be_valid
    expect(build(:player, stat_attack: 101)).not_to be_valid
    expect(build(:player, stat_attack: 50)).to be_valid
  end

  describe "#featured_badges" do
    it "returns only badges with a featured_position, ordered by it" do
      player = create(:player)
      badge_a = create(:badge)
      badge_b = create(:badge)
      unfeatured_badge = create(:badge)

      create(:player_badge, player: player, badge: badge_b, featured_position: 2)
      create(:player_badge, player: player, badge: badge_a, featured_position: 1)
      create(:player_badge, player: player, badge: unfeatured_badge, featured_position: nil)

      expect(player.featured_badges).to eq([badge_a, badge_b])
    end
  end

  describe "#win_rate" do
    it "returns 0.0 when there are no matches" do
      expect(create(:player).win_rate).to eq(0.0)
    end

    it "calculates the singles win rate as a percentage" do
      player = create(:player)
      opponent = create(:player)

      create(:match, match_type: :singles, challenger_id: player.id, defender_id: opponent.id, challenger_won: true)
      create(:match, match_type: :singles, challenger_id: opponent.id, defender_id: player.id, challenger_won: true)

      expect(player.win_rate).to eq(50.0)
    end
  end
end
