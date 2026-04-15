module Api
  module V1
    class AssignmentsController < BaseController
      before_action :set_course, only: [:index, :create]
      before_action :set_assignment, only: [:update, :destroy]

      # GET /api/v1/courses/:course_id/assignments
      def index
        assignments = @course.assignments.ordered
        render_success(assignments.as_json(only: [:id, :title, :assignment_type, :due_date, :status, :created_at]))
      end

      # POST /api/v1/courses/:course_id/assignments
      def create
        assignment = @course.assignments.build(assignment_params)
        normalize_date!(assignment)

        if assignment.save
          render_created(assignment.as_json(only: [:id, :title, :assignment_type, :due_date, :status, :created_at]))
        else
          render_validation_error(assignment.errors)
        end
      end

      # PATCH /api/v1/assignments/:id
      def update
        attrs = assignment_params
        if attrs[:due_date].present?
          attrs[:due_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:due_date]))
        end

        if @assignment.update(attrs)
          render_success(@assignment.as_json(only: [:id, :title, :assignment_type, :due_date, :status, :created_at]))
        else
          render_validation_error(@assignment.errors)
        end
      end

      # DELETE /api/v1/assignments/:id
      def destroy
        @assignment.destroy!
        render_success({ id: @assignment.id })
      end

      private

      def set_course
        @course = current_user.courses.find(params[:course_id])
      end

      def set_assignment
        @assignment = Assignment.joins(:course).where(courses: { user_id: current_user.id }).find(params[:id])
      end

      def assignment_params
        params.require(:assignment).permit(:title, :assignment_type, :due_date, :status)
      end

      def normalize_date!(record)
        record.due_date = TimezoneService.to_noon_utc(record.due_date) if record.due_date.present?
      end
    end
  end
end
