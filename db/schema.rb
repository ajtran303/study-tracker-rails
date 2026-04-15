# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_04_15_030926) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "assignments", force: :cascade do |t|
    t.integer "assignment_type", default: 3, null: false
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "due_date"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_assignments_on_course_id"
  end

  create_table "courses", force: :cascade do |t|
    t.string "code", null: false
    t.string "color", default: "#6366f1"
    t.datetime "created_at", null: false
    t.string "instructor"
    t.integer "status", default: 0, null: false
    t.string "term"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id", "status"], name: "index_courses_on_user_id_and_status"
    t.index ["user_id"], name: "index_courses_on_user_id"
  end

  create_table "exam_topics", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "exam_id", null: false
    t.bigint "topic_id", null: false
    t.datetime "updated_at", null: false
    t.index ["exam_id", "topic_id"], name: "index_exam_topics_on_exam_id_and_topic_id", unique: true
    t.index ["exam_id"], name: "index_exam_topics_on_exam_id"
    t.index ["topic_id"], name: "index_exam_topics_on_topic_id"
  end

  create_table "exams", force: :cascade do |t|
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.datetime "due_date"
    t.integer "exam_type", default: 0, null: false
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id"], name: "index_exams_on_course_id"
  end

  create_table "flashcards", force: :cascade do |t|
    t.text "back", null: false
    t.datetime "created_at", null: false
    t.float "ease_factor", default: 2.5, null: false
    t.text "front", null: false
    t.datetime "last_reviewed_at"
    t.datetime "next_review_at"
    t.integer "repetitions", default: 0, null: false
    t.float "review_interval", default: 0.0, null: false
    t.bigint "topic_id", null: false
    t.datetime "updated_at", null: false
    t.index ["next_review_at"], name: "index_flashcards_on_next_review_at"
    t.index ["topic_id"], name: "index_flashcards_on_topic_id"
  end

  create_table "study_sessions", force: :cascade do |t|
    t.bigint "course_id"
    t.datetime "created_at", null: false
    t.integer "duration_minutes"
    t.datetime "ended_at"
    t.text "notes"
    t.datetime "started_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["course_id"], name: "index_study_sessions_on_course_id"
    t.index ["user_id", "started_at"], name: "index_study_sessions_on_user_id_and_started_at"
    t.index ["user_id"], name: "index_study_sessions_on_user_id"
  end

  create_table "topics", force: :cascade do |t|
    t.datetime "assigned_date"
    t.string "chapter", null: false
    t.bigint "course_id", null: false
    t.datetime "created_at", null: false
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["course_id", "chapter"], name: "index_topics_on_course_id_and_chapter", unique: true
    t.index ["course_id", "status"], name: "index_topics_on_course_id_and_status"
    t.index ["course_id"], name: "index_topics_on_course_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "name", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
  end

  add_foreign_key "assignments", "courses"
  add_foreign_key "courses", "users"
  add_foreign_key "exam_topics", "exams"
  add_foreign_key "exam_topics", "topics"
  add_foreign_key "exams", "courses"
  add_foreign_key "flashcards", "topics"
  add_foreign_key "study_sessions", "courses"
  add_foreign_key "study_sessions", "users"
  add_foreign_key "topics", "courses"
end
