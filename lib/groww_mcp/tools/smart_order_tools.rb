# frozen_string_literal: true

module GrowwMcp
  module Tools
    class GetSmartOrders < GrowwMcp::BaseTool
      description "Get list of all smart orders (GTT — Good Till Triggered, and OCO — One Cancels Other). " \
                  "Smart orders are conditional orders that trigger automatically when a price condition is met."

      input_schema(
        properties: {
          segment: {
            type: "string",
            enum: %w[CASH FNO],
            description: "Filter by market segment (optional)",
          },
          page: { type: "integer", description: "Page number (optional)" },
          page_size: { type: "integer", description: "Results per page (optional)" },
        },
      )

      class << self
        def call(server_context:, segment: nil, page: nil, page_size: nil)
          client = server_context[:client]
          result = client.smart_order_list(segment: segment, page: page, page_size: page_size)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class CreateSmartOrder < GrowwMcp::BaseTool
      description "Create a GTT (Good Till Triggered) or OCO (One Cancels Other) smart order. " \
                  "GTT triggers a buy/sell when price hits your target. " \
                  "OCO sets both a stop-loss AND target — whichever hits first executes, the other cancels. " \
                  "⚠️ This creates a REAL conditional order. Always confirm with the user first."

      input_schema(
        properties: {
          trading_symbol: { type: "string", description: "Stock/option symbol (e.g., RELIANCE)" },
          exchange: { type: "string", enum: %w[NSE BSE], description: "Exchange (default: NSE)" },
          transaction_type: { type: "string", enum: %w[BUY SELL], description: "Buy or sell" },
          smart_order_type: { type: "string", enum: %w[GTT OCO], description: "GTT or OCO" },
          trigger_price: { type: "number", description: "Price at which the order triggers" },
          order_type: { type: "string", enum: %w[MARKET LIMIT], description: "Order type after trigger" },
          quantity: { type: "integer", description: "Number of shares" },
          price: { type: "number", description: "Limit price (for LIMIT orders)" },
          product: { type: "string", enum: %w[CNC MIS NRML], description: "Product type" },
          segment: { type: "string", enum: %w[CASH FNO], description: "Market segment (default: CASH)" },
          stop_loss_trigger: { type: "number", description: "Stop-loss trigger price (OCO only)" },
          stop_loss_price: { type: "number", description: "Stop-loss limit price (OCO only)" },
          target_trigger: { type: "number", description: "Target trigger price (OCO only)" },
          target_price: { type: "number", description: "Target limit price (OCO only)" },
        },
        required: %w[trading_symbol transaction_type smart_order_type trigger_price quantity product],
      )

      class << self
        def call(server_context:, trading_symbol:, transaction_type:, smart_order_type:,
                 trigger_price:, quantity:, product:, exchange: "NSE", order_type: "LIMIT",
                 price: nil, segment: "CASH", stop_loss_trigger: nil, stop_loss_price: nil,
                 target_trigger: nil, target_price: nil)
          client = server_context[:client]
          order = {
            trading_symbol: trading_symbol, exchange: exchange, transaction_type: transaction_type,
            smart_order_type: smart_order_type, trigger_price: trigger_price,
            order_type: order_type, quantity: quantity, product: product, segment: segment,
          }
          order[:price] = price if price
          order[:stop_loss_trigger] = stop_loss_trigger if stop_loss_trigger
          order[:stop_loss_price] = stop_loss_price if stop_loss_price
          order[:target_trigger] = target_trigger if target_trigger
          order[:target_price] = target_price if target_price

          result = client.create_smart_order(order)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class ModifySmartOrder < GrowwMcp::BaseTool
      description "Modify an existing GTT or OCO smart order. Change trigger price, quantity, or target/stop-loss levels."

      input_schema(
        properties: {
          order_id: { type: "string", description: "Groww smart order ID" },
          trigger_price: { type: "number", description: "New trigger price (optional)" },
          quantity: { type: "integer", description: "New quantity (optional)" },
          price: { type: "number", description: "New limit price (optional)" },
          stop_loss_trigger: { type: "number", description: "New stop-loss trigger (OCO, optional)" },
          target_trigger: { type: "number", description: "New target trigger (OCO, optional)" },
        },
        required: ["order_id"],
      )

      class << self
        def call(server_context:, order_id:, trigger_price: nil, quantity: nil, price: nil,
                 stop_loss_trigger: nil, target_trigger: nil)
          client = server_context[:client]
          mods = {}
          mods[:trigger_price] = trigger_price if trigger_price
          mods[:quantity] = quantity if quantity
          mods[:price] = price if price
          mods[:stop_loss_trigger] = stop_loss_trigger if stop_loss_trigger
          mods[:target_trigger] = target_trigger if target_trigger

          result = client.modify_smart_order(order_id, mods)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class CancelSmartOrder < GrowwMcp::BaseTool
      description "Cancel a pending GTT or OCO smart order."

      input_schema(
        properties: {
          order_id: { type: "string", description: "Groww smart order ID to cancel" },
          segment: { type: "string", enum: %w[CASH FNO], description: "Market segment (default: CASH)" },
        },
        required: ["order_id"],
      )

      class << self
        def call(server_context:, order_id:, segment: "CASH")
          client = server_context[:client]
          result = client.cancel_smart_order(order_id, segment: segment)
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
