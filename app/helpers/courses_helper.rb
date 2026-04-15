module CoursesHelper
  def topic_status_class(topic)
    case topic.status
    when "not_started" then "bg-gray-100 text-gray-700"
    when "started" then "bg-blue-100 text-blue-700"
    when "done" then "bg-green-100 text-green-700"
    end
  end

  def next_topic_status(topic)
    case topic.status
    when "not_started" then "started"
    when "started" then "done"
    when "done" then "not_started"
    end
  end

  def assignment_type_class(assignment)
    case assignment.assignment_type
    when "lab" then "bg-purple-100 text-purple-700"
    when "project" then "bg-blue-100 text-blue-700"
    when "discussion" then "bg-yellow-100 text-yellow-700"
    when "homework" then "bg-gray-100 text-gray-700"
    end
  end

  def exam_type_class(exam)
    case exam.exam_type
    when "quiz" then "bg-blue-100 text-blue-700"
    when "midterm" then "bg-orange-100 text-orange-700"
    when "final" then "bg-red-100 text-red-700"
    end
  end

  def days_left_class(due_date)
    days = (due_date.to_date - Date.current).to_i
    if days < 0
      "text-red-600 font-medium"
    elsif days <= 3
      "text-yellow-600 font-medium"
    else
      "text-gray-500"
    end
  end

  def format_due_date(due_date)
    days = (due_date.to_date - Date.current).to_i
    if days < 0
      "#{days.abs}d overdue"
    elsif days == 0
      "Today"
    elsif days == 1
      "Tomorrow"
    else
      "#{days}d left"
    end
  end
end
