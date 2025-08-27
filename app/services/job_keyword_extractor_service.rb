class JobKeywordExtractorService
  STOPWORDS = %w[
    a an and are as at be by for from has he in is it its of on that the to was will with
    the a an and are as at be by for from has he in is it its of on that to was will with
    have had has having do does did doing will would could should may might must can
    this that these those i you he she it we they me him her us them
    am is are was were been being
    i me my myself we our ours ourselves you your yours yourself yourselves
    he him his himself she her hers herself it its itself they them their theirs themselves
    what which who whom this that these those am is are was were been being have has had having do does did doing will would should could may might must can shall
  ].freeze

  def initialize(job)
    @job = job
  end

  def extract_keywords
    text = extract_text
    normalize_keywords(text)
  end

  def extract_skills
    skills_text = [@job.requirements, @job.description].compact.join(" ")
    extract_keywords_from_text(skills_text)
  end

  private

  def extract_text
    [
      @job.title,
      @job.description,
      @job.requirements,
      @job.company,
      @job.location
    ].compact.join(" ")
  end

  def normalize_keywords(text)
    extract_keywords_from_text(text)
  end

  def extract_keywords_from_text(text)
    return [] if text.blank?

    text.downcase
        .gsub(/[^\w\s]/, ' ')
        .split(/\s+/)
        .reject { |word| word.length < 3 }
        .reject { |word| STOPWORDS.include?(word) }
        .uniq
        .sort
  end
end
