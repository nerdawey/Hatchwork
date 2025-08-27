class CreateJobs < ActiveRecord::Migration[8.0]
  def change
    create_table :jobs do |t|
      t.string :title
      t.text :description
      t.string :company
      t.string :location
      t.integer :salary_min
      t.integer :salary_max
      t.string :job_type
      t.string :experience_level
      t.text :requirements
      t.text :benefits
      t.string :status
      t.references :employer, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
