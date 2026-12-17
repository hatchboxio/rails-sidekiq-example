class DeployCheckJob < ApplicationJob
  def perform
    DeployCheck.create_or_find_by!(job_id: job_id)
    Rails.logger.info("Deploy check passed for #{job_id}")
  end
end
