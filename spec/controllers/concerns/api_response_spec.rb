require "rails_helper"

# Test the concern via a anonymous controller
RSpec.describe ApiResponse, type: :controller do
  controller(ActionController::API) do
    include ApiResponse

    def success_action
      render_success({ message: "ok" })
    end

    def created_action
      render_created({ id: "123" })
    end

    def unauthorized_action
      render_unauthorized
    end

    def not_found_action
      render_not_found("Course not found")
    end

    def conflict_action
      render_conflict("Email already taken")
    end

    def validation_error_action
      render_validation_error("Title can't be blank")
    end

    def internal_error_action
      render_internal_error
    end
  end

  before do
    routes.draw do
      get "success_action" => "anonymous#success_action"
      get "created_action" => "anonymous#created_action"
      get "unauthorized_action" => "anonymous#unauthorized_action"
      get "not_found_action" => "anonymous#not_found_action"
      get "conflict_action" => "anonymous#conflict_action"
      get "validation_error_action" => "anonymous#validation_error_action"
      get "internal_error_action" => "anonymous#internal_error_action"
    end
  end

  it "renders success envelope with 200" do
    get :success_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:ok)
    expect(body["data"]).to eq({ "message" => "ok" })
    expect(body["error"]).to be_nil
  end

  it "renders created envelope with 201" do
    get :created_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:created)
    expect(body["data"]).to eq({ "id" => "123" })
    expect(body["error"]).to be_nil
  end

  it "renders unauthorized with 401" do
    get :unauthorized_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:unauthorized)
    expect(body["data"]).to be_nil
    expect(body["error"]["code"]).to eq("UNAUTHORIZED")
  end

  it "renders not_found with 404" do
    get :not_found_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:not_found)
    expect(body["error"]["code"]).to eq("NOT_FOUND")
    expect(body["error"]["message"]).to eq("Course not found")
  end

  it "renders conflict with 409" do
    get :conflict_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:conflict)
    expect(body["error"]["code"]).to eq("CONFLICT")
  end

  it "renders validation_error with 422" do
    get :validation_error_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:unprocessable_entity)
    expect(body["error"]["code"]).to eq("VALIDATION_ERROR")
  end

  it "renders internal_error with 500" do
    get :internal_error_action
    body = JSON.parse(response.body)

    expect(response).to have_http_status(:internal_server_error)
    expect(body["error"]["code"]).to eq("INTERNAL_ERROR")
  end

  it "never exposes stack traces in error responses" do
    get :internal_error_action
    body = JSON.parse(response.body)

    expect(body["error"]["message"]).to eq("Internal server error")
    expect(body.to_s).not_to include("backtrace")
  end
end
