# Parcel

A small Rails 8 app for checking a native deployment. Send a job through Redis and Sidekiq, then match the returned job ID to the receipt in PostgreSQL. The public page can only read the latest receipt. Only someone with console access can enqueue a check.

![Parcel showing the latest successful job ID and timestamp](docs/receipt.png)

## Run locally

Use Ruby 4.0.10, PostgreSQL and Redis. Start Postgres and a dedicated local Redis instance. From the project directory, run the following in one terminal.

```sh
bundle install
bin/rails db:prepare
bin/rails server
```

In a second terminal, start the worker.

```sh
bundle exec sidekiq
```

Open [localhost:3000](http://localhost:3000/). You should see [Ready for a job](docs/ready.png). In a third terminal, send a check.

```sh
bin/rails runner 'puts DeployCheckJob.perform_later.job_id'
```

Copy the ID on the last line. Click **Refresh receipt**. The ID should match both the receipt and the worker log line containing `Deploy check passed`. A previous receipt only proves an earlier job ran.

If you use a nondefault Redis address, set the same `REDIS_URL` in all three terminals. Use a separate Redis database for this app so a different worker cannot consume its jobs.

## Deploy on Hatchbox

See the [Hetzner walkthrough](https://hatchbox.io/rails-hosting/hetzner#deploy) for the server and DNS setup.

1. Create a native cluster with web, worker, cron, PostgreSQL and Redis roles. Add an app named `parcel` using this repository and the `main` branch.
2. Create a PostgreSQL database and a Redis database for the app. Verify that Hatchbox set `DATABASE_URL` and `REDIS_URL`.
3. Generate a fresh secret with `bin/rails secret` on your machine and save it as `SECRET_KEY_BASE` in the app’s Variables. Keep the value private. Parcel has no encrypted credentials or shared master key.
4. Deploy. Check that Puma and Sidekiq are running and that `/up` returns HTTP 200 over HTTPS. Add the domain you want to use and verify its certificate.
5. Open the app console with `hatchbox console -a parcel` and run `DeployCheckJob.perform_later.job_id`. Match the ID to the receipt at `/` and to `hatchbox logs -a parcel --grep "Deploy check passed"`.

## What this verifies

- [The Rails health endpoint](config/routes.rb) checks that Rails booted.
- [The job](app/jobs/deploy_check_job.rb) writes a receipt when Sidekiq picks it up. The unique job ID prevents a retry from adding another receipt.
- [The page](app/controllers/deploy_checks_controller.rb) reads the latest receipt from Postgres. Job IDs and timestamps are visible to visitors. Keep customer data out of this demo.

Run `bin/ci` for the automated tests. They use the Rails test adapter. Use the manual check above to exercise a running Redis and Sidekiq.
