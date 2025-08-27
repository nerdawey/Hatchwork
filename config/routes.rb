Rails.application.routes.draw do
  # Devise routes for authentication
  devise_for :users, controllers: {
    registrations: 'users/registrations',
    sessions: 'users/sessions'
  }

  # Root route
  root 'home#index'

  # Main application routes
  resources :jobs, only: [:index, :show] do
    resources :applications, only: [:create, :new]
  end

  # User dashboard routes
  namespace :dashboard do
    get '/', to: 'dashboard#index'
    
    # Candidate routes
    namespace :candidate do
      resources :resumes
      resources :applications, only: [:index, :show]
      resources :interview_bookings, only: [:index, :show]
    end
    
    # Employer routes
    namespace :employer do
      resources :jobs
      resources :applications, only: [:index, :show] do
        member do
          patch :update_status
        end
      end
      resources :interview_bookings
    end
  end

  # Admin routes
  namespace :admin do
    get '/', to: 'admin#index'
    resources :users
    resources :jobs
    resources :applications
    resources :interview_bookings
  end

  # API routes for AJAX calls
  namespace :api do
    resources :jobs, only: [:index] do
      collection do
        get :search
      end
    end
  end

  # Health check route
  get "up" => "rails/health#show", as: :rails_health_check

  # PWA routes
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
end
