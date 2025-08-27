class ApplicationsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_job, only: [:new, :create]
  before_action :ensure_candidate_role, only: [:new, :create]

  def new
    @application = Application.new
    @resumes = current_user.resumes
  end

  def create
    @application = current_user.job_applications.build(application_params)
    @application.job = @job
    @application.status = 'pending'

    if @application.save
      # Send confirmation email to candidate
      JobApplicationMailer.application_received(@application).deliver_later
      redirect_to @job, notice: 'Your application has been submitted successfully!'
    else
      @resumes = current_user.resumes
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_job
    @job = Job.find(params[:job_id])
  end

  def ensure_candidate_role
    unless current_user.candidate?
      redirect_to root_path, alert: 'Only candidates can apply for jobs.'
    end
  end

  def application_params
    params.require(:application).permit(:cover_letter, :resume_id)
  end
end
