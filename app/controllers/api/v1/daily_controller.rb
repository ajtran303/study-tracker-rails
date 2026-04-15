module Api
  module V1
    class DailyController < BaseController
      # GET /api/v1/daily
      def show
        tz = TimezoneService::DEFAULT_TZ
        today = TimezoneService.day_bounds_in_tz(Time.current, tz)
        week = TimezoneService.week_bounds_in_tz(Time.current, tz)

        courses = current_user.courses.active

        # Deadlines: due within 7 days, not done
        deadline_cutoff = 7.days.from_now
        deadlines = build_deadlines(courses, deadline_cutoff)

        # In-progress topics
        in_progress_topics = Topic.where(course: courses, status: :started)
          .includes(:course)
          .map { |t| topic_item(t) }

        # Next topics: first NOT_STARTED per course
        next_topics = courses.includes(:topics).filter_map do |c|
          topic = c.topics.where(status: :not_started).ordered.first
          topic_item(topic) if topic
        end

        # SRS due count
        srs_due_count = Flashcard
          .joins(topic: { exam_topics: :exam })
          .where(exams: { status: :upcoming })
          .where(topics: { course_id: courses.select(:id) })
          .where("flashcards.next_review_at IS NULL OR flashcards.next_review_at <= ?", Time.current)
          .distinct
          .count

        # Stats
        today_minutes = current_user.study_sessions
          .where(started_at: today[:start]..today[:end])
          .sum(:duration_minutes)

        week_sessions = current_user.study_sessions
          .where(started_at: week[:start]..week[:end])
        week_total = week_sessions.sum(:duration_minutes)
        days_in_week = [(Time.current.to_date - week[:start].to_date).to_i + 1, 1].max
        week_average = (week_total.to_f / days_in_week).round

        streak = compute_streak(tz)

        render_success({
          deadlines: deadlines,
          in_progress_topics: in_progress_topics,
          next_topics: next_topics,
          srs_due_count: srs_due_count,
          stats: {
            today_minutes: today_minutes,
            week_average: week_average,
            streak: streak
          }
        })
      end

      private

      def build_deadlines(courses, cutoff)
        deadlines = []

        Assignment.where(course: courses)
          .where.not(status: :done)
          .where(due_date: ..cutoff)
          .where.not(due_date: nil)
          .includes(:course).each do |a|
          deadlines << {
            id: a.id, kind: "assignment", title: a.title, due_date: a.due_date,
            done: false, course_name: a.course.title, course_color: a.course.color,
            course_code: a.course.code, type: a.assignment_type
          }
        end

        Exam.where(course: courses)
          .where.not(status: :completed)
          .where(due_date: ..cutoff)
          .where.not(due_date: nil)
          .includes(:course).each do |e|
          deadlines << {
            id: e.id, kind: "exam", title: e.title, due_date: e.due_date,
            done: false, course_name: e.course.title, course_color: e.course.color,
            course_code: e.course.code, type: e.exam_type
          }
        end

        deadlines.sort_by { |d| d[:due_date] }
      end

      def topic_item(topic)
        {
          id: topic.id, title: topic.title, chapter: topic.chapter,
          course_name: topic.course.title, course_color: topic.course.color,
          course_id: topic.course.id, course_code: topic.course.code
        }
      end

      def compute_streak(tz)
        streak = 0
        date = Time.current

        loop do
          bounds = TimezoneService.day_bounds_in_tz(date, tz)
          has_session = current_user.study_sessions
            .where(started_at: bounds[:start]..bounds[:end])
            .exists?

          break unless has_session
          streak += 1
          date -= 1.day
        end

        streak
      end
    end
  end
end
