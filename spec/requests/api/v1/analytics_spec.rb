require "rails_helper"

RSpec.describe "Api::V1::Analytics", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe "GET /api/v1/analytics" do
    it "returns the analytics structure" do
      get "/api/v1/analytics", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      data = body["data"]
      expect(data).to have_key("by_course")
      expect(data).to have_key("by_day_of_week")
      expect(data).to have_key("heat_map")
      expect(data).to have_key("stats")
    end

    it "returns 90 heatmap entries" do
      get "/api/v1/analytics", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["heat_map"].length).to eq(90)
    end

    it "zero-fills days without sessions in heatmap" do
      get "/api/v1/analytics", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["heat_map"].all? { |d| d["minutes"] == 0 }).to be true
    end

    it "returns 7 day-of-week entries" do
      get "/api/v1/analytics", headers: headers, as: :json

      body = JSON.parse(response.body)
      days = body["data"]["by_day_of_week"].map { |d| d["day"] }
      expect(days).to eq(%w[Mon Tue Wed Thu Fri Sat Sun])
    end

    it "aggregates by course" do
      course = create(:course, user: user)
      create(:study_session, user: user, course: course, duration_minutes: 60, started_at: 1.hour.ago)

      get "/api/v1/analytics", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["by_course"].length).to eq(1)
      expect(body["data"]["by_course"][0]["total_minutes"]).to eq(60)
    end

    it "computes stats correctly" do
      create(:study_session, user: user, started_at: 30.minutes.ago, duration_minutes: 30)

      get "/api/v1/analytics", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["stats"]["today_minutes"]).to eq(30)
      expect(body["data"]["stats"]["week_minutes"]).to eq(30)
      expect(body["data"]["stats"]["month_minutes"]).to eq(30)
    end

    it "returns 401 without auth" do
      get "/api/v1/analytics", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
