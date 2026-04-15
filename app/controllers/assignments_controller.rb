class AssignmentsController < ApplicationController
  before_action :set_course
  before_action :set_assignment, only: [:update, :destroy]

  def create
    @assignment = @course.assignments.build(assignment_params)
    @assignment.due_date = TimezoneService.to_noon_utc(@assignment.due_date) if @assignment.due_date.present?

    if @assignment.save
      redirect_to course_path(@course, tab: "assignments"), notice: "Assignment created."
    else
      redirect_to course_path(@course, tab: "assignments"), alert: @assignment.errors.full_messages.join(", ")
    end
  end

  def update
    attrs = assignment_params
    if attrs[:due_date].present?
      attrs[:due_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:due_date]))
    end

    if @assignment.update(attrs)
      redirect_to course_path(@course, tab: "assignments"), notice: "Assignment updated."
    else
      redirect_to course_path(@course, tab: "assignments"), alert: @assignment.errors.full_messages.join(", ")
    end
  end

  def destroy
    @assignment.destroy!
    redirect_to course_path(@course, tab: "assignments"), notice: "Assignment deleted."
  end

  private

  def set_course
    @course = current_user.courses.find(params[:course_id])
  end

  def set_assignment
    @assignment = @course.assignments.find(params[:id])
  end

  def assignment_params
    params.require(:assignment).permit(:title, :assignment_type, :due_date, :status)
  end
end
