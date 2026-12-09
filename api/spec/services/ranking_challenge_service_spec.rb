require "rails_helper"

RSpec.describe RankingChallengeService do
  describe "シングルス" do
    let!(:p1) { create(:player, rank_position: 1) }
    let!(:p2) { create(:player, rank_position: 2) }
    let!(:p3) { create(:player, rank_position: 3) }
    let!(:p4) { create(:player, rank_position: 4) }

    context "下位選手が勝利した場合" do
      it "challengerがdefenderの順位に差し込まれ、間の選手が全員1つ降格する" do
        result = described_class.call(match_type: "singles", challenger: p3, defender: p1, challenger_won: true)

        expect(result.success?).to be true
        expect(p3.reload.rank_position).to eq(1)
        expect(p1.reload.rank_position).to eq(2)
        expect(p2.reload.rank_position).to eq(3)
        expect(p4.reload.rank_position).to eq(4)
      end

      it "変動前の順位を含むmatchレコードを作成する" do
        result = described_class.call(match_type: "singles", challenger: p3, defender: p1, challenger_won: true)

        expect(result.match.challenger_rank_before).to eq(3)
        expect(result.match.defender_rank_before).to eq(1)
        expect(result.match.challenger_won).to be true
      end
    end

    context "下位選手が敗北した場合" do
      it "順位が一切変動しない" do
        result = described_class.call(match_type: "singles", challenger: p3, defender: p1, challenger_won: false)

        expect(result.success?).to be true
        expect(p1.reload.rank_position).to eq(1)
        expect(p2.reload.rank_position).to eq(2)
        expect(p3.reload.rank_position).to eq(3)
        expect(p4.reload.rank_position).to eq(4)
      end

      it "matchレコードは記録される" do
        expect {
          described_class.call(match_type: "singles", challenger: p3, defender: p1, challenger_won: false)
        }.to change(Match, :count).by(1)
      end
    end

    context "上位選手から下位選手へのチャレンジの場合" do
      it "失敗し、順位は変動しない" do
        result = described_class.call(match_type: "singles", challenger: p1, defender: p3, challenger_won: true)

        expect(result.success?).to be false
        expect(result.errors).to be_present
        expect(p1.reload.rank_position).to eq(1)
        expect(p3.reload.rank_position).to eq(3)
      end

      it "matchレコードを作成しない" do
        expect {
          described_class.call(match_type: "singles", challenger: p1, defender: p3, challenger_won: true)
        }.not_to change(Match, :count)
      end
    end

    context "隣接していない順位からのチャレンジ (差し込み範囲の検証)" do
      it "defenderからchallenger未満の全員が1つずつ降格する" do
        described_class.call(match_type: "singles", challenger: p4, defender: p2, challenger_won: true)

        expect(p4.reload.rank_position).to eq(2)
        expect(p2.reload.rank_position).to eq(3)
        expect(p3.reload.rank_position).to eq(4)
        expect(p1.reload.rank_position).to eq(1) # defenderより上位は変動しない
      end
    end
  end

  describe "ダブルス" do
    let!(:pair1) { create(:pair, rank_position: 1, wins: 0, losses: 0) }
    let!(:pair2) { create(:pair, rank_position: 2, wins: 0, losses: 0) }

    it "勝敗に応じてwins/lossesが更新される" do
      described_class.call(match_type: "doubles", challenger: pair2, defender: pair1, challenger_won: true)

      expect(pair2.reload.wins).to eq(1)
      expect(pair1.reload.losses).to eq(1)
    end

    it "勝利したペアの順位が差し込まれる" do
      described_class.call(match_type: "doubles", challenger: pair2, defender: pair1, challenger_won: true)

      expect(pair2.reload.rank_position).to eq(1)
      expect(pair1.reload.rank_position).to eq(2)
    end
  end
end
