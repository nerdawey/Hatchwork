class JobApplicationMailer < ApplicationMailer
  def application_received(application)
    @application = application
    @candidate = application.candidate
    @job = application.job
    @employer = application.job.employer

    mail(
      to: @candidate.email,
      subject: "Application Received - #{@job.title} at #{@job.company}"
    )
  end

  def application_status_updated(application)
    @application = application
    @candidate = application.candidate
    @job = application.job
    @employer = application.job.employer

    mail(
      to: @candidate.email,
      subject: "Application Status Updated - #{@job.title} at #{@job.company}"
    )
  end

  def new_application_notification(application)
    @application = application
    @candidate = application.candidate
    @job = application.job
    @employer = application.job.employer

    mail(
      to: @employer.email,
      subject: "New Application Received - #{@job.title}"
    )
  end
end
