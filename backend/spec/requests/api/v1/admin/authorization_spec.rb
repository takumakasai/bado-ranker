require "rails_helper"

RSpec.describe "Api::V1::Admin 認可", type: :request do
  let!(:player_user) { create(:user, role: :player) }
  let!(:admin_user) { create(:user, role: :admin) }

  let(:player_headers) do
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: player_user.id, role: 'player')}" }
  end
  let(:admin_headers) do
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: admin_user.id, role: 'admin')}" }
  end

  describe "GET /api/v1/admin/players" do
    it "一般プレイヤーには403を返す" do
      get "/api/v1/admin/players", headers: player_headers
      expect(response).to have_http_status(:forbidden)
    end

    it "管理者には200を返す" do
      get "/api/v1/admin/players", headers: admin_headers
      expect(response).to have_http_status(:ok)
    end

    it "未認証の場合は401を返す" do
      get "/api/v1/admin/players"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "PATCH /api/v1/admin/rankings" do
    it "一般プレイヤーには403を返す" do
      patch "/api/v1/admin/rankings", params: { type: "singles", ordered_ids: [] }, headers: player_headers
      expect(response).to have_http_status(:forbidden)
    end
  end
end
