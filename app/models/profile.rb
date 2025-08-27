class Profile < ApplicationRecord
  belongs_to :user

  # Validations
  validates :first_name, presence: true
  validates :last_name, presence: true
  validates :phone, presence: true, format: { with: /\A\+?[\d\s\-\(\)]+\z/, message: "must be a valid phone number" }
  validates :linkedin_url, format: { with: URI::regexp, message: "must be a valid URL" }, allow_blank: true
  validates :github_url, format: { with: URI::regexp, message: "must be a valid URL" }, allow_blank: true
  validates :website_url, format: { with: URI::regexp, message: "must be a valid URL" }, allow_blank: true

  # Methods
  def full_name
    "#{first_name} #{last_name}".strip
  end

  def display_name
    full_name.presence || user.email
  end
end
