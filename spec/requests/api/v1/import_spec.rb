require "rails_helper"

RSpec.describe "Api::V1::Import", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  let(:valid_payload) do
    {
      code: "CIST 1001",
      title: "Computer Concepts",
      instructor: "Dr. Smith",
      term: "Fall 2026",
      topics: [
        { title: "Intro", chapter: "1", assigned_date: "2026-01-15" },
        { title: "Variables", chapter: "2", assigned_date: "2026-01-22" },
        { title: "Functions Pt 1", chapter: "2.1" },
        { title: "Functions Pt 2", chapter: "2.2" }
      ],
      assignments: [
        { title: "Lab 1", type: "lab", due_date: "2026-01-20" },
        { title: "Project 1", type: "PROJECT" }
      ],
      exams: [
        { title: "Quiz 1", type: "quiz", topic_chapters: ["1", "2"], due_date: "2026-02-01" },
        { title: "Midterm", type: "midterm", topic_chapters: ["2.1", "2.2"] }
      ]
    }
  end

  describe "POST /api/v1/import" do
    it "creates a course with all nested entities" do
      post "/api/v1/import", params: valid_payload, headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["code"]).to eq("CIST 1001")
      expect(body["data"]["topic_count"]).to eq(4)
      expect(body["data"]["assignment_count"]).to eq(2)
      expect(body["data"]["exam_count"]).to eq(2)
    end

    it "creates exam-topic links from topicChapters" do
      post "/api/v1/import", params: valid_payload, headers: headers, as: :json

      course = Course.last
      quiz = course.exams.find_by(title: "Quiz 1")
      expect(quiz.topics.map(&:chapter).sort).to eq(["1", "2"])

      midterm = course.exams.find_by(title: "Midterm")
      expect(midterm.topics.map(&:chapter).sort).to eq(["2.1", "2.2"])
    end

    it "normalizes dates to noon UTC" do
      post "/api/v1/import", params: valid_payload, headers: headers, as: :json

      topic = Topic.find_by(chapter: "1")
      expect(topic.assigned_date.hour).to eq(12)
      expect(topic.assigned_date.min).to eq(0)
    end

    it "normalizes assignment types case-insensitively" do
      post "/api/v1/import", params: valid_payload, headers: headers, as: :json

      project = Assignment.find_by(title: "Project 1")
      expect(project.assignment_type).to eq("project")
    end

    it "returns 422 for duplicate chapters" do
      payload = valid_payload.deep_dup
      payload[:topics] = [
        { title: "Intro", chapter: "1" },
        { title: "Also Intro", chapter: "1" }
      ]

      post "/api/v1/import", params: payload, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body["error"]["message"]).to include("Duplicate chapter")
    end

    it "returns 422 for exam referencing nonexistent chapter" do
      payload = {
        code: "CS 101", title: "Test",
        topics: [{ title: "Intro", chapter: "1" }],
        exams: [{ title: "Exam", type: "quiz", topic_chapters: ["1", "99"] }]
      }

      post "/api/v1/import", params: payload, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body["error"]["message"]).to include("chapter 99")
    end

    it "rolls back on transaction failure — no partial data" do
      payload = { code: "", title: "Test" } # code is blank, will fail validation

      expect {
        post "/api/v1/import", params: payload, headers: headers, as: :json
      }.not_to change(Course, :count)
    end

    it "returns 422 for missing code" do
      post "/api/v1/import", params: { title: "Test" }, headers: headers, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "returns 422 for missing title" do
      post "/api/v1/import", params: { code: "CS" }, headers: headers, as: :json
      expect(response).to have_http_status(:unprocessable_entity)
    end

    it "handles sub-chapter splitting correctly" do
      payload = {
        code: "CS 201", title: "Advanced",
        topics: [
          { title: "Ch 2.1 Intro", chapter: "2.1" },
          { title: "Ch 2.2 Advanced", chapter: "2.2" }
        ],
        exams: [
          { title: "Test", type: "midterm", topic_chapters: ["2.1", "2.2"] }
        ]
      }

      post "/api/v1/import", params: payload, headers: headers, as: :json

      expect(response).to have_http_status(:created)
      exam = Exam.last
      expect(exam.exam_topics.count).to eq(2)
    end

    it "returns 401 without auth" do
      post "/api/v1/import", params: valid_payload, as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end
end
