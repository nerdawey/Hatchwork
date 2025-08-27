class JobsController < ApplicationController
  before_action :set_job, only: [:show]

  def index
    @jobs = Job.active.recent
    
    # Apply filters
    @jobs = @jobs.by_location(params[:location]) if params[:location].present?
    @jobs = @jobs.by_job_type(params[:job_type]) if params[:job_type].present?
    @jobs = @jobs.by_experience(params[:experience_level]) if params[:experience_level].present?
    
    # Apply search
    if params[:search].present?
      @jobs = @jobs.search_by_content(params[:search])
    end
    
    # Pagination
    @jobs = @jobs.page(params[:page]).per(12)
    
    # For filter forms
    @job_types = Job.job_types.keys
    @experience_levels = Job.experience_levels.keys
  end

  def show
    @job = Job.find(params[:id])
    @application = Application.new
  end

  private

  def set_job
    @job = Job.find(params[:id])
  end
end
