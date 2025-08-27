class Dashboard::Candidate::ResumesController < ApplicationController
  before_action :authenticate_user!
  before_action :ensure_candidate_role
  before_action :set_resume, only: [:show, :edit, :update, :destroy]

  def index
    @resumes = current_user.resumes.recent
  end

  def show
  end

  def new
    @resume = current_user.resumes.build
  end

  def create
    @resume = current_user.resumes.build(resume_params)
    
    if @resume.save
      redirect_to dashboard_candidate_resume_path(@resume), notice: 'Resume was successfully created.'
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
  end

  def update
    if @resume.update(resume_params)
      redirect_to dashboard_candidate_resume_path(@resume), notice: 'Resume was successfully updated.'
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @resume.destroy
    redirect_to dashboard_candidate_resumes_path, notice: 'Resume was successfully deleted.'
  end

  private

  def ensure_candidate_role
    unless current_user.candidate?
      redirect_to dashboard_path, alert: 'Access denied. Only candidates can manage resumes.'
    end
  end

  def set_resume
    @resume = current_user.resumes.find(params[:id])
  end

  def resume_params
    params.require(:resume).permit(:title, :summary, :skills, :experience, :education, :document, :primary)
  end
end
