require "rails_helper"

RSpec.describe Topic, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:course) }
    it { is_expected.to have_many(:flashcards).dependent(:destroy) }
    it { is_expected.to have_many(:exam_topics).dependent(:destroy) }
    it { is_expected.to have_many(:exams).through(:exam_topics) }
  end

  describe "validations" do
    subject { build(:topic) }

    it { is_expected.to validate_presence_of(:title) }
    it { is_expected.to validate_presence_of(:chapter) }
    it { is_expected.to validate_uniqueness_of(:chapter).scoped_to(:course_id).case_insensitive.with_message("must be unique within a course") }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:status).with_values(not_started: 0, started: 1, done: 2) }
  end

  describe ".ordered" do
    it "orders by assigned_date asc (nulls last), then created_at asc" do
      course = create(:course)
      topic_null = create(:topic, course: course, chapter: "3", assigned_date: nil)
      topic_late = create(:topic, course: course, chapter: "2", assigned_date: 2.days.from_now)
      topic_early = create(:topic, course: course, chapter: "1", assigned_date: 1.day.from_now)

      expect(Topic.ordered).to eq([topic_early, topic_late, topic_null])
    end
  end
end
