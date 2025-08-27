class CreateApplications < ActiveRecord::Migration[8.0]
  def change
    create_table :applications do |t|
      t.string :status
      t.text :cover_letter
      t.references :candidate, null: false, foreign_key: { to_table: :users }
      t.references :job, null: false, foreign_key: true

      t.timestamps
    end
  end
end
