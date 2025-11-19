Rails.application.routes.draw do
  get "pages/home"
  devise_for :users
  
  root to: "pages#home"

  # route for up
  get "/up", to: proc { [200, {}, ["OK"]] }

  namespace :admin do
    root to: "dashboards#index"
    get "settings", to: "dashboards#settings"
    patch "settings", to: "dashboards#update_settings"
    
    resources :appointments, only: [] do
      member do
        patch :confirm
        patch :cancel
        post :generate_invoice
      end
    end
  end

  resources :appointments, only: [:index, :new, :create] do
    collection do
      get :availabilities
    end
  end
end
