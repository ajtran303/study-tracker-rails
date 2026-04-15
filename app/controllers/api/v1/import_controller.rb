module Api
  module V1
    class ImportController < BaseController
      # POST /api/v1/import
      def create
        data = import_params

        # Validate required fields
        return render_validation_error("code is required") unless data[:code].present?
        return render_validation_error("title is required") unless data[:title].present?

        topics_data = data[:topics] || []
        assignments_data = data[:assignments] || []
        exams_data = data[:exams] || []

        # Validate unique chapters
        chapters = topics_data.map { |t| t[:chapter] }
        dupes = chapters.select { |c| chapters.count(c) > 1 }.uniq
        if dupes.any?
          return render_validation_error("Duplicate chapter numbers: #{dupes.join(', ')}")
        end

        # Validate exam topicChapters reference existing chapters
        exams_data.each do |exam_data|
          (exam_data[:topic_chapters] || []).each do |ch|
            unless chapters.include?(ch)
              return render_validation_error("Exam \"#{exam_data[:title]}\" references chapter #{ch} which is not in topics")
            end
          end
        end

        ActiveRecord::Base.transaction do
          course = current_user.courses.create!(
            code: data[:code],
            title: data[:title],
            instructor: data[:instructor],
            term: data[:term]
          )

          # Create topics
          chapter_to_topic = {}
          topics_data.each do |td|
            topic = course.topics.create!(
              title: td[:title],
              chapter: td[:chapter],
              assigned_date: td[:assigned_date].present? ? TimezoneService.to_noon_utc(Date.parse(td[:assigned_date])) : nil
            )
            chapter_to_topic[td[:chapter]] = topic
          end

          # Create assignments
          assignments_data.each do |ad|
            type = ad[:type]&.downcase
            course.assignments.create!(
              title: ad[:title],
              assignment_type: type.present? ? type : "homework",
              due_date: ad[:due_date].present? ? TimezoneService.to_noon_utc(Date.parse(ad[:due_date])) : nil
            )
          end

          # Create exams with topic links
          exams_data.each do |ed|
            type = ed[:type]&.downcase
            exam = course.exams.create!(
              title: ed[:title],
              exam_type: type.present? ? type : "quiz",
              due_date: ed[:due_date].present? ? TimezoneService.to_noon_utc(Date.parse(ed[:due_date])) : nil
            )

            (ed[:topic_chapters] || []).each do |ch|
              topic = chapter_to_topic[ch]
              ExamTopic.create!(exam: exam, topic: topic) if topic
            end
          end

          render_created({
            id: course.id,
            code: course.code,
            title: course.title,
            topic_count: course.topics.count,
            assignment_count: course.assignments.count,
            exam_count: course.exams.count
          })
        end
      rescue ActiveRecord::RecordInvalid => e
        render_validation_error(e.message)
      end

      private

      def import_params
        params.permit(
          :code, :title, :instructor, :term,
          topics: [:title, :chapter, :assigned_date],
          assignments: [:title, :type, :due_date],
          exams: [:title, :type, :due_date, topic_chapters: []]
        )
      end
    end
  end
end
