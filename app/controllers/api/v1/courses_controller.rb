module Api
  module V1
    class CoursesController < BaseController
      before_action :set_course, only: [:show, :update, :destroy]

      # GET /api/v1/courses
      def index
        status = params[:status]&.downcase || "active"
        unless Course.statuses.key?(status)
          return render_validation_error("Invalid status: #{status}. Must be 'active' or 'archived'.")
        end

        courses = current_user.courses.where(status: status).ordered
        data = courses.map do |course|
          course_json(course).merge(
            _count: {
              topics: course.topics.count,
              assignments: course.assignments.count,
              exams: course.exams.count
            }
          )
        end

        render_success(data)
      end

      # POST /api/v1/courses
      def create
        course = current_user.courses.build(course_params)

        if course.save
          render_created(course_json(course))
        else
          render_validation_error(course.errors)
        end
      end

      # GET /api/v1/courses/:id
      def show
        data = course_json(@course).merge(
          topics: @course.topics.ordered.as_json(only: [:id, :title, :chapter, :assigned_date, :status, :created_at]),
          assignments: @course.assignments.ordered.as_json(only: [:id, :title, :assignment_type, :due_date, :status, :created_at]),
          exams: @course.exams.includes(exam_topics: :topic).ordered.map do |exam|
            exam.as_json(only: [:id, :title, :exam_type, :due_date, :status, :created_at]).merge(
              exam_topics: exam.exam_topics.map do |et|
                { id: et.id, topic_id: et.topic_id, topic: { id: et.topic.id, title: et.topic.title, chapter: et.topic.chapter } }
              end
            )
          end
        )

        render_success(data)
      end

      # PATCH /api/v1/courses/:id
      def update
        if @course.update(course_params)
          render_success(course_json(@course))
        else
          render_validation_error(@course.errors)
        end
      end

      # DELETE /api/v1/courses/:id
      def destroy
        @course.destroy!
        render_success({ id: @course.id })
      end

      private

      def set_course
        @course = current_user.courses.find(params[:id])
      end

      def course_params
        params.require(:course).permit(:code, :title, :instructor, :term, :color, :status)
      end

      def course_json(course)
        course.as_json(only: [:id, :code, :title, :instructor, :term, :color, :status, :created_at, :updated_at])
      end
    end
  end
end
