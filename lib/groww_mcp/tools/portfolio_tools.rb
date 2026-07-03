# frozen_string_literal: true

require "mcp"

module GrowwMcp
  module Tools
    class GetHoldings < GrowwMcp::BaseTool
      description "Get all current stock holdings from your DEMAT account. " \
                  "Returns each stock with ISIN, trading symbol, quantity, average buy price, " \
                  "pledged/locked quantities, and tradable exchanges."

      input_schema(properties: {})

      class << self
        def call(server_context:)
          client = server_context[:client]
          result = client.holdings
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetPositions < GrowwMcp::BaseTool
      description "Get all open intraday and F&O positions with unrealized P&L. " \
                  "Optionally filter by market segment (CASH or FNO)."

      input_schema(
        properties: {
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Filter by market segment (optional)",
          },
        },
      )

      class << self
        def call(server_context:, segment: nil)
          client = server_context[:client]
          result = client.positions(segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetMargins < GrowwMcp::BaseTool
      description "Get available margin and funds details including clear cash, collateral, " \
                  "equity margin (CNC/MIS), F&O margin (SPAN/exposure), and commodity margin."

      input_schema(properties: {})

      class << self
        def call(server_context:)
          client = server_context[:client]
          result = client.margins
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class CalculateMargin < GrowwMcp::BaseTool
      description "Calculate required margin for one or more orders before placing them. " \
                  "Useful to check if you have sufficient funds."

      input_schema(
        properties: {
          orders: {
            type: "array",
            description: "Array of order objects to calculate margin for",
            items: {
              type: "object",
              properties: {
                trading_symbol: { type: "string", description: "Stock/option symbol (e.g., RELIANCE, NIFTY24JUL25000CE)" },
                exchange: { type: "string", enum: %w[NSE BSE], description: "Exchange" },
                transaction_type: { type: "string", enum: %w[BUY SELL], description: "Buy or sell" },
                order_type: { type: "string", enum: %w[MARKET LIMIT SL SL-M], description: "Order type" },
                quantity: { type: "integer", description: "Number of shares/lots" },
                price: { type: "number", description: "Limit price (for LIMIT/SL orders)" },
                product: { type: "string", enum: %w[CNC MIS NRML], description: "CNC=delivery, MIS=intraday, NRML=F&O" },
                segment: { type: "string", enum: %w[CASH FNO], description: "Market segment" },
              },
              required: %w[trading_symbol exchange transaction_type quantity product],
            },
          },
        },
        required: ["orders"],
      )

      class << self
        def call(server_context:, orders:)
          client = server_context[:client]
          result = client.calculate_margin(orders)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
