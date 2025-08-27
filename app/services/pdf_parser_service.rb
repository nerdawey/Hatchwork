class PdfParserService
  def initialize(resume)
    @resume = resume
    @document = resume.document
  end

  def extract_text
    return "" unless @document.attached?
    return "" unless @document.content_type == "application/pdf"

    require 'pdf-reader'
    
    io = StringIO.new(@document.download)
    reader = PDF::Reader.new(io)
    
    text = reader.pages.map(&:text).join("\n")
    text.gsub(/\s+/, ' ').strip
  rescue => e
    Rails.logger.error "PDF parsing failed for resume #{@resume.id}: #{e.message}"
    ""
  end
end
