Rails.application.routes.draw do
  root "dashboard#index"
  get "/up", to: "health#show"
  get "/login", to: "sessions#new"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"
  post "/locations", to: "dashboard#create"
  delete "/locations/:id", to: "dashboard#destroy", as: :location
  get "/locations/:id/weather", to: "dashboard#weather", as: :location_weather
  get "/admin", to: "dashboard#admin"
  get "/api/:version/locations/:location_id/weather", to: "weather_api#show", constraints: { version: /v1|v2/ }
end
