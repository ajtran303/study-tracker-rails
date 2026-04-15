class TimerController < ApplicationController
  def show
    @courses = current_user.courses.active.ordered
    @recent_sessions = current_user.study_sessions.includes(:course).ordered.limit(10)
  end

  def create_session
    session_record = current_user.study_sessions.build(session_params)

    if session_params[:course_id].present?
      course = current_user.courses.find_by(id: session_params[:course_id])
      unless course
        redirect_to timer_path, alert: "Invalid course"
        return
      end
    end

    if session_record.save
      redirect_to timer_path, notice: "Session logged."
    else
      redirect_to timer_path, alert: session_record.errors.full_messages.join(", ")
    end
  end

  def update_session
    session_record = current_user.study_sessions.find(params[:id])
    if session_record.update(update_session_params)
      redirect_to timer_path, notice: "Session updated."
    else
      redirect_to timer_path, alert: session_record.errors.full_messages.join(", ")
    end
  end

  def destroy_session
    session_record = current_user.study_sessions.find(params[:id])
    session_record.destroy!
    redirect_to timer_path, notice: "Session deleted."
  end

  private

  def session_params
    params.require(:study_session).permit(:started_at, :ended_at, :duration_minutes, :course_id, :notes)
  end

  def update_session_params
    params.require(:study_session).permit(:duration_minutes, :notes)
  end
end
