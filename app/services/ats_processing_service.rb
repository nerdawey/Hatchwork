class AtsProcessingService
  def initialize(application)
    @application = application
    @job = application.job
    @resume = application.resume || application.candidate.resumes.primary.first
  end

  def process
    return unless @resume

    extract_resume_text
    calculate_score
    generate_feedback
    update_application
  end

  private

  def extract_resume_text
    ResumeTextExtractorService.new(@resume).extract_and_store
  end

  def calculate_score
    @score = AtsScoringService.new(@resume, @job).calculate_score
  end

  def generate_feedback
    @feedback = AtsFeedbackService.new(@resume, @job, @score).generate_feedback
  end

  def update_application
    @application.update(
      match_score: @score,
      feedback: @feedback.to_json
    )
  end
end
