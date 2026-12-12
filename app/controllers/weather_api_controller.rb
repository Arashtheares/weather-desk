class WeatherApiController < ApplicationController
  before_action :prevent_shared_caching, :require_api_user
  rate_limit to: 30, within: 1.minute, by: -> { session[:user_id] },
    with: -> { render json: { error: "rate_limited" }, status: :too_many_requests }

  def show
    location = current_user.locations.find(params[:location_id])
    weather = Weather.get(location.query)
    data = weather.fetch(:data)
    response.set_header("X-Weather-Source", data.fetch("source"))
    response.set_header("X-Weather-Stale", weather.fetch(:stale).to_s)

    if params[:version] == "v1"
      render json: { temperature: data.fetch("temperature") }
    else
      render json: { temperature: { value: data.fetch("temperature"), unit: "C" },
        observed_at: data.fetch("observed_at"), freshness: weather.fetch(:stale) ? "stale" : "fresh",
        source: data.fetch("source") }
    end
  rescue ActiveRecord::RecordNotFound
    render json: { error: "location_not_found" }, status: :not_found
  rescue ProviderHttp::Unavailable
    render json: { error: "weather_unavailable" }, status: :service_unavailable
  end

  private

  def prevent_shared_caching
    response.set_header("Cache-Control", "private, no-store")
  end

  def require_api_user
    render json: { error: "sign_in_required" }, status: :unauthorized unless current_user
  end
end
