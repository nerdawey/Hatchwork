class DocxParserService
  def initialize(resume)
    @resume = resume
    @document = resume.document
  end

  def extract_text
    return "" unless @document.attached?
    return "" unless @document.content_type == "application/vnd.openxmlformats-officedocument.wordprocessingml.document"

    require 'docx'
    
    io = StringIO.new(@document.download)
    doc = Docx::Document.open(io)
    
    text = doc.paragraphs.map(&:text).join("\n")
    text.gsub(/\s+/, ' ').strip
  rescue => e
    Rails.logger.error "DOCX parsing failed for resume #{@resume.id}: #{e.message}"
    ""
  end
end
