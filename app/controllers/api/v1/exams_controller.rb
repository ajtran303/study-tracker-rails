module Api
  module V1
    class ExamsController < BaseController
      before_action :set_course, only: [:index, :create]
      before_action :set_exam, only: [:show, :update, :destroy]

      # GET /api/v1/courses/:course_id/exams
      def index
        exams = @course.exams.ordered
        render_success(exams.as_json(only: [:id, :title, :exam_type, :due_date, :status, :created_at]))
      end

      # POST /api/v1/courses/:course_id/exams
      def create
        exam = @course.exams.build(exam_params)
        normalize_date!(exam)

        if exam.save
          render_created(exam.as_json(only: [:id, :title, :exam_type, :due_date, :status, :created_at]))
        else
          render_validation_error(exam.errors)
        end
      end

      # GET /api/v1/exams/:id
      def show
        data = @exam.as_json(only: [:id, :title, :exam_type, :due_date, :status, :created_at]).merge(
          exam_topics: @exam.exam_topics.includes(:topic).map do |et|
            { id: et.id, topic_id: et.topic_id, topic: et.topic.as_json(only: [:id, :title, :chapter]) }
          end
        )
        render_success(data)
      end

      # PATCH /api/v1/exams/:id
      def update
        attrs = exam_params
        topic_ids = params.dig(:exam, :topic_ids)

        if attrs[:due_date].present?
          attrs[:due_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:due_date]))
        end

        ActiveRecord::Base.transaction do
          @exam.update!(attrs)

          if topic_ids.is_a?(Array)
            # Validate all topics belong to the same course
            valid_topic_ids = @exam.course.topics.where(id: topic_ids).pluck(:id)
            if valid_topic_ids.length != topic_ids.length
              invalid = topic_ids.map(&:to_i) - valid_topic_ids
              raise ActiveRecord::RecordInvalid.new(@exam), "Topics #{invalid.join(', ')} do not belong to this course"
            end

            @exam.exam_topics.destroy_all
            valid_topic_ids.each { |tid| @exam.exam_topics.create!(topic_id: tid) }
          end
        end

        render_success(
          @exam.as_json(only: [:id, :title, :exam_type, :due_date, :status, :created_at]).merge(
            exam_topics: @exam.exam_topics.reload.includes(:topic).map do |et|
              { id: et.id, topic_id: et.topic_id, topic: et.topic.as_json(only: [:id, :title, :chapter]) }
            end
          )
        )
      rescue ActiveRecord::RecordInvalid => e
        render_validation_error(e.message)
      end

      # DELETE /api/v1/exams/:id
      def destroy
        @exam.destroy!
        render_success({ id: @exam.id })
      end

      private

      def set_course
        @course = current_user.courses.find(params[:course_id])
      end

      def set_exam
        @exam = Exam.joins(:course).where(courses: { user_id: current_user.id }).find(params[:id])
      end

      def exam_params
        params.require(:exam).permit(:title, :exam_type, :due_date, :status)
      end

      def normalize_date!(record)
        record.due_date = TimezoneService.to_noon_utc(record.due_date) if record.due_date.present?
      end
    end
  end
end
