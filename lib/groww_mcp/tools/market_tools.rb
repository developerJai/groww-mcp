# frozen_string_literal: true

require "mcp"

module GrowwMcp
  module Tools
    class GetQuote < GrowwMcp::BaseTool
      description "Get live market quote for a stock or F&O instrument. " \
                  "Returns last price, OHLC, bid/ask, volume, and change %. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          trading_symbol: {
            type: "string",
            description: "Trading symbol (e.g., RELIANCE, NIFTY24JUL25000CE)",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
        },
        required: ["trading_symbol"],
      )

      class << self
        def call(server_context:, trading_symbol:, exchange: "NSE", segment: "CASH")
          client = server_context[:client]
          result = client.quote(trading_symbol, exchange: exchange, segment: segment)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Live Data access denied. This requires the Groww Live Data subscription (₹499 + GST/month). " \
                  "Subscribe at: Groww App → Settings → Trading APIs.",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetLTP < GrowwMcp::BaseTool
      description "Get last traded price (LTP) for multiple stocks at once (max 50 symbols). " \
                  "Symbols are sent to the API as comma-separated EXCHANGE_SYMBOL pairs " \
                  "(e.g. NSE_RELIANCE,NSE_TCS) — bare symbols are automatically prefixed with the exchange. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          symbols: {
            type: "array",
            items: { type: "string" },
            description: "Array of trading symbols (max 50). Bare symbols (e.g. RELIANCE) get the " \
                         "exchange prefix added automatically; already-prefixed pairs (e.g. NSE_RELIANCE) " \
                         "are used as-is.",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange used to prefix bare symbols (default: NSE)",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
        },
        required: ["symbols"],
      )

      class << self
        def call(server_context:, symbols:, exchange: "NSE", segment: "CASH")
          if symbols.length > 50
            return MCP::Tool::Response.new([{ type: "text", text: "❌ Maximum 50 symbols allowed per request." }])
          end

          client = server_context[:client]
          result = client.ltp(symbols, exchange: exchange, segment: segment)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Live Data access denied. Requires Groww Live Data subscription (₹499 + GST/month).",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetOHLC < GrowwMcp::BaseTool
      description "Get Open, High, Low, Close prices for multiple stocks (max 50). " \
                  "Symbols are sent to the API as comma-separated EXCHANGE_SYMBOL pairs " \
                  "(e.g. NSE_RELIANCE,NSE_TCS) — bare symbols are automatically prefixed with the exchange. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          symbols: {
            type: "array",
            items: { type: "string" },
            description: "Array of trading symbols (max 50). Bare symbols (e.g. RELIANCE) get the " \
                         "exchange prefix added automatically; already-prefixed pairs (e.g. NSE_RELIANCE) " \
                         "are used as-is.",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange used to prefix bare symbols (default: NSE)",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
        },
        required: ["symbols"],
      )

      class << self
        def call(server_context:, symbols:, exchange: "NSE", segment: "CASH")
          if symbols.length > 50
            return MCP::Tool::Response.new([{ type: "text", text: "❌ Maximum 50 symbols allowed per request." }])
          end

          client = server_context[:client]
          result = client.ohlc(symbols, exchange: exchange, segment: segment)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Live Data access denied. Requires Groww Live Data subscription (₹499 + GST/month).",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetHistoricalData < GrowwMcp::BaseTool
      description "Get historical candlestick (OHLCV) data for a stock or F&O instrument. " \
                  "Useful for technical analysis and backtesting. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          trading_symbol: {
            type: "string",
            description: "Trading symbol (e.g., RELIANCE, NIFTY24JUL25000CE)",
          },
          start_time: {
            type: %w[integer string],
            description: "Start time — either a \"yyyy-MM-dd HH:mm:ss\" string (e.g. \"2026-07-01 09:15:00\") " \
                         "or a numeric epoch timestamp (epoch seconds are auto-converted to the " \
                         "milliseconds the API expects; epoch milliseconds pass through as-is)",
          },
          end_time: {
            type: %w[integer string],
            description: "End time — either a \"yyyy-MM-dd HH:mm:ss\" string (e.g. \"2026-07-22 15:30:00\") " \
                         "or a numeric epoch timestamp (epoch seconds are auto-converted to the " \
                         "milliseconds the API expects; epoch milliseconds pass through as-is)",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
          interval_in_minutes: {
            type: "integer",
            description: "Candle interval in minutes (optional — e.g. 1, 5, 15, 60, 1440 for daily)",
          },
        },
        required: %w[trading_symbol start_time end_time],
      )

      class << self
        def call(server_context:, trading_symbol:, start_time:, end_time:, exchange: "NSE", segment: "CASH",
                 interval_in_minutes: nil)
          client = server_context[:client]
          result = client.historical_candles(trading_symbol, start_time, end_time,
                                             exchange: exchange, segment: segment,
                                             interval_in_minutes: interval_in_minutes)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Historical Data access denied. Requires Groww Live Data subscription (₹499 + GST/month).",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
