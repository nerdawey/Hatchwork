class AtsScoringService
  def initialize(resume, job)
    @resume = resume
    @job = job
    @job_keywords = JobKeywordExtractorService.new(@job).extract_keywords
    @resume_keywords = extract_resume_keywords
  end

  def calculate_score
    return 0 if @job_keywords.empty? || @resume_keywords.empty?

    base_score = calculate_keyword_overlap_score
    title_bonus = calculate_title_match_bonus
    skill_bonus = calculate_skill_match_bonus
    frequency_bonus = calculate_frequency_bonus

    final_score = base_score + title_bonus + skill_bonus + frequency_bonus
    [final_score, 100].min.round(2)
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

  def calculate_keyword_overlap_score
    matches = @job_keywords & @resume_keywords
    return 0 if matches.empty?

    (matches.length.to_f / @job_keywords.length * 60).round(2)
  end

  def calculate_title_match_bonus
    job_title_words = @job.title.downcase.split(/\s+/)
    resume_title_matches = job_title_words & @resume_keywords
    
    return 0 if resume_title_matches.empty?
    
    (resume_title_matches.length.to_f / job_title_words.length * 20).round(2)
  end

  def calculate_skill_match_bonus
    job_skills = JobKeywordExtractorService.new(@job).extract_skills
    skill_matches = job_skills & @resume_keywords
    
    return 0 if skill_matches.empty?
    
    (skill_matches.length.to_f / job_skills.length * 15).round(2)
  end

  def calculate_frequency_bonus
    return 0 if @resume.content.blank?

    content_words = @resume.content.downcase.split(/\s+/)
    keyword_frequency = @job_keywords.sum { |keyword| content_words.count(keyword) }
    
    return 0 if keyword_frequency == 0
    
    bonus = [keyword_frequency * 0.5, 5].min
    bonus.round(2)
  end
end
