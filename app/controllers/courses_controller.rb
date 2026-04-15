class CoursesController < ApplicationController
  before_action :set_course, only: [:show, :edit, :update, :destroy]

  def index
    @active_courses = current_user.courses.active.ordered.includes(:topics, :assignments, :exams)
    @show_archived = params[:archived] == "true"
    @archived_courses = @show_archived ? current_user.courses.archived.ordered.includes(:topics, :assignments, :exams) : []
  end

  def show
    @topics = @course.topics.ordered
    @assignments = @course.assignments.ordered
    @exams = @course.exams.includes(exam_topics: :topic).ordered
    @tab = params[:tab] || "topics"
  end

  def new
    @course = current_user.courses.build
  end

  def create
    @course = current_user.courses.build(course_params)
    if @course.save
      redirect_to course_path(@course), notice: "Course created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @course.update(course_params)
      redirect_to course_path(@course), notice: "Course updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @course.destroy!
    redirect_to courses_path, notice: "Course deleted."
  end

  private

  def set_course
    @course = current_user.courses.find(params[:id])
  end

  def course_params
    params.require(:course).permit(:code, :title, :instructor, :term, :color, :status)
  end
end
