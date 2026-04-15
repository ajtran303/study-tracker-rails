require "rails_helper"

RSpec.describe StudySession, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to belong_to(:course).optional }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:started_at) }
  end

  describe "auto-computing duration" do
    it "computes duration_minutes from started_at and ended_at" do
      session = build(:study_session, started_at: 2.hours.ago, ended_at: Time.current, duration_minutes: nil)
      session.save!
      expect(session.duration_minutes).to eq(120)
    end

    it "does not overwrite explicitly set duration_minutes" do
      session = build(:study_session, started_at: 2.hours.ago, ended_at: Time.current, duration_minutes: 90)
      session.save!
      expect(session.duration_minutes).to eq(90)
    end
  end
end
