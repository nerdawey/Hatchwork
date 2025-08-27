# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "Seeding Hatchwork database..."

# Create admin user
admin = User.find_or_create_by!(email: 'admin@hatchwork.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = 'admin'
end

# Create sample employer
employer = User.find_or_create_by!(email: 'employer@example.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = 'employer'
end

# Create sample candidate
candidate = User.find_or_create_by!(email: 'candidate@example.com') do |user|
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = 'candidate'
end

# Update profiles
employer.profile.update!(
  first_name: 'Ahmed',
  last_name: 'Hassan',
  phone: '+201234567890',
  bio: 'HR Manager at TechCorp Egypt',
  linkedin_url: 'https://linkedin.com/in/ahmedhassan'
) if employer.profile

candidate.profile.update!(
  first_name: 'Fatima',
  last_name: 'Ali',
  phone: '+201098765432',
  bio: 'Software Developer with 3 years of experience',
  linkedin_url: 'https://linkedin.com/in/fatimaali',
  github_url: 'https://github.com/fatimaali'
) if candidate.profile

# Create sample jobs
jobs_data = [
  {
    title: 'Senior Ruby on Rails Developer',
    description: 'We are looking for an experienced Ruby on Rails developer to join our team in Cairo. You will be responsible for developing and maintaining web applications, working with a team of developers, and contributing to technical decisions.',
    company: 'TechCorp Egypt',
    location: 'Cairo, Egypt',
    salary_min: 25000,
    salary_max: 40000,
    job_type: 'full_time',
    experience_level: 'senior',
    requirements: 'Ruby on Rails, PostgreSQL, JavaScript, Git, 5+ years experience',
    benefits: 'Health insurance, flexible hours, remote work options, learning budget',
    status: 'active'
  },
  {
    title: 'Frontend Developer (React)',
    description: 'Join our frontend team to build beautiful and responsive user interfaces. We use modern technologies like React, TypeScript, and Tailwind CSS.',
    company: 'Digital Solutions MENA',
    location: 'Dubai, UAE',
    salary_min: 20000,
    salary_max: 35000,
    job_type: 'full_time',
    experience_level: 'mid',
    requirements: 'React, TypeScript, CSS, 3+ years experience',
    benefits: 'Competitive salary, health benefits, professional development',
    status: 'active'
  },
  {
    title: 'DevOps Engineer',
    description: 'We need a DevOps engineer to help us scale our infrastructure and improve our deployment processes. Experience with AWS, Docker, and Kubernetes is required.',
    company: 'CloudTech Solutions',
    location: 'Riyadh, Saudi Arabia',
    salary_min: 30000,
    salary_max: 50000,
    job_type: 'full_time',
    experience_level: 'senior',
    requirements: 'AWS, Docker, Kubernetes, CI/CD, 4+ years experience',
    benefits: 'Excellent benefits, stock options, remote work',
    status: 'active'
  },
  {
    title: 'Marketing Intern',
    description: 'Great opportunity for recent graduates to learn digital marketing. You will work on social media campaigns, content creation, and analytics.',
    company: 'StartupHub Egypt',
    location: 'Alexandria, Egypt',
    salary_min: 5000,
    salary_max: 8000,
    job_type: 'internship',
    experience_level: 'entry',
    requirements: 'Marketing degree, social media knowledge, creative thinking',
    benefits: 'Learning experience, mentorship, potential full-time offer',
    status: 'active'
  }
]

jobs_data.each do |job_attrs|
  Job.find_or_create_by!(title: job_attrs[:title], company: job_attrs[:company]) do |job|
    job.assign_attributes(job_attrs.merge(employer: employer))
  end
end

# Create sample resume for candidate
resume = Resume.find_or_create_by!(candidate: candidate, title: 'Software Developer Resume') do |r|
  r.summary = 'Experienced software developer with expertise in Ruby on Rails, JavaScript, and modern web technologies. Passionate about clean code and user experience.'
  r.skills = 'Ruby on Rails, JavaScript, React, PostgreSQL, Git, Docker, AWS'
  r.experience = '3 years as Full Stack Developer at WebTech Solutions, 2 years as Junior Developer at StartupXYZ'
  r.education = 'Bachelor of Computer Science from Cairo University, 2020'
  r.primary = true
end

# Create sample job application
if candidate && Job.first
  Application.find_or_create_by!(candidate: candidate, job: Job.first) do |app|
    app.cover_letter = 'I am excited to apply for the Senior Ruby on Rails Developer position. With my 3 years of experience in web development and passion for clean code, I believe I would be a great fit for your team.'
    app.status = 'pending'
  end
end

puts "Seeding completed!"
puts "Admin user: admin@hatchwork.com / password123"
puts "Employer user: employer@example.com / password123"
puts "Candidate user: candidate@example.com / password123"
