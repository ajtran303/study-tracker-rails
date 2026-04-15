require "rails_helper"

RSpec.describe Course, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:user) }
    it { is_expected.to have_many(:topics).dependent(:destroy) }
    it { is_expected.to have_many(:assignments).dependent(:destroy) }
    it { is_expected.to have_many(:exams).dependent(:destroy) }
    it { is_expected.to have_many(:study_sessions).dependent(:nullify) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:code) }
    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to allow_value("#ff0000").for(:color) }
    it { is_expected.to allow_value("#6366f1").for(:color) }
    it { is_expected.to_not allow_value("red").for(:color) }
    it { is_expected.to_not allow_value("#fff").for(:color) }
    it { is_expected.to allow_value(nil).for(:color) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:status).with_values(active: 0, archived: 1) }
  end

  describe ".ordered" do
    it "orders by code ascending then created_at ascending" do
      user = create(:user)
      course_b = create(:course, user: user, code: "BIOL 101")
      course_a = create(:course, user: user, code: "ANTH 200")

      expect(Course.ordered).to eq([course_a, course_b])
    end
  end
end
