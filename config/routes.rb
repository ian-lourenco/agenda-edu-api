Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  resources :comunicados, only: %i[index show create update destroy] do
    member do
      post :send_comunicado, path: 'send'
    end
  end
end
