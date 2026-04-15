module Api
  module V1
    class FlashcardsController < BaseController
      # GET /api/v1/flashcards
      def index
        if params[:topic_id].present?
          topic = Topic.joins(:course).where(courses: { user_id: current_user.id }).find(params[:topic_id])
          flashcards = topic.flashcards.ordered
        elsif params[:course_id].present?
          course = current_user.courses.find(params[:course_id])
          flashcards = Flashcard.joins(:topic).where(topics: { course_id: course.id }).order(created_at: :asc)
        else
          flashcards = Flashcard.joins(topic: :course).where(courses: { user_id: current_user.id }).order(created_at: :asc)
        end

        render_success(flashcards.as_json(only: [:id, :front, :back, :next_review_at, :ease_factor, :repetitions, :review_interval, :last_reviewed_at, :topic_id, :created_at]))
      end

      # POST /api/v1/flashcards/upload
      def upload
        topic_id = params[:topic_id]
        cards = params[:cards]
        replace = params[:replace] == true || params[:replace] == "true"

        unless topic_id.present? && cards.is_a?(Array) && cards.any?
          return render_validation_error("topicId and cards (non-empty array) are required")
        end

        topic = Topic.joins(:course).where(courses: { user_id: current_user.id }).find_by(id: topic_id)
        return render_not_found("Topic not found") unless topic

        cards.each_with_index do |card, i|
          unless card[:front].present? && card[:back].present?
            return render_validation_error("Card at index #{i}: front and back are required")
          end
        end

        ActiveRecord::Base.transaction do
          topic.flashcards.destroy_all if replace

          cards.each do |card|
            topic.flashcards.create!(
              front: card[:front],
              back: card[:back],
              ease_factor: 2.5,
              repetitions: 0,
              review_interval: 0.0,
              next_review_at: nil
            )
          end
        end

        render_created({ count: cards.length })
      end

      # GET /api/v1/flashcards/review
      def review
        # Cards due for review where the topic has at least one exam-topic link to an UPCOMING exam
        flashcards = Flashcard
          .joins(topic: { exam_topics: :exam })
          .where(exams: { status: :upcoming })
          .where(topics: { course_id: current_user.courses.select(:id) })
          .where("flashcards.next_review_at IS NULL OR flashcards.next_review_at <= ?", Time.current)
          .distinct
          .order(Arel.sql("flashcards.next_review_at ASC NULLS FIRST"))

        # Shuffle for randomized review
        data = flashcards.map do |fc|
          fc.as_json(only: [:id, :front, :back, :next_review_at, :ease_factor, :repetitions, :review_interval, :topic_id, :created_at]).merge(
            topic_title: fc.topic.title,
            course_code: fc.topic.course.code
          )
        end.shuffle

        render_success(data)
      end

      # POST /api/v1/flashcards/:id/review
      def submit_review
        flashcard = Flashcard.joins(topic: :course).where(courses: { user_id: current_user.id }).find(params[:id])

        quality = params[:quality].to_i
        unless (0..5).include?(quality)
          return render_validation_error("quality must be an integer between 0 and 5")
        end

        result = SrsService.compute(
          quality: quality,
          current_interval: flashcard.review_interval,
          current_ease_factor: flashcard.ease_factor,
          current_repetitions: flashcard.repetitions
        )

        flashcard.update!(
          review_interval: result.next_interval,
          ease_factor: result.next_ease_factor,
          repetitions: result.next_repetitions,
          next_review_at: result.next_review_at,
          last_reviewed_at: Time.current
        )

        render_success(flashcard.as_json(only: [:id, :front, :back, :next_review_at, :ease_factor, :repetitions, :review_interval, :last_reviewed_at, :topic_id, :created_at]))
      end
    end
  end
end
