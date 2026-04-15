require "rails_helper"

RSpec.describe Assignment, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:course) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:title) }
  end

  describe "enums" do
    it { is_expected.to define_enum_for(:assignment_type).with_values(lab: 0, project: 1, discussion: 2, homework: 3) }
    it { is_expected.to define_enum_for(:status).with_values(pending: 0, done: 1) }
  end
end
