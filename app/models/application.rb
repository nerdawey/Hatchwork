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
  scope :by_score, -> { order(match_score: :desc) }
  scope :high_scoring, -> { where('match_score >= ?', 70) }
  scope :medium_scoring, -> { where('match_score >= ? AND match_score < ?', 50, 70) }
  scope :low_scoring, -> { where('match_score < ?', 50) }

  # Callbacks
  after_create :notify_employer
  after_create :process_ats_scoring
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

  def ats_score
    match_score || 0
  end

  def ats_feedback
    return {} unless feedback.present?
    
    begin
      JSON.parse(feedback)
    rescue JSON::ParserError
      {}
    end
  end

  def score_category
    case ats_score
    when 80..100 then 'excellent'
    when 60..79 then 'good'
    when 40..59 then 'fair'
    when 20..39 then 'poor'
    else 'very_poor'
    end
  end

  def score_label
    case score_category
    when 'excellent' then 'Excellent Match'
    when 'good' then 'Good Match'
    when 'fair' then 'Fair Match'
    when 'poor' then 'Poor Match'
    when 'very_poor' then 'Very Poor Match'
    else 'No Score'
    end
  end

  def score_color
    case score_category
    when 'excellent' then 'text-green-600 bg-green-100'
    when 'good' then 'text-blue-600 bg-blue-100'
    when 'fair' then 'text-yellow-600 bg-yellow-100'
    when 'poor' then 'text-orange-600 bg-orange-100'
    when 'very_poor' then 'text-red-600 bg-red-100'
    else 'text-gray-600 bg-gray-100'
    end
  end

  private

  def notify_employer
    JobApplicationMailer.new_application_notification(self).deliver_later
  end

  def notify_status_change
    JobApplicationMailer.application_status_updated(self).deliver_later
  end

  def process_ats_scoring
    AtsProcessingService.new(self).process
  end
end
