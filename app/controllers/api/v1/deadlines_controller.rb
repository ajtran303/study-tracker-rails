module Api
  module V1
    class DeadlinesController < BaseController
      # GET /api/v1/deadlines
      def index
        hide_done = params[:hideDone] == "true"
        courses = current_user.courses.active

        deadlines = []

        assignments = Assignment.where(course: courses).where.not(due_date: nil)
        assignments = assignments.where.not(status: :done) if hide_done
        assignments.includes(:course).each do |a|
          deadlines << {
            id: a.id,
            kind: "assignment",
            title: a.title,
            due_date: a.due_date,
            done: a.done?,
            course_name: a.course.title,
            course_color: a.course.color,
            course_code: a.course.code,
            type: a.assignment_type
          }
        end

        exams = Exam.where(course: courses).where.not(due_date: nil)
        exams = exams.where.not(status: :completed) if hide_done
        exams.includes(:course).each do |e|
          deadlines << {
            id: e.id,
            kind: "exam",
            title: e.title,
            due_date: e.due_date,
            done: e.completed?,
            course_name: e.course.title,
            course_color: e.course.color,
            course_code: e.course.code,
            type: e.exam_type
          }
        end

        deadlines.sort_by! { |d| d[:due_date] }
        render_success(deadlines)
      end
    end
  end
end
