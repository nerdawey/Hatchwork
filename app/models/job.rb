class Job < ApplicationRecord
  belongs_to :employer, class_name: 'User'
  has_many :applications, dependent: :destroy
  has_many :candidates, through: :applications, source: :candidate

  # Enums
  enum :job_type, { full_time: 0, part_time: 1, contract: 2, internship: 3, freelance: 4 }
  enum :experience_level, { entry: 0, junior: 1, mid: 2, senior: 3, lead: 4, executive: 5 }
  enum :status, { draft: 0, active: 1, paused: 2, closed: 3, expired: 4 }

  # Validations
  validates :title, presence: true, length: { minimum: 5, maximum: 100 }
  validates :description, presence: true, length: { minimum: 50, maximum: 5000 }
  validates :company, presence: true
  validates :location, presence: true
  validates :job_type, presence: true
  validates :experience_level, presence: true
  validates :status, presence: true
  validates :salary_min, numericality: { greater_than: 0 }, allow_nil: true
  validates :salary_max, numericality: { greater_than: 0 }, allow_nil: true
  validate :salary_range_validity

  # Scopes
  scope :active, -> { where(status: :active) }
  scope :recent, -> { order(created_at: :desc) }
  scope :by_location, ->(location) { where('location ILIKE ?', "%#{location}%") }
  scope :by_job_type, ->(type) { where(job_type: type) }
  scope :by_experience, ->(level) { where(experience_level: level) }

  # Search
  include PgSearch::Model
  pg_search_scope :search_by_content,
                  against: [:title, :description, :company, :location, :requirements],
                  using: {
                    tsearch: { prefix: true }
                  }

  # Methods
  def salary_range
    if salary_min && salary_max
      "#{salary_min} - #{salary_max}"
    elsif salary_min
      "From #{salary_min}"
    elsif salary_max
      "Up to #{salary_max}"
    else
      "Not specified"
    end
  end

  def is_active?
    status == 'active'
  end

  def can_apply?
    is_active? && !expired?
  end

  private

  def salary_range_validity
    if salary_min && salary_max && salary_min > salary_max
      errors.add(:salary_max, "must be greater than minimum salary")
    end
  end
end
