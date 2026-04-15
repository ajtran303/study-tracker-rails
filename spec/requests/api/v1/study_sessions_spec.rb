require "rails_helper"

RSpec.describe "Api::V1::StudySessions", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }

  describe "GET /api/v1/study-sessions" do
    it "returns sessions ordered by started_at desc" do
      old = create(:study_session, user: user, started_at: 2.days.ago, duration_minutes: 30)
      recent = create(:study_session, user: user, started_at: 1.hour.ago, duration_minutes: 60)

      get "/api/v1/study-sessions", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].map { |s| s["id"] }).to eq([recent.id, old.id])
    end

    it "filters by course_id" do
      s1 = create(:study_session, user: user, course: course)
      _s2 = create(:study_session, user: user)

      get "/api/v1/study-sessions", params: { course_id: course.id }, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(s1.id)
    end

    it "includes course title and color" do
      create(:study_session, user: user, course: course)

      get "/api/v1/study-sessions", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"][0]["course"]["title"]).to eq(course.title)
      expect(body["data"][0]["course"]["color"]).to eq(course.color)
    end

    it "returns 401 without auth" do
      get "/api/v1/study-sessions", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/study-sessions" do
    it "creates a session" do
      post "/api/v1/study-sessions",
        params: { study_session: { started_at: 1.hour.ago.iso8601, duration_minutes: 60 } },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["duration_minutes"]).to eq(60)
    end

    it "auto-computes duration from started_at and ended_at" do
      started = 2.hours.ago
      ended = Time.current

      post "/api/v1/study-sessions",
        params: { study_session: { started_at: started.iso8601, ended_at: ended.iso8601 } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["duration_minutes"]).to eq(120)
    end

    it "associates with a course" do
      post "/api/v1/study-sessions",
        params: { study_session: { started_at: Time.current.iso8601, duration_minutes: 30, course_id: course.id } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["course_id"]).to eq(course.id)
    end

    it "returns 422 for another user's course" do
      other_course = create(:course, user: create(:user))

      post "/api/v1/study-sessions",
        params: { study_session: { started_at: Time.current.iso8601, duration_minutes: 30, course_id: other_course.id } },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 422 for duration out of range" do
      post "/api/v1/study-sessions",
        params: { study_session: { started_at: Time.current.iso8601, duration_minutes: 1500 } },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/study-sessions/:id" do
    let(:session) { create(:study_session, user: user, started_at: 2.hours.ago, duration_minutes: 60) }

    it "updates notes" do
      patch "/api/v1/study-sessions/#{session.id}",
        params: { study_session: { notes: "Great session" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["notes"]).to eq("Great session")
    end

    it "auto-recomputes duration when ended_at is updated" do
      started = session.started_at
      new_ended = started + 90.minutes

      patch "/api/v1/study-sessions/#{session.id}",
        params: { study_session: { ended_at: new_ended.iso8601 } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["duration_minutes"]).to eq(90)
    end

    it "returns 404 for another user's session" do
      other = create(:study_session, user: create(:user))
      patch "/api/v1/study-sessions/#{other.id}",
        params: { study_session: { notes: "X" } },
        headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/study-sessions/:id" do
    it "deletes the session" do
      session = create(:study_session, user: user)

      delete "/api/v1/study-sessions/#{session.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(StudySession.find_by(id: session.id)).to be_nil
    end
  end

  describe "GET /api/v1/study-sessions/stats" do
    it "returns aggregated stats" do
      create(:study_session, user: user, course: course, duration_minutes: 60)
      create(:study_session, user: user, course: course, duration_minutes: 30)
      create(:study_session, user: user, duration_minutes: 15) # no course

      get "/api/v1/study-sessions/stats", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["total_minutes"]).to eq(105)
      expect(body["data"]["session_count"]).to eq(3)
      expect(body["data"]["by_course"].length).to eq(1)
      expect(body["data"]["by_course"][0]["total_minutes"]).to eq(90)
      expect(body["data"]["by_course"][0]["name"]).to eq(course.title)
    end

    it "excludes orphaned sessions from by_course but includes in totals" do
      create(:study_session, user: user, course: nil, duration_minutes: 45)

      get "/api/v1/study-sessions/stats", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["total_minutes"]).to eq(45)
      expect(body["data"]["by_course"]).to be_empty
    end
  end
end
