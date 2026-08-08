require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    it "creates a user and player, returning a token" do
      post "/api/v1/auth/register", params: {
        email: "newbie@example.com", password: "password123",
        name: "新人 太郎", player_type: "allround"
      }

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["token"]).to be_present
      expect(body["user"]["email"]).to eq("newbie@example.com")
      expect(body["player"]["name"]).to eq("新人 太郎")
    end

    it "assigns rank_position as last place + 1" do
      create(:player, rank_position: 5)

      post "/api/v1/auth/register", params: {
        email: "newbie2@example.com", password: "password123",
        name: "新人 二郎", player_type: "allround"
      }

      body = JSON.parse(response.body)
      expect(body["player"]["rank_position"]).to eq(6)
    end

    it "returns 422 when the email is already taken" do
      create(:user, email: "dup@example.com")

      post "/api/v1/auth/register", params: {
        email: "dup@example.com", password: "password123",
        name: "テスト", player_type: "allround"
      }

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "POST /api/v1/auth/login" do
    it "returns a token for valid credentials" do
      user = create(:user, email: "login@example.com", password: "password123")
      create(:player, user: user)

      post "/api/v1/auth/login", params: { email: "login@example.com", password: "password123" }

      expect(response).to have_http_status(:ok)
      expect(JSON.parse(response.body)["token"]).to be_present
    end

    it "returns 401 for invalid credentials" do
      create(:user, email: "login2@example.com", password: "password123")

      post "/api/v1/auth/login", params: { email: "login2@example.com", password: "wrongpass" }

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/auth/me" do
    it "requires authentication" do
      get "/api/v1/auth/me"
      expect(response).to have_http_status(:unauthorized)
    end

    it "returns the current user and player when authenticated" do
      user = create(:user)
      player = create(:player, user: user)
      token = JsonWebToken.encode(user_id: user.id, role: user.role)

      get "/api/v1/auth/me", headers: { "Authorization" => "Bearer #{token}" }

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["player"]["id"]).to eq(player.id)
    end
  end
end
