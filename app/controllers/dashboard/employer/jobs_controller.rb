class Dashboard::Employer::JobsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_employer_role
  before_action :set_job, only: [:show, :edit, :update, :destroy]

  def index
    @jobs = current_user.posted_jobs.recent
  end

  def show
    @applications = @job.applications.includes(:candidate).recent
  end

  def new
    @job = current_user.posted_jobs.build
  end

  def create
    @job = current_user.posted_jobs.build(job_params)
    @job.status = 'draft' # Default to draft status
    
    if @job.save
      redirect_to dashboard_employer_job_path(@job), notice: 'Job was successfully created. You can now publish it or continue editing.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @job.update(job_params)
      redirect_to dashboard_employer_job_path(@job), notice: 'Job was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @job.destroy
    redirect_to dashboard_employer_jobs_path, notice: 'Job was successfully deleted.'
  end

  private

  def ensure_employer_role
    unless current_user.employer?
      redirect_to dashboard_path, alert: 'Access denied. Only employers can manage jobs.'
    end
  end

  def set_job
    @job = current_user.posted_jobs.find(params[:id])
  end

  def job_params
    params.require(:job).permit(:title, :description, :company, :location, :salary_min, :salary_max, 
                               :job_type, :experience_level, :requirements, :benefits, :status)
  end
end
