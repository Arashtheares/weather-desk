require "test_helper"
require "minitest/mock"

class WeatherProviderTest < ActiveSupport::TestCase
  test "live client transforms provider weather data and encodes the query" do
    previous = ENV.to_h.slice("WEATHER_MODE", "WEATHER_API_KEY")
    ENV.update("WEATHER_MODE" => "live", "WEATHER_API_KEY" => "fixture-key")
    request = lambda do |provider:, url:|
      assert_equal "weatherapi", provider
      uri = URI(url)
      assert_equal "api.weatherapi.com", uri.host
      assert_equal "canberra act", URI.decode_www_form(uri.query).to_h["q"]
      { "current" => { "temp_c" => 19.5, "last_updated_epoch" => 0 } }
    end
    ProviderHttp.stub(:call, request) do
      assert_equal({ "temperature" => 19.5, "observed_at" => "1970-01-01T00:00:00Z",
        "source" => "weatherapi" }, Weather.fetch("canberra act"))
    end
  ensure
    %w[WEATHER_MODE WEATHER_API_KEY].each { |key| ENV[key] = previous[key] }
  end
end
