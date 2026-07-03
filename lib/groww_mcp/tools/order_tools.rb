# frozen_string_literal: true

require "mcp"

module GrowwMcp
  module Tools
    class GetOrders < GrowwMcp::BaseTool
      description "Get list of all orders. Optionally filter by market segment (CASH/FNO) " \
                  "and paginate results. Shows order status, prices, quantities, and timestamps."

      input_schema(
        properties: {
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Filter by market segment (optional)",
          },
          page: {
            type: "integer",
            description: "Page number for pagination (optional)",
          },
          page_size: {
            type: "integer",
            description: "Number of orders per page (optional, default: 20)",
          },
        },
      )

      class << self
        def call(server_context:, segment: nil, page: nil, page_size: nil)
          client = server_context[:client]
          result = client.order_list(segment: segment, page: page, page_size: page_size)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetOrderDetail < GrowwMcp::BaseTool
      description "Get detailed status of a specific order by its Groww order ID. " \
                  "Shows fill price, pending quantity, rejection reason, and timestamps."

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
          result = client.order_detail(order_id, segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class PlaceOrder < GrowwMcp::BaseTool
      description "Place a buy or sell order on Groww. Supports MARKET, LIMIT, SL, and SL-M order types. " \
                  "For stocks use segment=CASH with product CNC (delivery) or MIS (intraday). " \
                  "For F&O use segment=FNO with product NRML. " \
                  "⚠️ This executes a REAL trade with REAL money. Always confirm with the user first."

      input_schema(
        properties: {
          trading_symbol: {
            type: "string",
            description: "Stock/option symbol (e.g., RELIANCE, NIFTY24JUL25000CE)",
          },
          exchange: {
            type: "string",
            enum: %w[NSE BSE],
            description: "Exchange (default: NSE)",
          },
          transaction_type: {
            type: "string",
            enum: %w[BUY SELL],
            description: "Buy or sell",
          },
          order_type: {
            type: "string",
            enum: %w[MARKET LIMIT SL SL-M],
            description: "MARKET=instant, LIMIT=at price, SL=stop loss limit, SL-M=stop loss market",
          },
          quantity: {
            type: "integer",
            description: "Number of shares/lots",
          },
          price: {
            type: "number",
            description: "Limit price (required for LIMIT and SL orders)",
          },
          trigger_price: {
            type: "number",
            description: "Trigger price (required for SL and SL-M orders)",
          },
          product: {
            type: "string",
            enum: %w[CNC MIS NRML],
            description: "CNC=delivery, MIS=intraday, NRML=F&O",
          },
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Market segment (default: CASH)",
          },
          validity: {
            type: "string",
            enum: %w[DAY],
            description: "Order validity (default: DAY)",
          },
        },
        required: %w[trading_symbol transaction_type order_type quantity product],
      )

      class << self
        def call(server_context:, trading_symbol:, transaction_type:, order_type:, quantity:, product:,
                 exchange: "NSE", price: nil, trigger_price: nil, segment: "CASH", validity: "DAY")
          client = server_context[:client]
          order = {
            trading_symbol: trading_symbol,
            exchange: exchange,
            transaction_type: transaction_type,
            order_type: order_type,
            quantity: quantity,
            product: product,
            segment: segment,
            validity: validity,
          }
          order[:price] = price if price
          order[:trigger_price] = trigger_price if trigger_price

          result = client.place_order(order)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class ModifyOrder < GrowwMcp::BaseTool
      description "Modify an existing open order. You can change quantity, price, trigger price, or order type."

      input_schema(
        properties: {
          order_id: { type: "string", description: "Groww order ID to modify" },
          quantity: { type: "integer", description: "New quantity (optional)" },
          price: { type: "number", description: "New price (optional)" },
          trigger_price: { type: "number", description: "New trigger price (optional)" },
          order_type: { type: "string", enum: %w[MARKET LIMIT SL SL-M], description: "New order type (optional)" },
        },
        required: ["order_id"],
      )

      class << self
        def call(server_context:, order_id:, quantity: nil, price: nil, trigger_price: nil, order_type: nil)
          client = server_context[:client]
          mods = {}
          mods[:quantity] = quantity if quantity
          mods[:price] = price if price
          mods[:trigger_price] = trigger_price if trigger_price
          mods[:order_type] = order_type if order_type

          result = client.modify_order(order_id, mods)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class CancelOrder < GrowwMcp::BaseTool
      description "Cancel an open/pending order by its Groww order ID."

      input_schema(
        properties: {
          order_id: { type: "string", description: "Groww order ID to cancel" },
          segment: { type: "string", enum: %w[CASH FNO], description: "Market segment (default: CASH)" },
        },
        required: ["order_id"],
      )

      class << self
        def call(server_context:, order_id:, segment: "CASH")
          client = server_context[:client]
          result = client.cancel_order(order_id, segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
