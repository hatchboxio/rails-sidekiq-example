require "test_helper"

class DeployChecksTest < ActionDispatch::IntegrationTest
  include ActiveJob::TestHelper

  test "visits are read-only and show the last completed check" do
    assert_no_enqueued_jobs { get root_path }
    assert_response :success
    assert_select "h1", "Ready for a job"
    assert_select "code", "DeployCheckJob.perform_later.job_id"

    job = perform_enqueued_jobs { DeployCheckJob.perform_later }
    assert_equal job.job_id, DeployCheck.last.job_id
    assert_no_difference "DeployCheck.count" do
      DeployCheckJob.execute(job.serialize)
    end

    get root_path
    assert_response :success
    assert_select "h1", "Job delivered"
    assert_select "code", job.job_id
    assert_includes response.headers["Cache-Control"], "no-store"
  end
end
