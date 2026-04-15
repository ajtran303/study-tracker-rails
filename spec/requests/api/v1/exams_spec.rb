require "rails_helper"

RSpec.describe "Api::V1::Exams", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }

  describe "GET /api/v1/courses/:course_id/exams" do
    it "returns exams ordered by due_date (nulls last)" do
      e_null = create(:exam, course: course, title: "No Date", due_date: nil)
      e_late = create(:exam, course: course, title: "Late", due_date: 5.days.from_now)
      e_early = create(:exam, course: course, title: "Early", due_date: 1.day.from_now)

      get "/api/v1/courses/#{course.id}/exams", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].map { |e| e["title"] }).to eq(["Early", "Late", "No Date"])
    end

    it "returns 401 without auth" do
      get "/api/v1/courses/#{course.id}/exams", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/courses/:course_id/exams" do
    it "creates an exam with defaults" do
      post "/api/v1/courses/#{course.id}/exams",
        params: { exam: { title: "Quiz 1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["title"]).to eq("Quiz 1")
      expect(body["data"]["exam_type"]).to eq("quiz")
      expect(body["data"]["status"]).to eq("upcoming")
    end

    it "normalizes due_date to noon UTC" do
      post "/api/v1/courses/#{course.id}/exams",
        params: { exam: { title: "Midterm", due_date: "2026-05-15" } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["due_date"]).to include("12:00:00")
    end

    it "returns 422 for missing title" do
      post "/api/v1/courses/#{course.id}/exams",
        params: { exam: { exam_type: "midterm" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/exams/:id" do
    it "returns the exam with topic links" do
      exam = create(:exam, course: course)
      topic = create(:topic, course: course)
      create(:exam_topic, exam: exam, topic: topic)

      get "/api/v1/exams/#{exam.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["exam_topics"].length).to eq(1)
      expect(body["data"]["exam_topics"][0]["topic"]["chapter"]).to eq(topic.chapter)
    end

    it "returns 404 for another user's exam" do
      other = create(:exam, course: create(:course, user: create(:user)))
      get "/api/v1/exams/#{other.id}", headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/exams/:id" do
    let(:exam) { create(:exam, course: course) }

    it "updates exam fields" do
      patch "/api/v1/exams/#{exam.id}",
        params: { exam: { status: "completed" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["status"]).to eq("completed")
    end

    context "with topicIds" do
      let(:topic1) { create(:topic, course: course, chapter: "1") }
      let(:topic2) { create(:topic, course: course, chapter: "2") }

      it "replaces exam-topic links" do
        create(:exam_topic, exam: exam, topic: topic1)

        patch "/api/v1/exams/#{exam.id}",
          params: { exam: { topic_ids: [topic2.id] } },
          headers: headers, as: :json

        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        topic_ids = body["data"]["exam_topics"].map { |et| et["topic_id"] }
        expect(topic_ids).to eq([topic2.id])
      end

      it "removes all links with empty array" do
        create(:exam_topic, exam: exam, topic: topic1)

        patch "/api/v1/exams/#{exam.id}",
          params: { exam: { topic_ids: [] } },
          headers: headers, as: :json

        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body["data"]["exam_topics"]).to be_empty
      end

      it "preserves links when topicIds omitted" do
        create(:exam_topic, exam: exam, topic: topic1)

        patch "/api/v1/exams/#{exam.id}",
          params: { exam: { title: "Updated" } },
          headers: headers, as: :json

        expect(exam.exam_topics.count).to eq(1)
      end

      it "returns 422 for topics from a different course" do
        other_course = create(:course, user: user)
        other_topic = create(:topic, course: other_course, chapter: "X")

        patch "/api/v1/exams/#{exam.id}",
          params: { exam: { topic_ids: [other_topic.id] } },
          headers: headers, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "DELETE /api/v1/exams/:id" do
    it "deletes the exam and its exam_topics" do
      exam = create(:exam, course: course)
      topic = create(:topic, course: course)
      create(:exam_topic, exam: exam, topic: topic)

      expect {
        delete "/api/v1/exams/#{exam.id}", headers: headers, as: :json
      }.to change(Exam, :count).by(-1)
        .and change(ExamTopic, :count).by(-1)

      expect(response).to have_http_status(:ok)
    end
  end
end
