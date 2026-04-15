require "rails_helper"

RSpec.describe "Api::V1::Topics", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }

  describe "GET /api/v1/courses/:course_id/topics" do
    it "returns topics ordered by assigned_date (nulls last)" do
      t_null = create(:topic, course: course, chapter: "3", assigned_date: nil)
      t_late = create(:topic, course: course, chapter: "2", assigned_date: 2.days.from_now)
      t_early = create(:topic, course: course, chapter: "1", assigned_date: 1.day.from_now)

      get "/api/v1/courses/#{course.id}/topics", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].map { |t| t["chapter"] }).to eq(["1", "2", "3"])
    end

    it "returns 404 for another user's course" do
      other_course = create(:course, user: create(:user))
      get "/api/v1/courses/#{other_course.id}/topics", headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 without auth" do
      get "/api/v1/courses/#{course.id}/topics", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/courses/:course_id/topics" do
    it "creates a topic and returns 201" do
      post "/api/v1/courses/#{course.id}/topics",
        params: { topic: { title: "Intro", chapter: "1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["title"]).to eq("Intro")
      expect(body["data"]["chapter"]).to eq("1")
      expect(body["data"]["status"]).to eq("not_started")
    end

    it "normalizes assigned_date to noon UTC" do
      post "/api/v1/courses/#{course.id}/topics",
        params: { topic: { title: "Intro", chapter: "1", assigned_date: "2026-03-15T08:30:00-05:00" } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["assigned_date"]).to include("12:00:00")
    end

    it "returns 409 for duplicate chapter in same course" do
      create(:topic, course: course, chapter: "1")

      post "/api/v1/courses/#{course.id}/topics",
        params: { topic: { title: "Duplicate", chapter: "1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:conflict)
      body = JSON.parse(response.body)
      expect(body["error"]["code"]).to eq("CONFLICT")
    end

    it "allows same chapter in different courses" do
      create(:topic, course: course, chapter: "1")
      other_course = create(:course, user: user)

      post "/api/v1/courses/#{other_course.id}/topics",
        params: { topic: { title: "Intro", chapter: "1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
    end

    it "returns 422 for missing title" do
      post "/api/v1/courses/#{course.id}/topics",
        params: { topic: { chapter: "1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/topics/:id" do
    it "returns the topic with flashcards and exam links" do
      topic = create(:topic, course: course)
      flashcard = create(:flashcard, topic: topic)
      exam = create(:exam, course: course)
      create(:exam_topic, exam: exam, topic: topic)

      get "/api/v1/topics/#{topic.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["flashcards"].length).to eq(1)
      expect(body["data"]["exam_topics"].length).to eq(1)
      expect(body["data"]["exam_topics"][0]["exam"]["id"]).to eq(exam.id)
    end

    it "returns 404 for another user's topic" do
      other_topic = create(:topic, course: create(:course, user: create(:user)))
      get "/api/v1/topics/#{other_topic.id}", headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/topics/:id" do
    let(:topic) { create(:topic, course: course, chapter: "1", status: :not_started) }

    it "updates topic fields" do
      patch "/api/v1/topics/#{topic.id}",
        params: { topic: { title: "Updated", status: "started" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["title"]).to eq("Updated")
      expect(body["data"]["status"]).to eq("started")
    end

    it "returns 409 for duplicate chapter on update" do
      create(:topic, course: course, chapter: "2")

      patch "/api/v1/topics/#{topic.id}",
        params: { topic: { chapter: "2" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:conflict)
    end
  end

  describe "DELETE /api/v1/topics/:id" do
    it "deletes the topic and cascades to flashcards and exam_topics" do
      topic = create(:topic, course: course)
      create(:flashcard, topic: topic)
      exam = create(:exam, course: course)
      create(:exam_topic, exam: exam, topic: topic)

      expect {
        delete "/api/v1/topics/#{topic.id}", headers: headers, as: :json
      }.to change(Topic, :count).by(-1)
        .and change(Flashcard, :count).by(-1)
        .and change(ExamTopic, :count).by(-1)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["id"]).to eq(topic.id)
    end
  end
end
