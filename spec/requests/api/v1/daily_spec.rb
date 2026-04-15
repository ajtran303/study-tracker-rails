require "rails_helper"

RSpec.describe "Api::V1::Daily", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe "GET /api/v1/daily" do
    it "returns the daily dashboard structure" do
      get "/api/v1/daily", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      data = body["data"]
      expect(data).to have_key("deadlines")
      expect(data).to have_key("in_progress_topics")
      expect(data).to have_key("next_topics")
      expect(data).to have_key("srs_due_count")
      expect(data).to have_key("stats")
      expect(data["stats"]).to have_key("today_minutes")
      expect(data["stats"]).to have_key("week_average")
      expect(data["stats"]).to have_key("streak")
    end

    it "includes deadlines due within 7 days" do
      course = create(:course, user: user, status: :active)
      create(:assignment, course: course, title: "Due Soon", due_date: 3.days.from_now, status: :pending)
      create(:assignment, course: course, title: "Far Away", due_date: 30.days.from_now, status: :pending)

      get "/api/v1/daily", headers: headers, as: :json

      body = JSON.parse(response.body)
      titles = body["data"]["deadlines"].map { |d| d["title"] }
      expect(titles).to include("Due Soon")
      expect(titles).not_to include("Far Away")
    end

    it "computes streak correctly" do
      create(:study_session, user: user, started_at: Time.current - 10.minutes, duration_minutes: 10)
      create(:study_session, user: user, started_at: 1.day.ago, duration_minutes: 20)
      # Gap on day before yesterday

      get "/api/v1/daily", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["stats"]["streak"]).to eq(2)
    end

    it "returns streak 0 with no sessions" do
      get "/api/v1/daily", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["stats"]["streak"]).to eq(0)
    end

    it "returns 401 without auth" do
      get "/api/v1/daily", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
