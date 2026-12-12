require "net/http"
require "json"

class ProviderHttp
  class Unavailable < StandardError; end

  def self.call(provider:, url:, headers: {}, payload: nil, binary: false)
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    uri = URI(url)
    request = payload ? Net::HTTP::Post.new(uri) : Net::HTTP::Get.new(uri)
    headers.each { |name, value| request[name] = value }
    if payload
      request["Content-Type"] = "application/json"
      request.body = JSON.generate(payload)
    end

    response = Net::HTTP.start(uri.host, uri.port, use_ssl: true,
      open_timeout: 2, read_timeout: 5, write_timeout: 3, max_retries: 0) do |client|
      client.request(request)
    end
    status = response.code.to_i
    raise Unavailable, "http_#{status}" unless response.is_a?(Net::HTTPSuccess)

    if binary
      raise Unavailable, "invalid_audio" unless response.content_type == "audio/mpeg" && response.body.present?
      response.body
    else
      JSON.parse(response.body)
    end
  rescue Timeout::Error, SocketError, IOError, SystemCallError, OpenSSL::SSL::SSLError, JSON::ParserError => error
    raise Unavailable, error.class.name
  ensure
    Rails.logger.info({ event: "provider.request", provider: provider, status: status,
      failure: $!.is_a?(Unavailable) ? $!.message : nil,
      duration_ms: ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - started) * 1_000).round }.to_json)
  end
end
