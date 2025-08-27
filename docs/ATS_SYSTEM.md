# ATS Resume Scoring System

## Overview

The ATS (Applicant Tracking System) Resume Scoring System is a comprehensive solution that automatically analyzes resumes against job requirements to provide intelligent scoring and actionable feedback.

## Architecture

### Service Objects

The system follows the **Service Object** pattern to maintain clean, modular, and testable code:

- **`PdfParserService`**: Extracts text from PDF documents
- **`DocxParserService`**: Extracts text from DOCX documents  
- **`ResumeTextExtractorService`**: Coordinates document parsing and storage
- **`JobKeywordExtractorService`**: Extracts and normalizes keywords from job postings
- **`AtsScoringService`**: Calculates ATS scores using multiple algorithms
- **`AtsFeedbackService`**: Generates actionable feedback and score breakdowns
- **`AtsProcessingService`**: Orchestrates the entire ATS workflow

### Models

- **`Resume`**: Enhanced with `content` field for parsed text and ATS methods
- **`Application`**: Enhanced with `match_score` and `feedback` fields
- **`Job`**: Provides keyword extraction capabilities

## Features

### 1. Resume Text Extraction

- **PDF Support**: Uses `pdf-reader` gem for PDF parsing
- **DOCX Support**: Uses `docx` gem for Word document parsing
- **Automatic Processing**: Triggers on document upload/update
- **Error Handling**: Graceful fallbacks for parsing failures

### 2. Keyword Extraction

- **Multi-Source**: Extracts from title, description, requirements, company, location
- **Normalization**: Removes stopwords, downcases, and filters short words
- **Skill Focus**: Specialized extraction for technical skills and requirements

### 3. Scoring Algorithm

The scoring system uses a weighted approach:

- **Keyword Overlap (60%)**: Percentage of job keywords found in resume
- **Title Match (20%)**: Bonus for job title keywords in resume
- **Skill Match (15%)**: Bonus for required skills in resume
- **Frequency Bonus (5%)**: Bonus for keyword repetition (capped at 5 points)

### 4. Feedback Generation

- **Missing Keywords**: Lists important keywords not found in resume
- **Actionable Suggestions**: Context-aware improvement recommendations
- **Score Breakdown**: Detailed scoring analysis by category
- **Performance-Based**: Different suggestions based on score ranges

### 5. Integration

- **Automatic Processing**: Triggers when applications are created
- **Real-time Updates**: Scores and feedback available immediately
- **Dashboard Integration**: Displays in both candidate and employer views

## Usage

### For Candidates

```ruby
# Get ATS score for a specific job
resume = current_user.resumes.primary.first
score = resume.ats_score(job)

# Get detailed feedback
feedback = resume.ats_feedback(job)
```

### For Employers

```ruby
# Applications are automatically scored
applications = job.applications.by_score

# High-scoring candidates
top_candidates = job.applications.high_scoring
```

### For Developers

```ruby
# Manual ATS processing
AtsProcessingService.new(application).process

# Extract job keywords
keywords = JobKeywordExtractorService.new(job).extract_keywords

# Calculate score manually
score = AtsScoringService.new(resume, job).calculate_score
```

## Database Schema

### New Fields

```sql
-- Resumes table
ALTER TABLE resumes ADD COLUMN content TEXT;
CREATE INDEX index_resumes_on_content ON resumes(content);

-- Applications table  
ALTER TABLE applications ADD COLUMN match_score DECIMAL(5,2);
ALTER TABLE applications ADD COLUMN feedback TEXT;
CREATE INDEX index_applications_on_match_score ON applications(match_score);
```

## Configuration

### Gems Required

```ruby
gem 'pdf-reader'      # PDF parsing
gem 'docx'            # DOCX parsing
gem 'pg_search'       # Full-text search (already included)
```

### File Types Supported

- **PDF**: `application/pdf`
- **DOCX**: `application/vnd.openxmlformats-officedocument.wordprocessingml.document`

## Performance Considerations

- **Indexing**: Content and score fields are indexed for fast queries
- **Background Processing**: Document parsing happens asynchronously
- **Caching**: Scores are stored and don't need recalculation
- **Batch Processing**: Multiple applications can be processed efficiently

## Extensibility

### Adding New Document Types

1. Create a new parser service (e.g., `TxtParserService`)
2. Add the content type to `ResumeTextExtractorService`
3. Update the `extract_text` method

### Customizing Scoring Algorithm

1. Modify `AtsScoringService` scoring methods
2. Adjust weights in the `calculate_score` method
3. Add new scoring factors as needed

### Enhancing Feedback

1. Extend `AtsFeedbackService` with new suggestion types
2. Add industry-specific recommendations
3. Integrate with external NLP services

## Testing

```bash
# Run ATS service tests
rails test test/services/

# Run specific service test
rails test test/services/ats_scoring_service_test.rb
```

## Monitoring

- **Logs**: All parsing errors are logged with context
- **Metrics**: Track parsing success rates and scoring distributions
- **Alerts**: Monitor for parsing failures or scoring anomalies

## Future Enhancements

- **AI-Powered Analysis**: Integrate with OpenAI/GPT for advanced insights
- **Industry-Specific Scoring**: Custom algorithms for different job categories
- **Resume Optimization**: AI-powered resume improvement suggestions
- **Skill Gap Analysis**: Identify missing skills for career development
- **Market Analysis**: Compare scores across similar job postings

## Troubleshooting

### Common Issues

1. **PDF Parsing Fails**: Check if `pdf-reader` gem is installed
2. **DOCX Parsing Fails**: Check if `docx` gem is installed
3. **Low Scores**: Verify resume content is properly extracted
4. **Missing Feedback**: Check if feedback generation completed successfully

### Debug Mode

```ruby
# Enable detailed logging
Rails.logger.level = Logger::DEBUG

# Check resume content
resume.content.present?

# Verify job keywords
JobKeywordExtractorService.new(job).extract_keywords
```

## Contributing

When extending the ATS system:

1. Follow the service object pattern
2. Add comprehensive tests
3. Update documentation
4. Maintain backward compatibility
5. Consider performance implications
