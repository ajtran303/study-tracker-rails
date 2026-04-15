require "rails_helper"

RSpec.describe "Api::V1::Calendar", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }

  describe "GET /api/v1/calendar" do
    it "returns events within date range sorted by date" do
      topic = create(:topic, course: course, assigned_date: TimezoneService.to_noon_utc(Date.current + 2))
      assignment = create(:assignment, course: course, due_date: TimezoneService.to_noon_utc(Date.current + 1))
      exam = create(:exam, course: course, due_date: TimezoneService.to_noon_utc(Date.current + 3))

      get "/api/v1/calendar",
        params: { start: Date.current.to_s, end: (Date.current + 7).to_s },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(3)
      expect(body["data"].map { |e| e["type"] }).to eq(["assignment", "topic", "exam"])
    end

    it "excludes events outside the range" do
      create(:assignment, course: course, due_date: TimezoneService.to_noon_utc(Date.current - 10))

      get "/api/v1/calendar",
        params: { start: Date.current.to_s, end: (Date.current + 7).to_s },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]).to be_empty
    end

    it "returns 422 for missing params" do
      get "/api/v1/calendar", headers: headers, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 422 for invalid date format" do
      get "/api/v1/calendar", params: { start: "not-a-date", end: "also-not" }, headers: headers, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end
end
