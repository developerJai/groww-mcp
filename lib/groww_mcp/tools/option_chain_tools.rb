# frozen_string_literal: true

module GrowwMcp
  module Tools
    class GetOptionChain < GrowwMcp::BaseTool
      description "Get the complete option chain for an underlying instrument (e.g., NIFTY, BANKNIFTY, RELIANCE). " \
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
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
        },
        required: ["trading_symbol"],
      )

      class << self
        def call(server_context:, trading_symbol:, exchange: "NSE")
          client = server_context[:client]
          result = client.option_chain(trading_symbol, exchange: exchange)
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

    class RunBacktest < GrowwMcp::BaseTool
      description "Run a backtest on a trading strategy using historical data. " \
                  "Define entry/exit conditions and the system simulates trades over past data. " \
                  "⚠️ Requires Groww Live Data subscription (₹499/mo)."

      input_schema(
        properties: {
          trading_symbol: { type: "string", description: "Symbol to backtest on" },
          exchange: { type: "string", enum: %w[NSE BSE], description: "Exchange (default: NSE)" },
          segment: { type: "string", enum: %w[CASH FNO], description: "Segment (default: CASH)" },
          start_time: { type: "integer", description: "Backtest start (epoch seconds)" },
          end_time: { type: "integer", description: "Backtest end (epoch seconds)" },
          strategy: {
            type: "object",
            description: "Strategy parameters (entry/exit conditions, position size, etc.)",
          },
        },
        required: %w[trading_symbol start_time end_time strategy],
      )

      class << self
        def call(server_context:, trading_symbol:, start_time:, end_time:, strategy:,
                 exchange: "NSE", segment: "CASH")
          client = server_context[:client]
          payload = {
            trading_symbol: trading_symbol, exchange: exchange, segment: segment,
            start_time: start_time, end_time: end_time,
          }.merge(strategy)

          result = client.run_backtest(payload)
          format_response(result)
        rescue GrowwMcp::ForbiddenError
          MCP::Tool::Response.new([{
            type: "text",
            text: "❌ Backtesting access denied. Requires Groww Live Data subscription (₹499 + GST/month).",
          }])
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
