class CreateDeployChecks < ActiveRecord::Migration[8.1]
  def change
    create_table :deploy_checks do |t|
      t.uuid :job_id, null: false, index: { unique: true }
      t.timestamps
    end
  end
end
