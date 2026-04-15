require "rails_helper"

RSpec.describe "Api::V1::Courses", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }

  describe "GET /api/v1/courses" do
    it "returns active courses by default" do
      active = create(:course, user: user, status: :active)
      _archived = create(:course, user: user, status: :archived)

      get "/api/v1/courses", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(active.id)
    end

    it "returns archived courses when status=archived" do
      _active = create(:course, user: user, status: :active)
      archived = create(:course, user: user, status: :archived)

      get "/api/v1/courses", params: { status: "archived" }, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(archived.id)
    end

    it "includes _count for topics, assignments, exams" do
      course = create(:course, user: user)
      create_list(:topic, 3, course: course)
      create_list(:assignment, 2, course: course)
      create(:exam, course: course)

      get "/api/v1/courses", headers: headers, as: :json

      body = JSON.parse(response.body)
      counts = body["data"][0]["_count"]
      expect(counts["topics"]).to eq(3)
      expect(counts["assignments"]).to eq(2)
      expect(counts["exams"]).to eq(1)
    end

    it "orders courses by code ascending" do
      b = create(:course, user: user, code: "BIOL 101")
      a = create(:course, user: user, code: "ANTH 200")

      get "/api/v1/courses", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].map { |c| c["id"] }).to eq([a.id, b.id])
    end

    it "does not return other users' courses" do
      other_user = create(:user)
      create(:course, user: other_user)
      mine = create(:course, user: user)

      get "/api/v1/courses", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].length).to eq(1)
      expect(body["data"][0]["id"]).to eq(mine.id)
    end

    it "returns 401 without auth" do
      get "/api/v1/courses", as: :json

      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/courses" do
    let(:valid_params) { { course: { code: "CIST 1001", title: "Computer Concepts" } } }

    it "creates a course and returns 201" do
      post "/api/v1/courses", params: valid_params, headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["code"]).to eq("CIST 1001")
      expect(body["data"]["title"]).to eq("Computer Concepts")
      expect(body["data"]["status"]).to eq("active")
    end

    it "accepts optional fields" do
      params = { course: { code: "CS 101", title: "Intro", instructor: "Dr. Smith", term: "Fall 2026", color: "#ff0000" } }
      post "/api/v1/courses", params: params, headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["instructor"]).to eq("Dr. Smith")
      expect(body["data"]["color"]).to eq("#ff0000")
    end

    it "returns 422 for missing code" do
      post "/api/v1/courses", params: { course: { title: "Test" } }, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      body = JSON.parse(response.body)
      expect(body["error"]["code"]).to eq("VALIDATION_ERROR")
    end

    it "returns 422 for invalid color format" do
      post "/api/v1/courses", params: { course: { code: "CS", title: "Test", color: "red" } }, headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /api/v1/courses/:id" do
    it "returns the course with nested entities" do
      course = create(:course, user: user)
      topic = create(:topic, course: course)
      assignment = create(:assignment, course: course)
      exam = create(:exam, course: course)

      get "/api/v1/courses/#{course.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["id"]).to eq(course.id)
      expect(body["data"]["topics"].length).to eq(1)
      expect(body["data"]["assignments"].length).to eq(1)
      expect(body["data"]["exams"].length).to eq(1)
    end

    it "returns 404 for another user's course" do
      other = create(:course, user: create(:user))

      get "/api/v1/courses/#{other.id}", headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end

    it "returns 404 for nonexistent course" do
      get "/api/v1/courses/0", headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "PATCH /api/v1/courses/:id" do
    let(:course) { create(:course, user: user, code: "OLD") }

    it "updates the course" do
      patch "/api/v1/courses/#{course.id}", params: { course: { code: "NEW" } }, headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["code"]).to eq("NEW")
    end

    it "can archive a course" do
      patch "/api/v1/courses/#{course.id}", params: { course: { status: "archived" } }, headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(course.reload.status).to eq("archived")
    end

    it "returns 404 for another user's course" do
      other = create(:course, user: create(:user))
      patch "/api/v1/courses/#{other.id}", params: { course: { code: "X" } }, headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/courses/:id" do
    it "deletes the course and returns its id" do
      course = create(:course, user: user)

      delete "/api/v1/courses/#{course.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["id"]).to eq(course.id)
      expect(Course.find_by(id: course.id)).to be_nil
    end

    it "cascade deletes topics, assignments, exams" do
      course = create(:course, user: user)
      create(:topic, course: course)
      create(:assignment, course: course)
      create(:exam, course: course)

      expect {
        delete "/api/v1/courses/#{course.id}", headers: headers, as: :json
      }.to change(Topic, :count).by(-1)
        .and change(Assignment, :count).by(-1)
        .and change(Exam, :count).by(-1)
    end

    it "nullifies study session course_id" do
      course = create(:course, user: user)
      session = create(:study_session, user: user, course: course)

      delete "/api/v1/courses/#{course.id}", headers: headers, as: :json

      expect(session.reload.course_id).to be_nil
    end

    it "returns 404 for another user's course" do
      other = create(:course, user: create(:user))
      delete "/api/v1/courses/#{other.id}", headers: headers, as: :json

      expect(response).to have_http_status(:not_found)
    end
  end
end
