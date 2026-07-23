# frozen_string_literal: true

require "net/http"
require "json"
require "digest"
require "rotp"

module GrowwMcp
  class Auth
    TOKEN_ENDPOINT = "/v1/token/api/access"
    BASE_URL = "https://api.groww.in"

    attr_reader :access_token, :token_expiry

    def initialize
      @access_token = nil
      @token_expiry = nil
    end

    # Authenticate using the best available method
    # Priority: Direct token > TOTP > API Key + Secret
    def authenticate!
      if ENV["GROWW_ACCESS_TOKEN"] && !ENV["GROWW_ACCESS_TOKEN"].empty?
        @access_token = ENV["GROWW_ACCESS_TOKEN"]
        @token_expiry = nil # Unknown expiry for manual tokens
        log "Authenticated with direct access token"
      elsif ENV["GROWW_TOTP_KEY"] && ENV["GROWW_TOTP_SECRET"]
        authenticate_totp!
      elsif ENV["GROWW_API_KEY"] && ENV["GROWW_API_SECRET"]
        authenticate_approval!
      else
        raise AuthError, "No credentials configured. Set GROWW_TOTP_KEY + GROWW_TOTP_SECRET (recommended), " \
                         "or GROWW_API_KEY + GROWW_API_SECRET, or GROWW_ACCESS_TOKEN in your .env file."
      end

      @access_token
    end

    # Check if token needs refresh (expired or expiring in 5 minutes)
    def token_valid?
      return false unless @access_token
      return true unless @token_expiry # Manual tokens — assume valid

      Time.now < (@token_expiry - 300) # 5 minute buffer
    end

    # Ensure we have a valid token, refresh if needed
    def ensure_token!
      authenticate! unless token_valid?
      @access_token
    end

    # Drop the cached token so the next ensure_token! re-authenticates.
    # Called by the client when the API returns 401 (stale/expired token).
    def invalidate!
      @access_token = nil
      @token_expiry = nil
    end

    private

    # TOTP-based authentication (fully automated, no manual steps)
    def authenticate_totp!
      totp = ROTP::TOTP.new(ENV["GROWW_TOTP_SECRET"])
      code = totp.now

      body = { key_type: "totp", totp: code }
      result = post_token(ENV["GROWW_TOTP_KEY"], body)

      @access_token = result["token"]
      @token_expiry = Time.parse(result["expiry"]) if result["expiry"]

      log "Authenticated via TOTP (expires: #{result['expiry']})"
    end

    # API Key + Secret authentication (requires daily approval on Groww website)
    def authenticate_approval!
      timestamp = Time.now.to_i.to_s
      checksum = Digest::SHA256.hexdigest("#{ENV['GROWW_API_SECRET']}#{timestamp}")

      body = { key_type: "approval", checksum: checksum, timestamp: timestamp }
      result = post_token(ENV["GROWW_API_KEY"], body)

      @access_token = result["token"]
      @token_expiry = Time.parse(result["expiry"]) if result["expiry"]

      log "Authenticated via API Key approval (expires: #{result['expiry']})"
    end

    def post_token(api_key, body)
      uri = URI("#{BASE_URL}#{TOKEN_ENDPOINT}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true

      request = Net::HTTP::Post.new(uri.path)
      request["Authorization"] = "Bearer #{api_key}"
      request["Content-Type"] = "application/json"
      request["X-API-VERSION"] = "1.0"
      request.body = body.to_json

      response = http.request(request)

      unless response.is_a?(Net::HTTPSuccess)
        error_body = JSON.parse(response.body) rescue {}
        message = error_body.dig("error", "errorMessage") || error_body.dig("error", "message") || response.body
        raise AuthError, "Token generation failed (#{response.code}): #{message}"
      end

      JSON.parse(response.body)
    end

    def log(message)
      $stderr.puts "[groww-mcp] #{message}"
    end
  end

  class AuthError < StandardError; end
end
