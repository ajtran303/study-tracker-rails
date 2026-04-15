class CreateExams < ActiveRecord::Migration[8.1]
  def change
    create_table :exams do |t|
      t.references :course, null: false, foreign_key: true
      t.string :title, null: false
      t.integer :exam_type, null: false, default: 0
      t.datetime :due_date
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
