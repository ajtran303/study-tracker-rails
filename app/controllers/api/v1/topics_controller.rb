module Api
  module V1
    class TopicsController < BaseController
      before_action :set_course, only: [:index, :create]
      before_action :set_topic, only: [:show, :update, :destroy]

      # GET /api/v1/courses/:course_id/topics
      def index
        topics = @course.topics.ordered
        render_success(topics.as_json(only: [:id, :title, :chapter, :assigned_date, :status, :created_at]))
      end

      # POST /api/v1/courses/:course_id/topics
      def create
        topic = @course.topics.build(topic_params)
        normalize_date!(topic, :assigned_date)

        if topic.save
          render_created(topic.as_json(only: [:id, :title, :chapter, :assigned_date, :status, :created_at]))
        else
          if topic.errors[:chapter]&.any? { |e| e.include?("unique") }
            render_conflict("Chapter '#{topic.chapter}' already exists in this course")
          else
            render_validation_error(topic.errors)
          end
        end
      end

      # GET /api/v1/topics/:id
      def show
        data = @topic.as_json(only: [:id, :title, :chapter, :assigned_date, :status, :created_at]).merge(
          flashcards: @topic.flashcards.ordered.as_json(only: [:id, :front, :back, :next_review_at, :ease_factor, :repetitions, :review_interval, :last_reviewed_at, :created_at]),
          exam_topics: @topic.exam_topics.includes(:exam).map do |et|
            { id: et.id, exam: et.exam.as_json(only: [:id, :title, :exam_type, :due_date, :status]) }
          end
        )
        render_success(data)
      end

      # PATCH /api/v1/topics/:id
      def update
        attrs = topic_params
        if attrs[:assigned_date].present?
          attrs[:assigned_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:assigned_date]))
        end

        if @topic.update(attrs)
          render_success(@topic.as_json(only: [:id, :title, :chapter, :assigned_date, :status, :created_at]))
        else
          if @topic.errors[:chapter]&.any? { |e| e.include?("unique") }
            render_conflict("Chapter '#{@topic.chapter}' already exists in this course")
          else
            render_validation_error(@topic.errors)
          end
        end
      end

      # DELETE /api/v1/topics/:id
      def destroy
        @topic.destroy!
        render_success({ id: @topic.id })
      end

      private

      def set_course
        @course = current_user.courses.find(params[:course_id])
      end

      def set_topic
        @topic = Topic.joins(:course).where(courses: { user_id: current_user.id }).find(params[:id])
      end

      def topic_params
        params.require(:topic).permit(:title, :chapter, :assigned_date, :status)
      end

      def normalize_date!(record, field)
        if record.send(field).present?
          record.send("#{field}=", TimezoneService.to_noon_utc(record.send(field)))
        end
      end
    end
  end
end
