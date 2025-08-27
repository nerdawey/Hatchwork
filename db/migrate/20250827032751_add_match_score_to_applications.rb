class AddMatchScoreToApplications < ActiveRecord::Migration[8.0]
  def change
    add_column :applications, :match_score, :decimal, precision: 5, scale: 2
    add_column :applications, :feedback, :text
    add_index :applications, :match_score
  end
end
