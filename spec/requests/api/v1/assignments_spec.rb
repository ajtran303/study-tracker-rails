require "rails_helper"

RSpec.describe "Api::V1::Assignments", type: :request do
  let(:user) { create(:user) }
  let(:headers) { auth_headers(user) }
  let(:course) { create(:course, user: user) }

  describe "GET /api/v1/courses/:course_id/assignments" do
    it "returns assignments ordered by due_date (nulls last)" do
      a_null = create(:assignment, course: course, title: "No Date", due_date: nil)
      a_late = create(:assignment, course: course, title: "Late", due_date: 5.days.from_now)
      a_early = create(:assignment, course: course, title: "Early", due_date: 1.day.from_now)

      get "/api/v1/courses/#{course.id}/assignments", headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"].map { |a| a["title"] }).to eq(["Early", "Late", "No Date"])
    end

    it "returns 404 for another user's course" do
      other = create(:course, user: create(:user))
      get "/api/v1/courses/#{other.id}/assignments", headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end

    it "returns 401 without auth" do
      get "/api/v1/courses/#{course.id}/assignments", as: :json
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "POST /api/v1/courses/:course_id/assignments" do
    it "creates an assignment with defaults" do
      post "/api/v1/courses/#{course.id}/assignments",
        params: { assignment: { title: "Lab 1" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:created)
      body = JSON.parse(response.body)
      expect(body["data"]["title"]).to eq("Lab 1")
      expect(body["data"]["assignment_type"]).to eq("homework")
      expect(body["data"]["status"]).to eq("pending")
    end

    it "accepts type and due_date" do
      post "/api/v1/courses/#{course.id}/assignments",
        params: { assignment: { title: "Project 1", assignment_type: "project", due_date: "2026-05-01" } },
        headers: headers, as: :json

      body = JSON.parse(response.body)
      expect(body["data"]["assignment_type"]).to eq("project")
      expect(body["data"]["due_date"]).to include("12:00:00")
    end

    it "returns 422 for missing title" do
      post "/api/v1/courses/#{course.id}/assignments",
        params: { assignment: { assignment_type: "lab" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/assignments/:id" do
    let(:assignment) { create(:assignment, course: course, status: :pending) }

    it "updates assignment fields" do
      patch "/api/v1/assignments/#{assignment.id}",
        params: { assignment: { status: "done", title: "Updated" } },
        headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body["data"]["status"]).to eq("done")
      expect(body["data"]["title"]).to eq("Updated")
    end

    it "returns 404 for another user's assignment" do
      other = create(:assignment, course: create(:course, user: create(:user)))
      patch "/api/v1/assignments/#{other.id}",
        params: { assignment: { title: "X" } },
        headers: headers, as: :json
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "DELETE /api/v1/assignments/:id" do
    it "deletes the assignment" do
      assignment = create(:assignment, course: course)

      delete "/api/v1/assignments/#{assignment.id}", headers: headers, as: :json

      expect(response).to have_http_status(:ok)
      expect(Assignment.find_by(id: assignment.id)).to be_nil
    end
  end
end
