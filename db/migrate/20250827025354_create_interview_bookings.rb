class CreateInterviewBookings < ActiveRecord::Migration[8.0]
  def change
    create_table :interview_bookings do |t|
      t.datetime :scheduled_at
      t.integer :duration
      t.string :interview_type
      t.string :status
      t.text :notes
      t.references :job_application, null: true, foreign_key: { to_table: :applications }
      t.references :candidate, null: false, foreign_key: { to_table: :users }
      t.references :interviewer, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
