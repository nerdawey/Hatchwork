require 'test_helper'

class AtsScoringServiceTest < ActiveSupport::TestCase
  def setup
    @employer = users(:employer)
    @candidate = users(:candidate)
    @job = jobs(:one)
    @resume = resumes(:one)
  end

  test "calculates score for matching keywords" do
    @job.update!(
      title: "Ruby Developer",
      description: "We need a Ruby on Rails developer with experience in PostgreSQL",
      requirements: "Ruby, Rails, PostgreSQL, Git"
    )
    
    @resume.update!(
      content: "Experienced Ruby developer with 5 years of Rails development. Proficient in PostgreSQL and Git."
    )
    
    score = AtsScoringService.new(@resume, @job).calculate_score
    assert score > 50, "Score should be above 50 for good keyword matches"
  end

  test "returns 0 for empty resume content" do
    @resume.update!(content: "")
    score = AtsScoringService.new(@resume, @job).calculate_score
    assert_equal 0, score
  end

  test "returns 0 for empty job keywords" do
    @job.update!(title: "", description: "", requirements: "")
    score = AtsScoringService.new(@resume, @job).calculate_score
    assert_equal 0, score
  end
end
