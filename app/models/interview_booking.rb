class InterviewBooking < ApplicationRecord
  belongs_to :candidate, class_name: 'User'
  belongs_to :interviewer, class_name: 'User'
  belongs_to :job_application, class_name: 'Application', optional: true

  # Enums
  enum :interview_type, { 
    phone: 0, 
    video: 1, 
    in_person: 2, 
    technical: 3, 
    behavioral: 4, 
    mock: 5 
  }
  enum :status, { 
    scheduled: 0, 
    confirmed: 1, 
    in_progress: 2, 
    completed: 3, 
    cancelled: 4, 
    no_show: 5 
  }

  # Validations
  validates :scheduled_at, presence: true
  validates :duration, presence: true, numericality: { greater_than: 0, less_than_or_equal_to: 480 } # Max 8 hours
  validates :interview_type, presence: true
  validates :status, presence: true
  validate :scheduled_at_in_future, on: :create
  validate :interviewer_is_employer_or_admin

  # Scopes
  scope :upcoming, -> { where('scheduled_at > ?', Time.current).where.not(status: [:cancelled, :completed]) }
  scope :past, -> { where('scheduled_at < ?', Time.current) }
  scope :today, -> { where(scheduled_at: Time.current.beginning_of_day..Time.current.end_of_day) }
  scope :by_interviewer, ->(user) { where(interviewer: user) }
  scope :by_candidate, ->(user) { where(candidate: user) }

  # Callbacks
  before_create :generate_meeting_link
  after_create :send_confirmation_emails
  after_update :send_update_notifications

  # Methods
  def meeting_link
    # TODO: Generate actual meeting links for Zoom/Jitsi
    "https://meet.jit.si/hatchwork-#{id}"
  end

  def is_upcoming?
    scheduled_at > Time.current && !%w[cancelled completed].include?(status)
  end

  def can_cancel?
    %w[scheduled confirmed].include?(status) && scheduled_at > 1.hour.from_now
  end

  def can_reschedule?
    %w[scheduled confirmed].include?(status) && scheduled_at > 2.hours.from_now
  end

  def formatted_duration
    "#{duration} minutes"
  end

  def interview_date
    scheduled_at.strftime("%B %d, %Y")
  end

  def interview_time
    scheduled_at.strftime("%I:%M %p")
  end

  private

  def scheduled_at_in_future
    if scheduled_at && scheduled_at <= Time.current
      errors.add(:scheduled_at, "must be in the future")
    end
  end

  def interviewer_is_employer_or_admin
    unless interviewer.employer? || interviewer.admin?
      errors.add(:interviewer, "must be an employer or admin")
    end
  end

  def generate_meeting_link
    # TODO: Implement actual meeting link generation
    # This could integrate with Zoom API or Jitsi
  end

  def send_confirmation_emails
    # TODO: Implement email notifications
    # InterviewMailer.confirmation(self).deliver_later
  end

  def send_update_notifications
    # TODO: Implement email notifications for updates
    # InterviewMailer.update_notification(self).deliver_later
  end
end
