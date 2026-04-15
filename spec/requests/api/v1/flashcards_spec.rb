require "rails_helper"

RSpec.describe "Api::V1::Flashcards", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }
  let(:topic) { create(:topic, course: course) }

  describe "GET /api/v1/flashcards" do
    it "returns flashcards filtered by topic_id" do
      fc = create(:flashcard, topic: topic)
      other_topic = create(:topic, course: course)
      _other_fc = create(:flashcard, topic: other_topic)

      get "/api/v1/flashcards", params: { topic_id: topic.id }, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(fc.id)
    end

    it "returns flashcards filtered by course_id" do
      create(:flashcard, topic: topic)
      other_course = create(:course, user: user)
      other_topic = create(:topic, course: other_course)
      create(:flashcard, topic: other_topic)

      get "/api/v1/flashcards", params: { course_id: course.id }, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
    end

    it "returns 401 without auth" do
      get "/api/v1/flashcards", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/flashcards/upload" do
    it "creates flashcards and returns count" do
      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [{ front: "Q1", back: "A1" }, { front: "Q2", back: "A2" }] },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["count"]).to eq(2)
      expect(Flashcard.count).to eq(2)
    end

    it "initializes SM-2 defaults" do
      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [{ front: "Q", back: "A" }] },
        headers: headers, as: :json

      fc = Flashcard.last
      expect(fc.ease_factor).to eq(2.5)
      expect(fc.repetitions).to eq(0)
      expect(fc.review_interval).to eq(0.0)
      expect(fc.next_review_at).to be_nil
    end

    it "replaces existing cards when replace=true" do
      create(:flashcard, topic: topic, front: "Old", back: "Old")

      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [{ front: "New", back: "New" }], replace: true },
        headers: headers, as: :json

      expect(Flashcard.count).to eq(1)
      expect(Flashcard.last.front).to eq("New")
    end

    it "appends cards when replace=false (default)" do
      create(:flashcard, topic: topic)

      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [{ front: "Q", back: "A" }] },
        headers: headers, as: :json

      expect(Flashcard.count).to eq(2)
    end

    it "returns 404 for nonexistent topic" do
      post "/api/v1/flashcards/upload",
        params: { topic_id: 0, cards: [{ front: "Q", back: "A" }] },
        headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end

    it "returns 422 for empty cards array" do
      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [] },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 422 for card missing front" do
      post "/api/v1/flashcards/upload",
        params: { topic_id: topic.id, cards: [{ back: "A" }] },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/flashcards/review" do
    it "returns cards due for review linked to upcoming exams" do
      exam = create(:exam, course: course, status: :upcoming)
      create(:exam_topic, exam: exam, topic: topic)
      fc = create(:flashcard, topic: topic, next_review_at: nil)

      get "/api/v1/flashcards/review", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(fc.id)
    end

    it "excludes cards linked only to completed exams" do
      exam = create(:exam, course: course, status: :completed)
      create(:exam_topic, exam: exam, topic: topic)
      create(:flashcard, topic: topic, next_review_at: nil)

      get "/api/v1/flashcards/review", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]).to be_empty
    end

    it "excludes cards with future next_review_at" do
      exam = create(:exam, course: course, status: :upcoming)
      create(:exam_topic, exam: exam, topic: topic)
      create(:flashcard, topic: topic, next_review_at: 1.day.from_now)

      get "/api/v1/flashcards/review", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]).to be_empty
    end

    it "includes cards with past next_review_at" do
      exam = create(:exam, course: course, status: :upcoming)
      create(:exam_topic, exam: exam, topic: topic)
      create(:flashcard, topic: topic, next_review_at: 1.hour.ago)

      get "/api/v1/flashcards/review", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
    end

    it "excludes cards with no exam-topic link" do
      create(:flashcard, topic: topic, next_review_at: nil)
      # No exam_topic link exists

      get "/api/v1/flashcards/review", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]).to be_empty
    end
  end

  describe "POST /api/v1/flashcards/:id/review" do
    let(:flashcard) { create(:flashcard, topic: topic) }

    it "computes SRS values and updates the flashcard" do
      post "/api/v1/flashcards/#{flashcard.id}/review",
        params: { quality: 4 },
        headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["repetitions"]).to eq(1)
      expect(body["data"]["review_interval"]).to eq(1)
      expect(body["data"]["ease_factor"]).to eq(2.5)
      expect(body["data"]["next_review_at"]).to be_present
      expect(body["data"]["last_reviewed_at"]).to be_present
    end

    it "resets on failure (quality < 3)" do
      flashcard.update!(repetitions: 3, review_interval: 15, ease_factor: 2.5)

      post "/api/v1/flashcards/#{flashcard.id}/review",
        params: { quality: 1 },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["repetitions"]).to eq(0)
      expect(body["data"]["review_interval"]).to eq(1)
    end

    it "returns 422 for quality out of range" do
      post "/api/v1/flashcards/#{flashcard.id}/review",
        params: { quality: 6 },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 404 for another user's flashcard" do
      other_fc = create(:flashcard, topic: create(:topic, course: create(:course, user: create(:user))))

      post "/api/v1/flashcards/#{other_fc.id}/review",
        params: { quality: 4 },
        headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end
  end
end
