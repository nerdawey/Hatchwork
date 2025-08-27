class AddMatchScoreToApplications < ActiveRecord::Migration[8.0]
  def change
    add_column :applications, :match_score, :decimal
    add_column :applications, :feedback, :text
  end
end
