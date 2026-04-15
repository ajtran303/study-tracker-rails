require "rails_helper"

RSpec.describe Flashcard, type: :model do
  describe "associations" do
    it { is_expected.to belong_to(:topic) }
  end

  describe "validations" do
    it { is_expected.to validate_presence_of(:front) }
    it { is_expected.to validate_presence_of(:back) }
  end

  describe ".due_for_review" do
    it "includes cards with null next_review_at" do
      flashcard = create(:flashcard, next_review_at: nil)
      expect(Flashcard.due_for_review).to include(flashcard)
    end

    it "includes cards with next_review_at in the past" do
      flashcard = create(:flashcard, next_review_at: 1.hour.ago)
      expect(Flashcard.due_for_review).to include(flashcard)
    end

    it "excludes cards with next_review_at in the future" do
      flashcard = create(:flashcard, next_review_at: 1.hour.from_now)
      expect(Flashcard.due_for_review).not_to include(flashcard)
    end
  end
end
