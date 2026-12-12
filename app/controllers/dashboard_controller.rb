class DashboardController < ApplicationController
  before_action :require_user
  before_action :require_admin, only: :admin
  rate_limit to: 30, within: 1.minute, by: -> { session[:user_id] }, only: %i[create weather]

  def index
    @locations = current_user.locations.order(:name)
    @location = Location.new
  end

  def create
    @location = current_user.locations.new(params.require(:location).permit(:name, :query))
    ApplicationRecord.transaction do
      @location.save!
      current_user.audit_events.create!(action: "location.created", resource_id: @location.id)
    end
    redirect_to root_path, status: :see_other
  rescue ActiveRecord::RecordInvalid => error
    raise unless error.record == @location
    @locations = current_user.locations.order(:name)
    render :index, status: :unprocessable_content
  end

  def destroy
    location = current_user.locations.find(params[:id])
    ApplicationRecord.transaction do
      location.destroy!
      current_user.audit_events.create!(action: "location.deleted", resource_id: location.id)
    end
    redirect_to root_path, status: :see_other
  end

  def weather
    @location = current_user.locations.find(params[:id])
    @weather = Weather.get(@location.query)
  rescue ProviderHttp::Unavailable
    @unavailable = true
    render :weather, status: :service_unavailable
  end

  def admin
    @events = AuditEvent.includes(:user).order(id: :desc).limit(50)
  end
end
