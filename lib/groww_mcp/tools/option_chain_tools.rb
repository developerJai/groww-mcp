# frozen_string_literal: true

module GrowwMcp
  module Tools
    class GetOptionChain < GrowwMcp::BaseTool
      description "Get the complete option chain for an underlying instrument (e.g., NIFTY, BANKNIFTY, RELIANCE) " \
                  "for a specific expiry date. " \
                  "Returns all available strike prices with CE and PE data including LTP, OI (Open Interest), " \
                  "volume, IV (Implied Volatility), and Greeks (Delta, Gamma, Theta, Vega). " \
                  "Essential for options analysis and strategy selection. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          trading_symbol: {
            type: "string",
            description: "Underlying symbol (e.g., NIFTY, BANKNIFTY, RELIANCE)",
          },
          expiry_date: {
            type: "string",
            description: "Expiry date in yyyy-MM-dd format (e.g., 2026-07-30)",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
        },
        required: %w[trading_symbol expiry_date],
      )

      class << self
        def call(server_context:, trading_symbol:, expiry_date:, exchange: "NSE")
          client = server_context[:client]
          result = client.option_chain(trading_symbol, expiry_date: expiry_date, exchange: exchange)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Option Chain access denied. Requires Groww Live Data subscription (₹499 + GST/month). " \
                  "Subscribe at: Groww App → Settings → Trading APIs.",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetGreeks < GrowwMcp::BaseTool
      description "Get option Greeks (Delta, Gamma, Theta, Vega, Rho) and IV for a specific option contract. " \
                  "Provide the option's trading symbol, its underlying, and the expiry date. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          trading_symbol: {
            type: "string",
            description: "Option contract trading symbol (e.g., NIFTY24JUL25000CE)",
          },
          underlying: {
            type: "string",
            description: "Underlying symbol (e.g., NIFTY, BANKNIFTY, RELIANCE)",
          },
          expiry: {
            type: "string",
            description: "Expiry date in yyyy-MM-dd format (e.g., 2026-07-30)",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
        },
        required: %w[trading_symbol underlying expiry],
      )

      class << self
        def call(server_context:, trading_symbol:, underlying:, expiry:, exchange: "NSE")
          client = server_context[:client]
          result = client.greeks(trading_symbol: trading_symbol, underlying: underlying,
                                 expiry: expiry, exchange: exchange)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Greeks access denied. Requires Groww Live Data subscription (₹499 + GST/month). " \
                  "Subscribe at: Groww App → Settings → Trading APIs.",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetOrderTrades < GrowwMcp::BaseTool
      description "Get all trade executions for a specific order. " \
                  "An order can have multiple partial fills — this shows each fill with price, quantity, and timestamp."

      input_schema(
        properties: {
          order_id: {
            type: "string",
            description: "Groww order ID",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
        },
        required: ["order_id"],
      )

      class << self
        def call(server_context:, order_id:, segment: "CASH")
          client = server_context[:client]
          result = client.order_trades(order_id, segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
