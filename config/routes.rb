Rails.application.routes.draw do
  root "deploy_checks#show"
  get "up" => "rails/health#show", as: :rails_health_check
end
