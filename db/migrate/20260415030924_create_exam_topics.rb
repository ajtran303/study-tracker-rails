class CreateExamTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :exam_topics do |t|
      t.references :exam, null: false, foreign_key: true
      t.references :topic, null: false, foreign_key: true

      t.timestamps
    end

    add_index :exam_topics, [:exam_id, :topic_id], unique: true
  end
end
