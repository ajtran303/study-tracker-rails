class CreateFlashcards < ActiveRecord::Migration[8.1]
  def change
    create_table :flashcards do |t|
      t.references :topic, null: false, foreign_key: true
      t.text :front, null: false
      t.text :back, null: false
      t.datetime :next_review_at
      t.float :review_interval, null: false, default: 0.0
      t.float :ease_factor, null: false, default: 2.5
      t.datetime :last_reviewed_at
      t.integer :repetitions, null: false, default: 0

      t.timestamps
    end

    add_index :flashcards, :next_review_at
  end
end
