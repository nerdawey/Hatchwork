class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  # Enums
  enum :role, { candidate: 0, employer: 1, admin: 2 }

  # Associations
  has_one :profile, dependent: :destroy
  has_many :resumes, foreign_key: 'candidate_id', dependent: :destroy
  has_many :job_applications, class_name: 'Application', foreign_key: 'candidate_id', dependent: :destroy
  has_many :posted_jobs, class_name: 'Job', foreign_key: 'employer_id', dependent: :destroy
  has_many :interview_bookings_as_candidate, class_name: 'InterviewBooking', foreign_key: 'candidate_id', dependent: :destroy
  has_many :interview_bookings_as_interviewer, class_name: 'InterviewBooking', foreign_key: 'interviewer_id', dependent: :destroy

  # Validations
  validates :email, presence: true, uniqueness: true
  validates :role, presence: true

  # Callbacks
  after_create :create_profile

  # Scopes
  scope :candidates, -> { where(role: :candidate) }
  scope :employers, -> { where(role: :employer) }
  scope :admins, -> { where(role: :admin) }

  # Methods
  def candidate?
    role == 'candidate'
  end

  def employer?
    role == 'employer'
  end

  def admin?
    role == 'admin'
  end

  def full_name
    profile&.full_name || email
  end

  private

  def create_profile
    build_profile.save unless profile.present?
  end
end
