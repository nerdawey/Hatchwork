class AtsFeedbackService
  def initialize(resume, job, score)
    @resume = resume
    @job = job
    @score = score
    @job_keywords = JobKeywordExtractorService.new(@job).extract_keywords
    @resume_keywords = extract_resume_keywords
  end

  def generate_feedback
    {
      missing_keywords: find_missing_keywords,
      suggestions: generate_suggestions,
      score_breakdown: generate_score_breakdown
    }
  end

  private

  def extract_resume_keywords
    return [] if @resume.content.blank?

    @resume.content.downcase
        .gsub(/[^\w\s]/, ' ')
        .split(/\s+/)
        .reject { |word| word.length < 3 }
        .uniq
  end

  def find_missing_keywords
    return [] if @resume_keywords.empty?

    missing = @job_keywords - @resume_keywords
    missing.first(10)
  end

  def generate_suggestions
    suggestions = []

    if @score < 30
      suggestions << "Consider adding more relevant keywords from the job description"
      suggestions << "Highlight your skills that match the job requirements"
      suggestions << "Include industry-specific terminology"
    elsif @score < 60
      suggestions << "Add missing key skills and technologies"
      suggestions << "Use more specific job-related keywords"
      suggestions << "Ensure your experience descriptions match job requirements"
    elsif @score < 80
      suggestions << "Fine-tune keyword usage for better matching"
      suggestions << "Add any missing technical skills"
      suggestions << "Optimize your summary and experience sections"
    else
      suggestions << "Excellent keyword match! Your resume is well-optimized"
      suggestions << "Consider adding any missing specialized skills"
    end

    suggestions
  end

  def generate_score_breakdown
    {
      keyword_overlap: calculate_keyword_overlap_percentage,
      title_match: calculate_title_match_percentage,
      skill_match: calculate_skill_match_percentage,
      overall_score: @score
    }
  end

  def calculate_keyword_overlap_percentage
    return 0 if @job_keywords.empty?

    matches = @job_keywords & @resume_keywords
    (matches.length.to_f / @job_keywords.length * 100).round(1)
  end

  def calculate_title_match_percentage
    job_title_words = @job.title.downcase.split(/\s+/)
    return 0 if job_title_words.empty?

    resume_title_matches = job_title_words & @resume_keywords
    (resume_title_matches.length.to_f / job_title_words.length * 100).round(1)
  end

  def calculate_skill_match_percentage
    job_skills = JobKeywordExtractorService.new(@job).extract_skills
    return 0 if job_skills.empty?

    skill_matches = job_skills & @resume_keywords
    (skill_matches.length.to_f / job_skills.length * 100).round(1)
  end
end
