# frozen_string_literal: true

require "net/http"
require "json"
require "uri"

module GrowwMcp
  class Client
    BASE_URL = "https://api.groww.in"
    MAX_RETRIES = 3
    RETRY_DELAY = 0.5

    def initialize(auth)
      @auth = auth
    end

    # === Portfolio ===

    def holdings
      get("/v1/holdings/user")
    end

    def positions(segment: nil)
      path = "/v1/positions/user"
      path += "?segment=#{segment}" if segment
      get(path)
    end

    def margins
      get("/v1/margins/detail/user")
    end

    # === Orders ===

    def order_list(segment: nil, page: nil, page_size: nil)
      params = {}
      params[:segment] = segment if segment
      params[:page] = page if page
      params[:page_size] = page_size if page_size
      get("/v1/order/list", params)
    end

    def order_detail(order_id, segment: "CASH")
      get("/v1/order/detail/#{order_id}", segment: segment)
    end

    def place_order(order)
      post("/v1/order/create", order)
    end

    def modify_order(order_id, modifications)
      post("/v1/order/modify", modifications.merge(groww_order_id: order_id))
    end

    def cancel_order(order_id, segment: "CASH")
      post("/v1/order/cancel", groww_order_id: order_id, segment: segment)
    end

    def order_trades(order_id, segment: "CASH")
      get("/v1/order/trades/#{order_id}", segment: segment)
    end

    # === Smart Orders (GTT/OCO) ===

    def smart_order_list(segment: nil, page: nil, page_size: nil)
      params = {}
      params[:segment] = segment if segment
      params[:page] = page if page
      params[:page_size] = page_size if page_size
      get("/v1/smart-order/list", params)
    end

    def create_smart_order(order)
      post("/v1/smart-order/create", order)
    end

    def modify_smart_order(order_id, modifications)
      post("/v1/smart-order/modify", modifications.merge(groww_order_id: order_id))
    end

    def cancel_smart_order(order_id, segment: "CASH")
      post("/v1/smart-order/cancel", groww_order_id: order_id, segment: segment)
    end

    # === Live Data (requires ₹499/mo subscription) ===

    def quote(trading_symbol, exchange: "NSE", segment: "CASH")
      get("/v1/live-data/quote", trading_symbol: trading_symbol, exchange: exchange, segment: segment)
    end

    def ltp(symbols, exchange: "NSE", segment: "CASH")
      params = { exchange: exchange, segment: segment }
      # Multiple trading_symbol params
      query = URI.encode_www_form(params) + symbols.map { |s| "&trading_symbol=#{URI.encode_www_form_component(s)}" }.join
      get("/v1/live-data/ltp?#{query}")
    end

    def ohlc(symbols, exchange: "NSE", segment: "CASH")
      params = { exchange: exchange, segment: segment }
      query = URI.encode_www_form(params) + symbols.map { |s| "&trading_symbol=#{URI.encode_www_form_component(s)}" }.join
      get("/v1/live-data/ohlc?#{query}")
    end

    # === Option Chain (requires ₹499/mo subscription) ===

    def option_chain(trading_symbol, exchange: "NSE")
      get("/v1/live-data/option-chain", trading_symbol: trading_symbol, exchange: exchange, segment: "FNO")
    end

    # === Historical Data (requires ₹499/mo subscription) ===

    def historical_candles(trading_symbol, start_time, end_time, exchange: "NSE", segment: "CASH")
      get("/v1/historical/candle/range",
          trading_symbol: trading_symbol, exchange: exchange, segment: segment,
          start_time: start_time, end_time: end_time)
    end

    # === Instruments ===

    def search_instruments(query)
      get("/v1/instruments/search", q: query)
    end

    def instrument_detail(trading_symbol, exchange: "NSE", segment: "CASH")
      get("/v1/instruments/detail", trading_symbol: trading_symbol, exchange: exchange, segment: segment)
    end

    def download_instruments
      uri = URI("https://growwapi-assets.groww.in/instruments/instrument.csv")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = true
      response = http.request(Net::HTTP::Get.new(uri))
      response.body
    end

    # === Backtesting (requires ₹499/mo subscription) ===

    def run_backtest(strategy)
      post("/v1/backtest/run", strategy)
    end

    # === User ===

    def profile
      get("/v1/user/profile")
    end

    # === Margin ===

    def margin_available
      get("/v1/margin/available")
    end

    def calculate_margin(orders)
      post("/v1/margin/order", orders)
    end

    private

    def get(path, params = {})
      token = @auth.ensure_token!

      uri = URI("#{BASE_URL}#{path}")
      unless params.empty? || path.include?("?")
        uri.query = URI.encode_www_form(params)
      end

      request = Net::HTTP::Get.new(uri)
      request["Authorization"] = "Bearer #{token}"
      request["Accept"] = "application/json"
      request["X-API-VERSION"] = "1.0"

      execute(uri, request)
    end

    def post(path, body)
      token = @auth.ensure_token!

      uri = URI("#{BASE_URL}#{path}")
      request = Net::HTTP::Post.new(uri)
      request["Authorization"] = "Bearer #{token}"
      request["Content-Type"] = "application/json"
      request["Accept"] = "application/json"
      request["X-API-VERSION"] = "1.0"
      request.body = body.to_json

      execute(uri, request)
    end

    def execute(uri, request)
      retries = 0

      begin
        http = Net::HTTP.new(uri.host, uri.port)
        http.use_ssl = true
        http.open_timeout = 10
        http.read_timeout = 15

        response = http.request(request)

        case response
        when Net::HTTPSuccess
          JSON.parse(response.body)
        when Net::HTTPTooManyRequests
          raise RateLimitError, "Rate limited. Try again later."
        when Net::HTTPForbidden
          raise ForbiddenError, "Access forbidden. This endpoint may require the Groww Live Data subscription (₹499/mo)."
        else
          error_body = JSON.parse(response.body) rescue {}
          message = error_body.dig("error", "message") ||
                    error_body.dig("error", "errorMessage") ||
                    response.body
          raise ApiError, "Groww API error (#{response.code}): #{message}"
        end
      rescue Net::OpenTimeout, Net::ReadTimeout, Errno::ECONNRESET => e
        retries += 1
        if retries <= MAX_RETRIES
          sleep(RETRY_DELAY * retries)
          retry
        end
        raise ApiError, "Network error after #{MAX_RETRIES} retries: #{e.message}"
      end
    end
  end

  class ApiError < StandardError; end
  class RateLimitError < ApiError; end
  class ForbiddenError < ApiError; end
end
