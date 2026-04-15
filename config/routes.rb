Rails.application.routes.draw do
  # Browser auth
  get "login", to: "sessions#new"
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy"
  get "register", to: "registrations#new"
  post "register", to: "registrations#create"

  # App pages
  root "pages#home"

  resources :courses do
    resources :topics, only: [:create, :update, :destroy]
    resources :assignments, only: [:create, :update, :destroy]
    resources :exams, only: [:create, :update, :destroy]
  end

  # Timer
  get "timer", to: "timer#show"
  post "timer/sessions", to: "timer#create_session"
  patch "timer/sessions/:id", to: "timer#update_session", as: :update_timer_session
  delete "timer/sessions/:id", to: "timer#destroy_session", as: :destroy_timer_session

  # Flashcards browser
  get "flashcards", to: "flashcards_browser#show", as: :flashcards_browser
  post "flashcards/:id/review", to: "flashcards_browser#submit_review", as: :submit_flashcard_review

  # Deadlines, Calendar, Analytics
  get "deadlines", to: "deadlines_browser#show", as: :deadlines_browser
  get "calendar", to: "calendar_browser#show", as: :calendar_browser
  get "analytics", to: "analytics_browser#show", as: :analytics_browser

  namespace :api do
    namespace :v1 do
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"

      resources :courses, only: [:index, :create, :show, :update, :destroy] do
        resources :topics, only: [:index, :create]
        resources :assignments, only: [:index, :create]
        resources :exams, only: [:index, :create]
      end
      resources :topics, only: [:show, :update, :destroy]
      resources :assignments, only: [:update, :destroy]
      resources :exams, only: [:show, :update, :destroy]

      post "import", to: "import#create"

      # Flashcards
      get "flashcards", to: "flashcards#index"
      post "flashcards/upload", to: "flashcards#upload"
      get "flashcards/review", to: "flashcards#review"
      post "flashcards/:id/review", to: "flashcards#submit_review"

      # Study Sessions
      get "study-sessions/stats", to: "study_sessions#stats"
      get "study-sessions", to: "study_sessions#index"
      post "study-sessions", to: "study_sessions#create"
      patch "study-sessions/:id", to: "study_sessions#update"
      delete "study-sessions/:id", to: "study_sessions#destroy"

      # Dashboard
      get "deadlines", to: "deadlines#index"
      get "calendar", to: "calendar#index"
      get "daily", to: "daily#show"
      get "analytics", to: "analytics#show"
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
