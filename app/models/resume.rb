class Resume < ApplicationRecord
  belongs_to :candidate, class_name: 'User', foreign_key: 'candidate_id'
  has_one_attached :document
  has_many :job_applications, dependent: :nullify

  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :summary, presence: true, length: { minimum: 50, maximum: 1000 }
  validates :skills, presence: true
  validates :experience, presence: true
  validates :education, presence: true
  validates :document, presence: false

  scope :recent, -> { order(updated_at: :desc) }
  scope :primary, -> { where(primary: true) }
  scope :with_content, -> { where.not(content: [nil, '']) }

  before_save :ensure_primary_resume
  after_create :parse_document_content
  after_update :parse_document_content, if: :saved_change_to_document_id?

  def primary?
    primary == true
  end

  def document_filename
    document.filename.to_s if document.attached?
  end

  def document_size
    document.byte_size if document.attached?
  end

  def formatted_skills
    skills.split(',').map(&:strip).join(', ')
  end

  def ats_score(job)
    AtsScoringService.new(self, job).calculate_score
  end

  def ats_feedback(job)
    score = ats_score(job)
    AtsFeedbackService.new(self, job, score).generate_feedback
  end

  def has_parsed_content?
    content.present?
  end

  def content_preview(length = 200)
    return "" unless content.present?
    content.truncate(length, separator: ' ')
  end

  private

  def ensure_primary_resume
    if primary? && candidate.resumes.where.not(id: id).exists?
      candidate.resumes.where.not(id: id).update_all(primary: false)
    end
  end

  def parse_document_content
    ResumeTextExtractorService.new(self).extract_and_store
  end
end
