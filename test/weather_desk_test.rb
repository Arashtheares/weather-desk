require "test_helper"
require "minitest/mock"

class WeatherDeskTest < ActionDispatch::IntegrationTest
  setup do
    Rails.cache.clear
    @member = User.create!(email: "test-member@example.test", password: "test-password-only")
    @admin = User.create!(email: "test-admin@example.test", password: "test-password-only", role: "admin")
    @location = @member.locations.create!(name: "Brisbane", query: "Brisbane")
  end

  test "signed-out users get an API authentication error" do
    get weather_path("v1")
    assert_response :unauthorized
    assert_equal "sign_in_required", response.parsed_body["error"]
  end

  test "member signs in, creates a normalized location, and signs out" do
    login(@member)
    assert_difference "AuditEvent.count" do
      post "/locations", params: { location: { name: "Canberra", query: " Canberra " } }
    end
    assert_response :see_other
    assert_equal "canberra", @member.locations.last.query
    delete "/logout"
    get weather_path("v1")
    assert_response :unauthorized
  end

  test "administrator dashboard is role-protected" do
    login(@member)
    get "/admin"
    assert_response :forbidden
    login(@admin)
    get "/admin"
    assert_response :success
    assert_includes response.body, "Audit activity"
  end

  test "even admins cannot fetch a different user's saved location" do
    login(@admin)
    get weather_path("v2")
    assert_response :not_found
    get "/locations/#{@location.id}/weather"
    assert_response :not_found
  end

  test "both contracts use the same cached upstream data" do
    login(@member)
    calls = 0
    payload = { "temperature" => 25, "observed_at" => "2026-01-01T00:00:00Z", "source" => "demo" }
    Weather.stub(:fetch, ->(_query) { calls += 1; payload }) do
      get weather_path("v1")
      assert_equal({ "temperature" => 25 }, response.parsed_body)
      get weather_path("v2")
      assert_equal({ "value" => 25, "unit" => "C" }, response.parsed_body["temperature"])
      assert_equal "private, no-store", response.headers["Cache-Control"]
    end
    assert_equal 1, calls
  end

  test "provider outage serves a bounded stale observation or 503" do
    login(@member)
    row = WeatherReading.create!(query: "demo:#{@location.query}", fetched_at: 10.minutes.ago,
      data: { "temperature" => 25, "observed_at" => Time.current.iso8601, "source" => "weatherapi" })
    failure = ->(_query) { raise ProviderHttp::Unavailable, "timeout" }
    Weather.stub(:fetch, failure) do
      get weather_path("v2")
      assert_response :success
      assert_equal "stale", response.parsed_body["freshness"]
      row.update!(fetched_at: 31.minutes.ago)
      get weather_path("v1")
      assert_response :service_unavailable
    end
  end

  test "login and weather pages render through their HTML routes" do
    get "/login"
    assert_response :success
    assert_includes response.body, "Sign in"
    login(@member)
    get "/"
    assert_response :success
    get "/locations/#{@location.id}/weather"
    assert_response :success
    assert_includes response.body, "Sample weather data"
  end

  private

  def login(user)
    post "/login", params: { email: user.email, password: "test-password-only" }
    assert_response :see_other
  end

  def weather_path(version)
    "/api/#{version}/locations/#{@location.id}/weather"
  end
end
