require "rails_helper"

RSpec.describe "Api::V1::Deadlines", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user, status: :active) }

  describe "GET /api/v1/deadlines" do
    it "returns assignments and exams with due dates sorted chronologically" do
      a = create(:assignment, course: course, title: "Late HW", due_date: 5.days.from_now)
      e = create(:exam, course: course, title: "Early Quiz", due_date: 1.day.from_now)

      get "/api/v1/deadlines", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(2)
      expect(body["data"][0]["title"]).to eq("Early Quiz")
      expect(body["data"][0]["kind"]).to eq("exam")
      expect(body["data"][1]["title"]).to eq("Late HW")
      expect(body["data"][1]["kind"]).to eq("assignment")
    end

    it "excludes items without due dates" do
      create(:assignment, course: course, due_date: nil)

      get "/api/v1/deadlines", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]).to be_empty
    end

    it "hides done items when hideDone=true" do
      create(:assignment, course: course, status: :done, due_date: 1.day.from_now)
      pending_a = create(:assignment, course: course, status: :pending, due_date: 2.days.from_now)

      get "/api/v1/deadlines", params: { hideDone: "true" }, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(pending_a.id)
    end

    it "includes done items when hideDone is absent" do
      create(:assignment, course: course, status: :done, due_date: 1.day.from_now)

      get "/api/v1/deadlines", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["done"]).to be true
    end

    it "returns 401 without auth" do
      get "/api/v1/deadlines", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
