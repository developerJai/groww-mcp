# frozen_string_literal: true

module GrowwMcp
  module Tools
    class SearchInstruments < GrowwMcp::BaseTool
      description "Search for tradable instruments (stocks, F&O, ETFs) by name or symbol. " \
                  "Returns matching instruments with their trading symbols, exchanges, and segments. " \
                  "Use this to find the correct trading_symbol before placing orders. " \
                  "Search runs locally against Groww's public instruments CSV (cached 24h) — " \
                  "fast, and works without the Live Data subscription."

      input_schema(
        properties: {
          query: {
            type: "string",
            description: "Search query — stock name or symbol (e.g., 'Reliance', 'NIFTY', 'HDFC'). " \
                         "Case-insensitive substring match on trading symbol and name.",
          },
          limit: {
            type: "integer",
            description: "Maximum number of results to return (default: 20)",
          },
        },
        required: ["query"],
      )

      class << self
        def call(server_context:, query:, limit: 20)
          client = server_context[:client]
          result = client.search_instruments(query, limit: limit)
          if result.empty?
            return MCP::Tool::Response.new([{ type: "text", text: "No instruments matched '#{query}'." }])
          end

          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class GetInstrumentDetail < GrowwMcp::BaseTool
      description "Get detailed information about a specific instrument including lot size, tick size, " \
                  "expiry date (for F&O), and other contract details. " \
                  "Resolved locally from Groww's public instruments CSV (cached 24h) — " \
                  "works without the Live Data subscription."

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
          result = client.instrument_detail(trading_symbol, exchange: exchange, segment: segment)
          if result.nil?
            return MCP::Tool::Response.new([{
              type: "text",
              text: "No instrument found for '#{trading_symbol}' (#{exchange}/#{segment}). " \
                    "Try search_instruments to find the exact trading symbol.",
            }])
          end

          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end

    class DownloadInstruments < GrowwMcp::BaseTool
      description "Download the complete list of all tradable instruments as CSV. " \
                  "Returns a sample of the first 20 rows and total count. " \
                  "Useful for finding exact trading symbols, ISIN codes, and lot sizes."

      input_schema(properties: {})

      class << self
        def call(server_context:)
          client = server_context[:client]
          csv_data = client.download_instruments

          lines = csv_data.split("\n")
          sample = lines[0..20].join("\n")

          MCP::Tool::Response.new([{
            type: "text",
            text: "Total instruments: #{lines.length - 1}\n\nSample (first 20 rows):\n#{sample}",
          }])
        rescue => e
          error_response(e)
        end
      end
    end
  end
end
