class PagesController < ApplicationController
  def home
    tz = TimezoneService::DEFAULT_TZ
    today = TimezoneService.day_bounds_in_tz(Time.current, tz)
    week = TimezoneService.week_bounds_in_tz(Time.current, tz)

    courses = current_user.courses.active

    # Stats
    @today_minutes = current_user.study_sessions
      .where(started_at: today[:start]..today[:end])
      .sum(:duration_minutes)

    week_sessions = current_user.study_sessions.where(started_at: week[:start]..week[:end])
    week_total = week_sessions.sum(:duration_minutes)
    days_in_week = [(Time.current.to_date - week[:start].to_date).to_i + 1, 1].max
    @week_average = (week_total.to_f / days_in_week).round

    # Streak
    @streak = compute_streak(tz)

    # SRS due count
    @srs_due_count = Flashcard
      .joins(topic: { exam_topics: :exam })
      .where(exams: { status: :upcoming })
      .where(topics: { course_id: courses.select(:id) })
      .where("flashcards.next_review_at IS NULL OR flashcards.next_review_at <= ?", Time.current)
      .distinct
      .count

    # Deadlines (next 7 days, not done)
    deadline_cutoff = 7.days.from_now
    @deadlines = []

    Assignment.where(course: courses)
      .where.not(status: :done)
      .where(due_date: ..deadline_cutoff)
      .where.not(due_date: nil)
      .includes(:course).each do |a|
      @deadlines << { id: a.id, kind: "assignment", title: a.title, due_date: a.due_date,
                      course: a.course, type_label: a.assignment_type.upcase }
    end

    Exam.where(course: courses)
      .where.not(status: :completed)
      .where(due_date: ..deadline_cutoff)
      .where.not(due_date: nil)
      .includes(:course).each do |e|
      @deadlines << { id: e.id, kind: "exam", title: e.title, due_date: e.due_date,
                      course: e.course, type_label: e.exam_type.upcase }
    end

    @deadlines.sort_by! { |d| d[:due_date] }

    # In-progress topics
    @in_progress_topics = Topic.where(course: courses, status: :started)
      .includes(:course).order(created_at: :asc)

    # Next topics: first NOT_STARTED per course
    @next_topics = courses.includes(:topics).filter_map do |c|
      c.topics.where(status: :not_started).ordered.first
    end
  end

  private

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
