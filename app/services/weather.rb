class Weather
  FRESH_FOR = 5.minutes
  STALE_FOR = 30.minutes

  def self.get(query)
    cache_key = "#{ENV.fetch("WEATHER_MODE", "demo")}:#{query}"
    cached = read_cache(cache_key)
    return result(cached.data, "hit", false) if cached && cached.fetched_at >= FRESH_FOR.ago

    data = fetch(query)
    begin
      WeatherReading.upsert({ query: cache_key, data: data, fetched_at: Time.current }, unique_by: :query)
    rescue ActiveRecord::StatementInvalid
      log_cache_error
    end
    result(data, "miss", false)
  rescue ProviderHttp::Unavailable
    raise unless cached && cached.fetched_at >= STALE_FOR.ago
    result(cached.data, "stale", true)
  end

  def self.read_cache(query)
    WeatherReading.find_by(query: query)
  rescue ActiveRecord::StatementInvalid
    log_cache_error
    nil
  end

  def self.result(data, cache, stale)
    Rails.logger.info({ event: "weather.cache", outcome: cache }.to_json)
    { data: data, stale: stale }
  end

  def self.log_cache_error
    Rails.logger.warn({ event: "weather.cache", outcome: "storage_error" }.to_json)
  end

  def self.fetch(query)
    if ENV.fetch("WEATHER_MODE", "demo") == "demo"
      temperature = { "brisbane" => 27.5, "canberra" => 16.0, "sydney" => 22.0 }[query]
      raise ProviderHttp::Unavailable, "demo_location_unavailable" unless temperature
      return { "temperature" => temperature, "observed_at" => "2026-01-01T02:00:00Z", "source" => "demo" }
    end

    key = ENV["WEATHER_API_KEY"].presence
    raise ProviderHttp::Unavailable, "weather_unconfigured" unless key
    url = "https://api.weatherapi.com/v1/current.json?" + URI.encode_www_form(key: key, q: query, aqi: "no")
    current = ProviderHttp.call(provider: "weatherapi", url: url).fetch("current")
    { "temperature" => Float(current.fetch("temp_c")), "observed_at" => Time.at(Integer(current.fetch("last_updated_epoch"))).utc.iso8601,
      "source" => "weatherapi" }
  rescue KeyError, TypeError, ArgumentError, NoMethodError
    raise ProviderHttp::Unavailable, "invalid_weather_payload"
  end
end
