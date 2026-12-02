Rails.application.routes.draw do
  # Health check for load balancers / uptime monitors.
  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboard#index"

  # Auth & onboarding
  get  "sign_in",  to: "sessions#new",     as: :sign_in
  post "sign_in",  to: "sessions#create"
  delete "sign_out", to: "sessions#destroy", as: :sign_out
  get  "start",    to: "onboarding#new",  as: :new_onboarding
  post "start",    to: "onboarding#create", as: :onboarding

  # The company brain
  resources :conversations, only: [ :index, :create, :show ] do
    resources :messages, only: [ :create ]
  end
  resources :parties, only: [ :index, :show ]
  resources :entity_match_suggestions, only: [ :index ], path: "review" do
    member do
      post "accept"
      post "reject"
    end
  end
  resources :connectors, only: [ :index, :new, :create, :show ] do
    member do
      post "sync"
      post "upload"
    end
  end
end
