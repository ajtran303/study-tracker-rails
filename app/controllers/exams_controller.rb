class ExamsController < ApplicationController
  before_action :set_course
  before_action :set_exam, only: [:update, :destroy]

  def create
    @exam = @course.exams.build(exam_params)
    @exam.due_date = TimezoneService.to_noon_utc(@exam.due_date) if @exam.due_date.present?

    if @exam.save
      update_topic_links(@exam)
      redirect_to course_path(@course, tab: "exams"), notice: "Exam created."
    else
      redirect_to course_path(@course, tab: "exams"), alert: @exam.errors.full_messages.join(", ")
    end
  end

  def update
    attrs = exam_params
    if attrs[:due_date].present?
      attrs[:due_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:due_date]))
    end

    if @exam.update(attrs)
      update_topic_links(@exam)
      redirect_to course_path(@course, tab: "exams"), notice: "Exam updated."
    else
      redirect_to course_path(@course, tab: "exams"), alert: @exam.errors.full_messages.join(", ")
    end
  end

  def destroy
    @exam.destroy!
    redirect_to course_path(@course, tab: "exams"), notice: "Exam deleted."
  end

  private

  def set_course
    @course = current_user.courses.find(params[:course_id])
  end

  def set_exam
    @exam = @course.exams.find(params[:id])
  end

  def exam_params
    params.require(:exam).permit(:title, :exam_type, :due_date, :status)
  end

  def update_topic_links(exam)
    if params[:exam][:topic_ids].is_a?(Array)
      valid_ids = @course.topics.where(id: params[:exam][:topic_ids]).pluck(:id)
      exam.exam_topics.destroy_all
      valid_ids.each { |tid| exam.exam_topics.create!(topic_id: tid) }
    end
  end
end
