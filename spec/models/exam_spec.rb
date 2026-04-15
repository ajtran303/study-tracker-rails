require "rails_helper"

RSpec.describe Exam, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:course) }
    it { is_expected.to have_many(:exam_topics).dependent(:destroy) }
    it { is_expected.to have_many(:topics).through(:exam_topics) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:exam_type).with_values(quiz: 0, midterm: 1, final: 2) }
    it { is_expected.to define_enum_for(:status).with_values(upcoming: 0, completed: 1) }
  end
end
