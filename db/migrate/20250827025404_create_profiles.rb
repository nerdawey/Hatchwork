class CreateProfiles < ActiveRecord::Migration[8.0]
  def change
    create_table :profiles do |t|
      t.string :first_name
      t.string :last_name
      t.string :phone
      t.text :address
      t.text :bio
      t.string :linkedin_url
      t.string :github_url
      t.string :website_url
      t.references :user, null: false, foreign_key: { to_table: :users }

      t.timestamps
    end
  end
end
