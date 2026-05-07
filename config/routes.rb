Rails.application.routes.draw do
  get "pages/home"
  devise_for :users, controllers: { registrations: "users/registrations" }

  root to: "pages#home"

  # route for up
  get "/up", to: proc { [ 200, {}, [ "OK" ] ] }

  # Email preview in development
  mount LetterOpenerWeb::Engine, at: "/letter_opener" if Rails.env.development?


  namespace :admin do
    root to: "dashboards#index"
    get "settings", to: "dashboards#settings"
    patch "settings", to: "dashboards#update_settings"

    resources :appointments, only: [] do
      member do
        patch :confirm
        patch :cancel
      end

      resource :invoice, only: [ :show, :update ], controller: :appointment_invoices do
        get :download
      end
    end

    resources :schedule_rules do
      member do
        patch :toggle_active
      end
    end

    resources :blocked_slots
  end

  resources :professionals, only: [ :index, :show ]

  resources :appointments, only: [ :index, :new, :create, :show ] do
    collection do
      get :availabilities
    end
    member do
      get :export_ics
    end
  end
end
