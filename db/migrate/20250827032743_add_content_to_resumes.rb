class AddContentToResumes < ActiveRecord::Migration[8.0]
  def change
    add_column :resumes, :content, :text
    add_index :resumes, :content
  end
end
