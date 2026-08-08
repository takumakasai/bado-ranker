require "rails_helper"

RSpec.describe "Api::V1::Challenges", type: :request do
  let!(:top) { create(:player, rank_position: 1) }
  let!(:challenger) { create(:player, rank_position: 2) }
  let(:token) { JsonWebToken.encode(user_id: challenger.user_id, role: "player") }
  let(:headers) { { "Authorization" => "Bearer #{token}" } }

  describe "POST /api/v1/challenges" do
    it "processes a winning challenge and updates rank_position" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id, challenger_won: true
      }, headers: headers

      expect(response).to have_http_status(:created)
      expect(challenger.reload.rank_position).to eq(1)
      expect(top.reload.rank_position).to eq(2)
    end

    it "keeps rank_position unchanged when the challenger loses" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id, challenger_won: false
      }, headers: headers

      expect(response).to have_http_status(:created)
      expect(challenger.reload.rank_position).to eq(2)
      expect(top.reload.rank_position).to eq(1)
    end

    it "returns 422 when challenging a lower-ranked opponent" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: top.id, defender_id: challenger.id, challenger_won: true
      }, headers: headers

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "requires authentication" do
      post "/api/v1/challenges", params: {
        match_type: "singles", challenger_id: challenger.id, defender_id: top.id, challenger_won: true
      }

      expect(response).to have_http_status(:unauthorized)
    end
  end
end
