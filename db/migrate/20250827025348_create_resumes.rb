class CreateResumes < ActiveRecord::Migration[8.0]
  def change
    create_table :resumes do |t|
      t.string :title
      t.text :summary
      t.text :skills
      t.text :experience
      t.text :education
      t.boolean :primary, default: false
      t.references :candidate, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
