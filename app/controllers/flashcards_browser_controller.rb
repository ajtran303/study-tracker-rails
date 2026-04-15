class FlashcardsBrowserController < ApplicationController
  def show
    @tab = params[:tab] || "review"
    @courses = current_user.courses.active.ordered.includes(:topics)

    if @tab == "review"
      load_review_cards
    else
      load_browse_cards
    end
  end

  def submit_review
    flashcard = Flashcard.joins(topic: :course).where(courses: { user_id: current_user.id }).find(params[:id])
    quality = params[:quality].to_i

    result = SrsService.compute(
      quality: quality,
      current_interval: flashcard.review_interval,
      current_ease_factor: flashcard.ease_factor,
      current_repetitions: flashcard.repetitions
    )

    flashcard.update!(
      review_interval: result.next_interval,
      ease_factor: result.next_ease_factor,
      repetitions: result.next_repetitions,
      next_review_at: result.next_review_at,
      last_reviewed_at: Time.current
    )

    # Advance to next card in the shuffled queue
    next_index = (params[:index].to_i || 0) + 1
    redirect_to flashcards_browser_path(tab: "review", index: next_index)
  end

  private

  def load_review_cards
    cards = Flashcard
      .joins(topic: { exam_topics: :exam })
      .where(exams: { status: :upcoming })
      .where(topics: { course_id: current_user.courses.select(:id) })
      .where("flashcards.next_review_at IS NULL OR flashcards.next_review_at <= ?", Time.current)
      .distinct
      .includes(topic: :course)
      .to_a

    # Shuffle with a session-stable seed so prev/next navigation works
    @review_seed = (params[:seed] || session[:review_seed] || Time.current.to_i).to_i
    session[:review_seed] = @review_seed
    @flashcards = cards.shuffle(random: Random.new(@review_seed))

    @current_index = params[:index].to_i
    @current_card = @flashcards[@current_index]
    @total_review = @flashcards.length
  end

  def load_browse_cards
    @selected_course = current_user.courses.find_by(id: params[:course_id]) if params[:course_id].present?
    @available_topics = @selected_course ? @selected_course.topics.where(id: Flashcard.select(:topic_id)).ordered : []
    @selected_topic_ids = Array(params[:topic_ids]).map(&:to_i).reject(&:zero?)

    if @selected_topic_ids.any?
      @flashcards = Flashcard.joins(:topic)
        .where(topics: { id: @selected_topic_ids, course_id: current_user.courses.select(:id) })
        .includes(topic: :course)
        .order(created_at: :asc)
        .to_a
    elsif @selected_course
      @flashcards = Flashcard.joins(:topic)
        .where(topics: { course_id: @selected_course.id })
        .includes(topic: :course)
        .order(created_at: :asc)
        .to_a
    else
      @flashcards = []
    end

    # Shuffle with a persistent seed so prev/next navigation is stable
    if params[:shuffle].present? && @flashcards.any?
      @shuffle_seed = params[:shuffle].to_i
      @flashcards = @flashcards.shuffle(random: Random.new(@shuffle_seed))
    end

    @current_index = params[:index].to_i
    @current_card = @flashcards[@current_index]
    @total_cards = @flashcards.length
  end
end
