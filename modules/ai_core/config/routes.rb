AiCore::Engine.routes.draw do
  resources :suggestions, only: [:index]
  resource :config, only: [:show, :update], controller: 'config'
  
  # Route for Angular page
  scope 'projects/:project_id', as: 'project' do
    get '/ai(/*state)', to: 'pages#show', as: :ai_core
  end
end
