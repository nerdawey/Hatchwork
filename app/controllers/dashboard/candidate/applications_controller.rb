class Dashboard::Candidate::ApplicationsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_candidate_role
  before_action :set_application, only: [:show]

  def index
    @applications = current_user.job_applications.includes(:job).recent.page(params[:page]).per(20)
  end

  def show
    @job = @application.job
    @resume = @application.resume || current_user.resumes.primary.first
  end

  private

  def ensure_candidate_role
    unless current_user.candidate?
      redirect_to dashboard_path, alert: 'Access denied. Only candidates can view applications.'
    end
  end

  def set_application
    @application = current_user.job_applications.find(params[:id])
  end
end
