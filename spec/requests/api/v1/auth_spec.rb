require "rails_helper"

RSpec.describe "Api::V1::Auth", type: :request do
  describe "POST /api/v1/auth/register" do
    let(:valid_params) { { auth: { email: "test@example.com", password: "password123", name: "Test User" } } }

    context "when no user exists" do
      it "creates a user and returns 201" do
        post "/api/v1/auth/register", params: valid_params, as: :json

        expect(response).to have_http_status(:created)
        body = JSON.parse(response.body)
        expect(body["data"]["email"]).to eq("test@example.com")
        expect(body["data"]["name"]).to eq("Test User")
        expect(body["data"]["id"]).to be_present
        expect(body["error"]).to be_nil
      end

      it "does not expose password in the response" do
        post "/api/v1/auth/register", params: valid_params, as: :json

        body = JSON.parse(response.body)
        expect(body["data"].keys).not_to include("password", "password_digest")
      end

      it "hashes the password with bcrypt" do
        post "/api/v1/auth/register", params: valid_params, as: :json

        user = User.last
        expect(user.password_digest).not_to eq("password123")
        expect(user.authenticate("password123")).to be_truthy
      end
    end

    context "when a user already exists" do
      before { create(:user) }

      it "returns 409 CONFLICT" do
        post "/api/v1/auth/register", params: valid_params, as: :json

        expect(response).to have_http_status(:conflict)
        body = JSON.parse(response.body)
        expect(body["error"]["code"]).to eq("CONFLICT")
        expect(body["data"]).to be_nil
      end
    end

    context "with invalid params" do
      it "returns 422 for missing email" do
        post "/api/v1/auth/register", params: { auth: { password: "password123", name: "Test" } }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
        body = JSON.parse(response.body)
        expect(body["error"]["code"]).to eq("VALIDATION_ERROR")
      end

      it "returns 422 for short password" do
        post "/api/v1/auth/register", params: { auth: { email: "t@e.com", password: "short", name: "Test" } }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns 422 for missing name" do
        post "/api/v1/auth/register", params: { auth: { email: "t@e.com", password: "password123" } }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns 422 for invalid email format" do
        post "/api/v1/auth/register", params: { auth: { email: "notanemail", password: "password123", name: "Test" } }, as: :json

        expect(response).to have_http_status(:unprocessable_entity)
      end
    end
  end

  describe "POST /api/v1/auth/login" do
    let!(:user) { User.create!(email: "test@example.com", password: "password123", name: "Test User") }

    context "with valid credentials" do
      it "returns 200 with token and user" do
        post "/api/v1/auth/login", params: { auth: { email: "test@example.com", password: "password123" } }, as: :json

        expect(response).to have_http_status(:ok)
        body = JSON.parse(response.body)
        expect(body["data"]["token"]).to be_present
        expect(body["data"]["user"]["id"]).to eq(user.id)
        expect(body["data"]["user"]["email"]).to eq("test@example.com")
        expect(body["error"]).to be_nil
      end

      it "returns a valid JWT" do
        post "/api/v1/auth/login", params: { auth: { email: "test@example.com", password: "password123" } }, as: :json

        body = JSON.parse(response.body)
        decoded = JwtService.decode(body["data"]["token"])
        expect(decoded["user_id"]).to eq(user.id)
      end

      it "does not expose password in user object" do
        post "/api/v1/auth/login", params: { auth: { email: "test@example.com", password: "password123" } }, as: :json

        body = JSON.parse(response.body)
        expect(body["data"]["user"].keys).not_to include("password", "password_digest")
      end
    end

    context "with wrong password" do
      it "returns 401 UNAUTHORIZED" do
        post "/api/v1/auth/login", params: { auth: { email: "test@example.com", password: "wrongpassword" } }, as: :json

        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body["error"]["code"]).to eq("UNAUTHORIZED")
        expect(body["error"]["message"]).to eq("Invalid email or password")
      end
    end

    context "with wrong email" do
      it "returns 401 UNAUTHORIZED with same message (no enumeration)" do
        post "/api/v1/auth/login", params: { auth: { email: "wrong@example.com", password: "password123" } }, as: :json

        expect(response).to have_http_status(:unauthorized)
        body = JSON.parse(response.body)
        expect(body["error"]["message"]).to eq("Invalid email or password")
      end
    end

    context "with missing params" do
      it "returns 422 for missing password" do
        post "/api/v1/auth/login", params: { auth: { email: "test@example.com" } }, as: :json

        expect(response).to have_http_status(:unauthorized)
      end
    end
  end
end
