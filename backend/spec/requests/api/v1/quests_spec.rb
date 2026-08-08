require "rails_helper"

RSpec.describe "Api::V1::Quests 承認フロー", type: :request do
  let!(:badge) { create(:badge) }
  let!(:quest) { create(:quest, badge: badge) }

  let!(:holder_user) { create(:user) }
  let!(:holder) { create(:player, user: holder_user) }
  let!(:applicant_user) { create(:user) }
  let!(:applicant) { create(:player, user: applicant_user) }

  before { create(:player_badge, player: holder, badge: badge) }

  let(:applicant_headers) do
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: applicant_user.id, role: 'player')}" }
  end
  let(:holder_headers) do
    { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: holder_user.id, role: 'player')}" }
  end

  it "提出→承認でバッジが付与される" do
    post "/api/v1/quests/#{quest.id}/submissions",
         params: { evidence_url: "https://example.com/e.jpg" }, headers: applicant_headers
    expect(response).to have_http_status(:created)
    submission_id = JSON.parse(response.body)["id"]

    get "/api/v1/quest_submissions/reviewable", headers: holder_headers
    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body).map { |s| s["id"] }).to include(submission_id)

    patch "/api/v1/quest_submissions/#{submission_id}/approve", headers: holder_headers
    expect(response).to have_http_status(:ok)

    expect(PlayerBadge.exists?(player_id: applicant.id, badge_id: badge.id)).to be true
  end

  it "バッジを保持していないプレイヤーは承認できない (403)" do
    other_user = create(:user)
    create(:player, user: other_user)
    other_headers = { "Authorization" => "Bearer #{JsonWebToken.encode(user_id: other_user.id, role: 'player')}" }

    post "/api/v1/quests/#{quest.id}/submissions", params: {}, headers: applicant_headers
    submission_id = JSON.parse(response.body)["id"]

    patch "/api/v1/quest_submissions/#{submission_id}/approve", headers: other_headers
    expect(response).to have_http_status(:forbidden)
    expect(PlayerBadge.exists?(player_id: applicant.id, badge_id: badge.id)).to be false
  end

  it "同一クエストへのpending重複提出は422になる" do
    post "/api/v1/quests/#{quest.id}/submissions", params: {}, headers: applicant_headers
    expect(response).to have_http_status(:created)

    post "/api/v1/quests/#{quest.id}/submissions", params: {}, headers: applicant_headers
    expect(response).to have_http_status(:unprocessable_entity)
  end
end
