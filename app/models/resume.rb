class Resume < ApplicationRecord
  belongs_to :candidate, class_name: 'User', foreign_key: 'candidate_id'
  has_one_attached :document
  has_many :job_applications, dependent: :nullify

  # Validations
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :summary, presence: true, length: { minimum: 50, maximum: 1000 }
  validates :skills, presence: true
  validates :experience, presence: true
  validates :education, presence: true
  validates :document, presence: false

  # Scopes
  scope :recent, -> { order(updated_at: :desc) }
  scope :primary, -> { where(primary: true) }

  # Callbacks
  before_save :ensure_primary_resume
  after_create :parse_document_content

  # Methods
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
    # TODO: Implement ATS scoring algorithm
    # This will analyze resume content against job requirements
    calculate_ats_score(job)
  end

  private

  def ensure_primary_resume
    if primary? && candidate.resumes.where.not(id: id).exists?
      candidate.resumes.where.not(id: id).update_all(primary: false)
    end
  end

  def parse_document_content
    # TODO: Implement document parsing in background job
    # ResumeParserJob.perform_later(self)
  end

  def calculate_ats_score(job)
    # Placeholder for ATS scoring logic
    score = 0
    
    # Check for keyword matches
    job_keywords = extract_keywords(job.description + job.requirements)
    resume_keywords = extract_keywords(summary + skills + experience)
    
    matches = job_keywords & resume_keywords
    score = (matches.length.to_f / job_keywords.length * 100).round(2)
    
    [score, 100].min
  end

  def extract_keywords(text)
    # Simple keyword extraction - can be enhanced with NLP
    text.downcase
        .gsub(/[^\w\s]/, '')
        .split(/\s+/)
        .reject { |word| word.length < 3 }
        .uniq
  end
end
