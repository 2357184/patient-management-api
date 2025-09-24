Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # API routes
  namespace :api do
    namespace :v1 do
      resources :patients do
        member do
          get :bmr_history
        end
      end
      
      resources :doctors
      
      resources :bmr_calculations, only: [:create, :index] do
        collection do
          post :calculate
        end
      end
      
      resources :bmi_calculations, only: [] do
        collection do
          post :calculate
        end
      end
    end
  end

  # Defines the root path route ("/")
  # root "posts#index"
end
