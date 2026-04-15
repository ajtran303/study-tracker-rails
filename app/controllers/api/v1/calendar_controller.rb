module Api
  module V1
    class CalendarController < BaseController
      # GET /api/v1/calendar
      def index
        unless params[:start].present? && params[:end].present?
          return render_validation_error("start and end query params are required (YYYY-MM-DD)")
        end

        begin
          start_date = Date.parse(params[:start]).beginning_of_day
          end_date = Date.parse(params[:end]).end_of_day
        rescue Date::Error
          return render_validation_error("Invalid date format. Use YYYY-MM-DD.")
        end

        courses = current_user.courses
        events = []

        Topic.where(course: courses)
          .where(assigned_date: start_date..end_date)
          .includes(:course).each do |t|
          events << calendar_event(t.id, "topic", t.title, t.assigned_date, t.course)
        end

        Assignment.where(course: courses)
          .where(due_date: start_date..end_date)
          .includes(:course).each do |a|
          events << calendar_event(a.id, "assignment", a.title, a.due_date, a.course)
        end

        Exam.where(course: courses)
          .where(due_date: start_date..end_date)
          .includes(:course).each do |e|
          events << calendar_event(e.id, "exam", e.title, e.due_date, e.course)
        end

        events.sort_by! { |e| e[:date] }
        render_success(events)
      end

      private

      def calendar_event(id, type, title, date, course)
        {
          id: id,
          type: type,
          title: title,
          date: date,
          course_name: course.title,
          course_color: course.color,
          course_code: course.code
        }
      end
    end
  end
end
