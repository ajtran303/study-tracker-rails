class TopicsController < ApplicationController
  before_action :set_course
  before_action :set_topic, only: [:update, :destroy]

  def create
    @topic = @course.topics.build(topic_params)
    @topic.assigned_date = TimezoneService.to_noon_utc(@topic.assigned_date) if @topic.assigned_date.present?

    if @topic.save
      redirect_to course_path(@course, tab: "topics"), notice: "Topic created."
    else
      redirect_to course_path(@course, tab: "topics"), alert: @topic.errors.full_messages.join(", ")
    end
  end

  def update
    attrs = topic_params
    if attrs[:assigned_date].present?
      attrs[:assigned_date] = TimezoneService.to_noon_utc(Time.parse(attrs[:assigned_date]))
    end

    if @topic.update(attrs)
      redirect_to course_path(@course, tab: "topics"), notice: "Topic updated."
    else
      redirect_to course_path(@course, tab: "topics"), alert: @topic.errors.full_messages.join(", ")
    end
  end

  def destroy
    @topic.destroy!
    redirect_to course_path(@course, tab: "topics"), notice: "Topic deleted."
  end

  private

  def set_course
    @course = current_user.courses.find(params[:course_id])
  end

  def set_topic
    @topic = @course.topics.find(params[:id])
  end

  def topic_params
    params.require(:topic).permit(:title, :chapter, :assigned_date, :status)
  end
end
