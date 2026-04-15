class CreateTopics < ActiveRecord::Migration[8.1]
  def change
    create_table :topics do |t|
      t.references :course, null: false, foreign_key: true
      t.string :title, null: false
      t.string :chapter, null: false
      t.datetime :assigned_date
      t.integer :status, null: false, default: 0

      t.timestamps
    end

    add_index :topics, [:course_id, :chapter], unique: true
    add_index :topics, [:course_id, :status]
  end
end
