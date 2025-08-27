class Dashboard::Employer::ApplicationsController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_employer_role
  before_action :set_application, only: [:show, :update_status]

  def index
    @applications = current_user.posted_jobs.joins(:applications)
                               .includes(:applications, :candidate)
                               .order('applications.created_at DESC')
                               .page(params[:page]).per(20)
  end

  def show
    @job = @application.job
    @candidate = @application.candidate
    @resume = @candidate.resumes.primary.first
  end

  def update_status
    if @application.update(status: params[:status])
      # Send email notification to candidate about status change
      JobApplicationMailer.application_status_updated(@application).deliver_later
      
      redirect_to dashboard_employer_application_path(@application), 
                  notice: "Application status updated to #{@application.status.humanize}"
    else
      redirect_to dashboard_employer_application_path(@application), 
                  alert: 'Failed to update application status'
    end
  end

  private

  def ensure_employer_role
    unless current_user.employer?
      redirect_to dashboard_path, alert: 'Access denied. Only employers can view applications.'
    end
  end

  def set_application
    @application = Application.joins(:job).where(jobs: { employer: current_user }).find(params[:id])
  end
end
