class ResumeTextExtractorService
  def initialize(resume)
    @resume = resume
  end

  def extract_and_store
    content = extract_text
    @resume.update(content: content) if content.present?
    content
  end

  private

  def extract_text
    return "" unless @resume.document.attached?

    case @resume.document.content_type
    when "application/pdf"
      PdfParserService.new(@resume).extract_text
    when "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      DocxParserService.new(@resume).extract_text
    else
      Rails.logger.warn "Unsupported document type for resume #{@resume.id}: #{@resume.document.content_type}"
      ""
    end
  end
end
