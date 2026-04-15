require "rails_helper"

RSpec.describe SrsService do
  let(:defaults) { { current_interval: 0, current_ease_factor: 2.5, current_repetitions: 0 } }

  describe ".compute" do
    context "when quality < 3 (failure)" do
      it "resets interval to 1 and repetitions to 0" do
        result = described_class.compute(quality: 0, **defaults)

        expect(result.next_interval).to eq(1)
        expect(result.next_repetitions).to eq(0)
      end

      it "still adjusts ease factor" do
        result = described_class.compute(quality: 0, **defaults)

        expect(result.next_ease_factor).to be < 2.5
      end

      [0, 1, 2].each do |quality|
        it "treats quality=#{quality} as failure" do
          result = described_class.compute(quality: quality, **defaults)
          expect(result.next_repetitions).to eq(0)
        end
      end
    end

    context "when quality >= 3 (success)" do
      it "sets interval to 1 on first repetition" do
        result = described_class.compute(quality: 4, **defaults)

        expect(result.next_interval).to eq(1)
        expect(result.next_repetitions).to eq(1)
      end

      it "sets interval to 6 on second repetition" do
        result = described_class.compute(quality: 4, current_interval: 1, current_ease_factor: 2.5, current_repetitions: 1)

        expect(result.next_interval).to eq(6)
        expect(result.next_repetitions).to eq(2)
      end

      it "multiplies interval by ease factor on third+ repetition" do
        result = described_class.compute(quality: 4, current_interval: 6, current_ease_factor: 2.5, current_repetitions: 2)

        expect(result.next_interval).to eq(15) # round(6 * 2.5) = 15
        expect(result.next_repetitions).to eq(3)
      end

      it "rounds fractional intervals" do
        result = described_class.compute(quality: 3, current_interval: 6, current_ease_factor: 2.36, current_repetitions: 2)

        expect(result.next_interval).to eq(14) # round(6 * 2.36) = 14.16 -> 14
      end
    end

    context "ease factor" do
      it "increases with quality 5" do
        result = described_class.compute(quality: 5, **defaults)
        expect(result.next_ease_factor).to eq(2.6)
      end

      it "stays the same with quality 4" do
        result = described_class.compute(quality: 4, **defaults)
        expect(result.next_ease_factor).to eq(2.5)
      end

      it "decreases with quality 3" do
        result = described_class.compute(quality: 3, **defaults)
        expect(result.next_ease_factor).to eq(2.36)
      end

      it "floors at 1.3" do
        # Start with low ease factor and fail repeatedly
        result = described_class.compute(quality: 0, current_interval: 1, current_ease_factor: 1.3, current_repetitions: 0)

        expect(result.next_ease_factor).to eq(1.3)
      end

      it "clamps even with consecutive low scores" do
        ef = 2.5
        5.times do
          result = described_class.compute(quality: 0, current_interval: 1, current_ease_factor: ef, current_repetitions: 0)
          ef = result.next_ease_factor
        end
        expect(ef).to eq(1.3)
      end
    end

    context "next_review_at" do
      it "is set to noon UTC" do
        result = described_class.compute(quality: 4, **defaults)

        expect(result.next_review_at.hour).to eq(12)
        expect(result.next_review_at.min).to eq(0)
        expect(result.next_review_at.utc?).to be true
      end

      it "is current date + interval days" do
        travel_to Time.utc(2026, 4, 14, 10, 0, 0) do
          result = described_class.compute(quality: 4, current_interval: 6, current_ease_factor: 2.5, current_repetitions: 2)

          # interval = round(6 * 2.5) = 15
          expect(result.next_review_at).to eq(Time.utc(2026, 4, 29, 12, 0, 0))
        end
      end
    end

    context "edge cases" do
      it "raises for quality outside 0-5" do
        expect { described_class.compute(quality: 6, **defaults) }.to raise_error(ArgumentError)
        expect { described_class.compute(quality: -1, **defaults) }.to raise_error(ArgumentError)
      end

      [0, 1, 2, 3, 4, 5].each do |q|
        it "accepts quality=#{q}" do
          expect { described_class.compute(quality: q, **defaults) }.not_to raise_error
        end
      end
    end
  end
end
