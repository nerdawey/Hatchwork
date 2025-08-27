class Application < ApplicationRecord
  belongs_to :candidate, class_name: 'User'
  belongs_to :job
  has_one :employer, through: :job

  # Enums
  enum :status, { 
    pending: 0, 
    under_review: 1, 
    shortlisted: 2, 
    interview_scheduled: 3, 
    interviewed: 4, 
    offered: 5, 
    rejected: 6, 
    withdrawn: 7 
  }

  # Validations
  validates :status, presence: true
  validates :cover_letter, length: { maximum: 2000 }
  validates :candidate_id, uniqueness: { scope: :job_id, message: "has already applied for this job" }

  # Scopes
  scope :recent, -> { order(created_at: :desc) }
  scope :by_status, ->(status) { where(status: status) }
  scope :active, -> { where.not(status: [:rejected, :withdrawn]) }

  # Callbacks
  after_create :notify_employer
  after_update :notify_status_change

  # Methods
  def can_withdraw?
    %w[pending under_review shortlisted].include?(status)
  end

  def can_schedule_interview?
    %w[shortlisted].include?(status)
  end

  def status_label
    status.humanize
  end

  def is_active?
    !%w[rejected withdrawn offered].include?(status)
  end

  private

  def notify_employer
    JobApplicationMailer.new_application_notification(self).deliver_later
  end

  def notify_status_change
    JobApplicationMailer.application_status_updated(self).deliver_later
  end
end
