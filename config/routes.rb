Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  resources :comunicados, only: %i[index show create update destroy] do
    member do
      post :send_comunicado, path: 'send'
      post :mark_as_read, path: 'read'
      get  :stats
    end
  end
end
