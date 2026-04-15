class CalendarBrowserController < ApplicationController
  def show
    @current_date = params[:date].present? ? Date.parse(params[:date]) : Date.current
    @month_start = @current_date.beginning_of_month
    @month_end = @current_date.end_of_month

    courses = current_user.courses
    @events = {}

    # Expand range to cover full calendar grid
    grid_start = @month_start.beginning_of_week(:monday)
    grid_end = @month_end.end_of_week(:monday)

    Topic.where(course: courses, assigned_date: grid_start.beginning_of_day..grid_end.end_of_day)
      .includes(:course).each do |t|
      date = t.assigned_date.to_date
      (@events[date] ||= []) << { type: "topic", title: t.title, course: t.course }
    end

    Assignment.where(course: courses, due_date: grid_start.beginning_of_day..grid_end.end_of_day)
      .includes(:course).each do |a|
      date = a.due_date.to_date
      (@events[date] ||= []) << { type: "assignment", title: a.title, course: a.course }
    end

    Exam.where(course: courses, due_date: grid_start.beginning_of_day..grid_end.end_of_day)
      .includes(:course).each do |e|
      date = e.due_date.to_date
      (@events[date] ||= []) << { type: "exam", title: e.title, course: e.course }
    end

    @selected_date = params[:selected].present? ? Date.parse(params[:selected]) : nil
    @selected_events = @selected_date ? (@events[@selected_date] || []) : []
  end
end
