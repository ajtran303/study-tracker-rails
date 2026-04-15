class CreateCourses < ActiveRecord::Migration[8.1]
  def change
    create_table :courses do |t|
      t.references :user, null: false, foreign_key: true
      t.string :code, null: false
      t.string :title, null: false
      t.string :instructor
      t.string :term
      t.string :color, default: "#6366f1"
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :courses, [:user_id, :status]
  end
end
