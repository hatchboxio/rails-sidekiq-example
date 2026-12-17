if Rails.env.production?
  Sidekiq.configure_server { |config| config.redis = { url: ENV.fetch("REDIS_URL") } }
  Sidekiq.configure_client { |config| config.redis = { url: ENV.fetch("REDIS_URL") } }
end
