require "rails_helper"

RSpec.describe JwtService do
  describe ".encode and .decode" do
    it "round-trips a payload" do
      payload = { "user_id" => "abc-123" }
      token = described_class.encode(payload)
      decoded = described_class.decode(token)

      expect(decoded["user_id"]).to eq("abc-123")
    end

    it "includes expiration in the token" do
      token = described_class.encode({ "user_id" => "abc" })
      decoded = described_class.decode(token)

      expect(decoded["exp"]).to be_present
    end

    it "returns nil for expired tokens" do
      token = described_class.encode({ "user_id" => "abc" }, expiration: 1.second.ago)
      decoded = described_class.decode(token)

      expect(decoded).to be_nil
    end

    it "returns nil for tampered tokens" do
      decoded = described_class.decode("invalid.token.here")
      expect(decoded).to be_nil
    end

    it "returns nil for nil input" do
      expect(described_class.decode(nil)).to be_nil
    end
  end
end
