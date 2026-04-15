module Api
  module V1
    class StudySessionsController < BaseController
      before_action :set_study_session, only: [:update, :destroy]

      # GET /api/v1/study-sessions
      def index
        sessions = current_user.study_sessions.includes(:course).ordered
        sessions = sessions.where(course_id: params[:course_id]) if params[:course_id].present?

        data = sessions.map { |s| session_json(s) }
        render_success(data)
      end

      # POST /api/v1/study-sessions
      def create
        session = current_user.study_sessions.build(session_params)

        if params.dig(:study_session, :course_id).present?
          course = current_user.courses.find_by(id: params[:study_session][:course_id])
          return render_validation_error("Course not found or not owned by user") unless course
          session.course = course
        end

        if session.save
          render_created(session_json(session))
        else
          render_validation_error(session.errors)
        end
      end

      # PATCH /api/v1/study-sessions/:id
      def update
        if @study_session.update(update_params)
          render_success(session_json(@study_session))
        else
          render_validation_error(@study_session.errors)
        end
      end

      # DELETE /api/v1/study-sessions/:id
      def destroy
        @study_session.destroy!
        render_success({ id: @study_session.id })
      end

      # GET /api/v1/study-sessions/stats
      def stats
        sessions = current_user.study_sessions

        total_minutes = sessions.sum(:duration_minutes)
        session_count = sessions.count

        by_course = sessions
          .where.not(course_id: nil)
          .joins(:course)
          .group("courses.id", "courses.title", "courses.color")
          .sum(:duration_minutes)
          .map do |(course_id, name, color), minutes|
            { course_id: course_id, name: name, color: color, total_minutes: minutes }
          end

        render_success({
          total_minutes: total_minutes,
          session_count: session_count,
          by_course: by_course
        })
      end

      private

      def set_study_session
        @study_session = current_user.study_sessions.find(params[:id])
      end

      def session_params
        params.require(:study_session).permit(:started_at, :ended_at, :duration_minutes, :notes)
      end

      def update_params
        params.require(:study_session).permit(:ended_at, :duration_minutes, :notes)
      end

      def session_json(session)
        json = session.as_json(only: [:id, :started_at, :ended_at, :duration_minutes, :notes, :course_id, :created_at])
        if session.course
          json["course"] = { title: session.course.title, color: session.course.color }
        end
        json
      end
    end
  end
end
