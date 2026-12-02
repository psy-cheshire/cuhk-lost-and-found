Rails.application.routes.draw do
  root "home#index"

  resources :users, only: %i[new create]
  resource :session, only: %i[new create destroy]
  resources :items, only: %i[index show] do
    resources :claims, only: %i[new create]
  end
  resources :claims, only: %i[index show]

  namespace :staff do
    root "dashboard#show"
    resources :items, only: %i[index show new create edit update]
    resources :claims, only: %i[index show] do
      post :approve, on: :member
      post :reject, on: :member
      post :collect, on: :member
    end
  end

  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "up" => "rails/health#show", as: :rails_health_check
end
