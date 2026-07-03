# frozen_string_literal: true

require "mcp"

module GrowwMcp
  module Tools
    class GetProfile < GrowwMcp::BaseTool
      description "Get your Groww trading account profile. " \
                  "Shows UCC, enabled exchanges (NSE/BSE), DDPI status, and active segments (CASH/FNO)."

      input_schema(properties: {})

      class << self
        def call(server_context:)
          client = server_context[:client]
          result = client.profile
          format_response(result)
        rescue GrowwMcp::ApiError => e
          error_response(e)
        end
      end
    end
  end
end
