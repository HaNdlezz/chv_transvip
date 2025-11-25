Rails.application.routes.draw do
  devise_for :users, path: 'users', controllers: {
    sessions: 'users/sessions',
    registrations: 'users/registrations'
  }

  devise_scope :user do
    get '/users/sign_out', to: 'devise/sessions#destroy'
  end

  root 'home#index'
  get '/contact', to: 'home#contact', as: :contact

  namespace :admin do
    get '/', to: 'home#index', as: :root
    resources :trip_providers
    resources :drivers do
      collection do
        get 'drivers_for_form'
      end
    end
    resources :trip_requests do
      get 'acceptance'
      get 'erase'
      collection do
        get 'new_special'
        post 'mass_update'
      end
    end
    resources :cost_centers do
      collection do
        get 'cost_centers_for_form'
        get 'sync_data', to: 'cost_centers#sync_data'
        get 'check_job_status', to: 'cost_centers#check_job_status'
      end
    end
    resources :passengers do
      get 'contact_data', to: 'passengers#contact_data'
      collection do
        get 'passengers_for_address_form'
        get 'sync_data', to: 'passengers#sync_data'
        get 'check_job_status', to: 'passengers#check_job_status'
      end
    end
    resources :addresses
    resources :communes do
      collection do
        get 'communes_for_address_form'
      end
    end
    resources :business_areas do
      collection do
        get 'business_areas_for_form'
      end
    end
    resources :regions
    resources :mass_uploads, only: [:new, :create, :show] do
      collection do
        get ':id/mass_create' => :mass_create, as: 'mass_create'
        get 'download_template'
      end
    end
    resources :mass_updates, only: [:new] do
      collection do
        post 'new'
        post 'mass_update'
      end
    end
    resources :users
    resources :site_configs, only: %i[ show edit update ]
    resources :trip_request_comments, only: %i[ show edit update new create ]
    resources :penalty_fees
    resources :transport_fees
    resources :notifications, only: %i[ index show ]

    resources :mass_loaders, only: %i[] do
      collection do
        get 'new', to: 'mass_loaders#new'
        post 'new', to: 'mass_loaders#new'
        post 'load', to: 'mass_loaders#load'
      end
    end
  end

  namespace :corporatives do
    get '/', to: 'home#index', as: :root
  end

  namespace :providers do
    get '/', to: 'home#index', as: :root
  end

  namespace :none do
    get '/', to: 'home#index', as: :root
  end
  # to catch routing errors
  # match '*unmatched', to: 'application#not_found', via: :all

  # mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development? || Rails.env.staging?
  if Rails.env.development? || Rails.env.staging?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
end
