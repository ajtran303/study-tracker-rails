require "ostruct"

class DeadlinesBrowserController < ApplicationController
  def show
    @hide_done = params[:hideDone] != "false"
    courses = current_user.courses.active

    @deadlines = []

    assignments = Assignment.where(course: courses).where.not(due_date: nil).includes(:course)
    assignments = assignments.where.not(status: :done) if @hide_done
    assignments.each do |a|
      @deadlines << OpenStruct.new(
        id: a.id, kind: "assignment", title: a.title, due_date: a.due_date,
        done: a.done?, course: a.course, type_label: a.assignment_type.upcase,
        toggle_path: course_assignment_path(a.course, a),
        toggle_status: a.done? ? "pending" : "done",
        toggle_key: "assignment"
      )
    end

    exams = Exam.where(course: courses).where.not(due_date: nil).includes(:course)
    exams = exams.where.not(status: :completed) if @hide_done
    exams.each do |e|
      @deadlines << OpenStruct.new(
        id: e.id, kind: "exam", title: e.title, due_date: e.due_date,
        done: e.completed?, course: e.course, type_label: e.exam_type.upcase,
        toggle_path: course_exam_path(e.course, e),
        toggle_status: e.completed? ? "upcoming" : "completed",
        toggle_key: "exam"
      )
    end

    @deadlines.sort_by!(&:due_date)

    @grouped = {
      "Overdue" => @deadlines.select { |d| d.due_date < Time.current },
      "This Week" => @deadlines.select { |d| d.due_date >= Time.current && d.due_date <= Time.current.end_of_week },
      "Next Week" => @deadlines.select { |d| d.due_date > Time.current.end_of_week && d.due_date <= (Time.current + 1.week).end_of_week },
      "Later" => @deadlines.select { |d| d.due_date > (Time.current + 1.week).end_of_week }
    }
  end
end
