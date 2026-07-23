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
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment for the whole basket (sent as query param)",
          },
          orders: {
            type: "array",
            description: "Array of order objects to calculate margin for (sent as the JSON request body)",
            items: {
              type: "object",
              properties: {
                trading_symbol: { type: "string", description: "Stock/option symbol (e.g., RELIANCE, NIFTY24JUL25000CE)" },
                transaction_type: { type: "string", enum: %w[BUY SELL], description: "Buy or sell" },
                quantity: { type: "integer", description: "Number of shares/lots" },
                price: { type: "number", description: "Limit price (for LIMIT/SL orders)" },
                order_type: { type: "string", enum: %w[MARKET LIMIT SL SL_M], description: "Order type" },
                product: { type: "string", enum: %w[CNC MIS NRML], description: "CNC=delivery, MIS=intraday, NRML=F&O" },
              },
              required: %w[trading_symbol transaction_type quantity order_type product],
            },
          },
        },
        required: %w[segment orders],
      )

      class << self
        def call(server_context:, segment:, orders:)
          client = server_context[:client]
          result = client.calculate_margin(orders, segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
