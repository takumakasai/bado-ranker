require "rails_helper"

RSpec.describe Pair, type: :model do
  it "is valid with valid attributes" do
    expect(build(:pair)).to be_valid
  end

  it "requires a unique rank_position" do
    create(:pair, rank_position: 1)
    duplicate = build(:pair, rank_position: 1)

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:rank_position]).to be_present
  end

  describe "#name" do
    it "joins member names in id order" do
      player1 = create(:player, name: "太郎")
      player2 = create(:player, name: "花子")
      pair = create(:pair)
      create(:pair_membership, pair: pair, player: player1)
      create(:pair_membership, pair: pair, player: player2)

      expect(pair.name).to eq("#{player1.name} / #{player2.name}")
    end
  end

  describe "#win_rate" do
    it "returns 0.0 when there have been no matches" do
      expect(create(:pair, wins: 0, losses: 0).win_rate).to eq(0.0)
    end

    it "calculates the win percentage from wins/losses" do
      pair = create(:pair, wins: 3, losses: 1)
      expect(pair.win_rate).to eq(75.0)
    end
  end
end
