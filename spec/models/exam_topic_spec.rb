require "rails_helper"

RSpec.describe ExamTopic, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:exam) }
    it { is_expected.to belong_to(:topic) }
  end

  describe "validations" do
    subject { build(:exam_topic) }

    it { is_expected.to validate_uniqueness_of(:topic_id).scoped_to(:exam_id).with_message("is already linked to this exam") }
  end
end
