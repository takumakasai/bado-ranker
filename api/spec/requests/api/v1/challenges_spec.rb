require "rails_helper"

RSpec.describe "Api::V1::Challenges", type: :request do
  let!(:top) { create(:player, rank_position: 1) }
  let!(:challenger) { create(:player, rank_position: 2) }
  let(:challenger_headers) { { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: challenger.user_id, role: 'player')}" } }
  let(:defender_headers) { { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: top.user_id, role: 'player')}" } }

  describe "POST /api/v1/challenges" do
    it "creates an invited challenge without touching rank_position" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id
      }, headers: challenger_headers

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["status"]).to eq("invited")
      expect(challenger.reload.rank_position).to eq(2)
      expect(top.reload.rank_position).to eq(1)
    end

    it "returns 422 when challenging a lower-ranked opponent" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: top.id, defender_id: challenger.id
      }, headers: defender_headers

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 403 when challenger_id does not belong to the current player" do
      other = create(:player, rank_position: 3)
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: other.id, defender_id: top.id
      }, headers: challenger_headers

      expect(response).to have_http_status(:forbidden)
    end

    it "returns 422 when the challenger already has an active challenge" do
      create(:challenge, match_type: :singles, challenger_id: challenger.id, defender_id: top.id, status: :invited)

      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id
      }, headers: challenger_headers

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires authentication" do
      post "/api/v1/challenges", params: { match_type: "singles", challenger_id: challenger.id, defender_id: top.id }
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "承認フロー全体 (招待 -> 承諾 -> 結果報告 -> 承認)" do
    let!(:challenge) do
      create(:challenge, match_type: :singles, challenger_id: challenger.id, defender_id: top.id, status: :invited)
    end

    it "勝利報告が承認されるとランキングが入れ替わる" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: defender_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("accepted")

      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: challenger_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("result_reported")

      patch "/api/v1/challenges/#{challenge.id}/confirm_result", headers: defender_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("completed")
      expect(challenger.reload.rank_position).to eq(1)
      expect(top.reload.rank_position).to eq(2)
      expect(Match.count).to eq(1)
    end

    it "結果が否認されると再報告でき、その後承認するとランキングが入れ替わる" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: defender_headers
      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: challenger_headers

      patch "/api/v1/challenges/#{challenge.id}/deny_result", headers: defender_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("result_denied")

      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: challenger_headers
      expect(challenge.reload.status).to eq("result_reported")

      patch "/api/v1/challenges/#{challenge.id}/confirm_result", headers: defender_headers
      expect(challenge.reload.status).to eq("completed")
      expect(challenger.reload.rank_position).to eq(1)
    end

    it "拒否するとランキングは変動せず、挑戦者はacknowledgeで確認済みにできる" do
      patch "/api/v1/challenges/#{challenge.id}/reject", headers: defender_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("rejected")
      expect(challenger.reload.rank_position).to eq(2)

      patch "/api/v1/challenges/#{challenge.id}/acknowledge", headers: challenger_headers
      expect(response).to have_http_status(:no_content)
      expect(challenge.reload.challenger_acknowledged).to eq(true)
    end

    it "敗北報告が承認されてもランキングは変動しない" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: defender_headers
      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: false }, headers: challenger_headers
      patch "/api/v1/challenges/#{challenge.id}/confirm_result", headers: defender_headers

      expect(challenge.reload.status).to eq("completed")
      expect(challenger.reload.rank_position).to eq(2)
      expect(top.reload.rank_position).to eq(1)
    end

    it "挑戦者は承諾/拒否できない (403)" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: challenger_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "対戦相手は結果報告できない (403)" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: defender_headers
      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: defender_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "招待状態でreport_resultは呼べない (422)" do
      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: challenger_headers
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "挑戦者は招待状態のチャレンジを取り消せる" do
      patch "/api/v1/challenges/#{challenge.id}/cancel", headers: challenger_headers
      expect(response).to have_http_status(:no_content)
      expect(Challenge.exists?(challenge.id)).to eq(false)
    end

    it "取消後は再度チャレンジを送れる" do
      patch "/api/v1/challenges/#{challenge.id}/cancel", headers: challenger_headers

      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id
      }, headers: challenger_headers
      expect(response).to have_http_status(:created)
    end

    it "対戦相手はチャレンジを取り消せない (403)" do
      patch "/api/v1/challenges/#{challenge.id}/cancel", headers: defender_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "承諾済みのチャレンジは取り消せない (422)" do
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: defender_headers
      patch "/api/v1/challenges/#{challenge.id}/cancel", headers: challenger_headers
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/challenges/mine" do
    it "挑戦者視点と対戦相手視点それぞれの一覧を返す" do
      create(:challenge, match_type: :singles, challenger_id: challenger.id, defender_id: top.id, status: :invited)

      get "/api/v1/challenges/mine", headers: challenger_headers
      body = JSON.parse(response.body)
      expect(body["as_challenger"].length).to eq(1)
      expect(body["as_defender"]).to be_empty

      get "/api/v1/challenges/mine", headers: defender_headers
      body = JSON.parse(response.body)
      expect(body["as_defender"].length).to eq(1)
      expect(body["as_challenger"]).to be_empty
    end

    it "acknowledge済みの拒否チャレンジは挑戦者一覧に出ない" do
      create(:challenge, match_type: :singles, challenger_id: challenger.id, defender_id: top.id,
                          status: :rejected, challenger_acknowledged: true)

      get "/api/v1/challenges/mine", headers: challenger_headers
      body = JSON.parse(response.body)
      expect(body["as_challenger"]).to be_empty
    end

    it "completedのチャレンジは一覧に出ない" do
      create(:challenge, match_type: :singles, challenger_id: challenger.id, defender_id: top.id, status: :completed)

      get "/api/v1/challenges/mine", headers: challenger_headers
      body = JSON.parse(response.body)
      expect(body["as_challenger"]).to be_empty
    end
  end

  describe "ダブルス: ペアの所属メンバーなら誰でも代行操作できる" do
    it "招待を送っていないメンバーでも承諾できる" do
      p1 = create(:player, rank_position: 10)
      p2 = create(:player, rank_position: 11)
      pair = create(:pair, rank_position: 1)
      create(:pair_membership, pair: pair, player: p1)
      create(:pair_membership, pair: pair, player: p2)

      challenger_pair = create(:pair, rank_position: 20)
      cp1 = create(:player, rank_position: 12)
      cp2 = create(:player, rank_position: 13)
      create(:pair_membership, pair: challenger_pair, player: cp1)
      create(:pair_membership, pair: challenger_pair, player: cp2)

      challenge = create(:challenge, match_type: :doubles, challenger_id: challenger_pair.id, defender_id: pair.id, status: :invited)

      p2_headers = { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: p2.user_id, role: 'player')}" }
      patch "/api/v1/challenges/#{challenge.id}/accept", headers: p2_headers
      expect(response).to have_http_status(:ok)
      expect(challenge.reload.status).to eq("accepted")

      cp2_headers = { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: cp2.user_id, role: 'player')}" }
      patch "/api/v1/challenges/#{challenge.id}/report_result", params: { challenger_won: true }, headers: cp2_headers
      expect(response).to have_http_status(:ok)

      p1_headers = { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: p1.user_id, role: 'player')}" }
      patch "/api/v1/challenges/#{challenge.id}/confirm_result", headers: p1_headers
      expect(response).to have_http_status(:ok)
      expect(challenger_pair.reload.rank_position).to eq(1)
    end
  end
end
